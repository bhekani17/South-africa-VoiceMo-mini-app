import { getLatestScore } from '../models/userScoreModel.js';
import { getTierLimit } from '../models/scoringConfigModel.js';
import { createLoanRecord, markLoanDisbursed, hasActiveDefault } from '../models/loanModel.js';
import { countUserTransactions, getFirstEventDate } from '../models/transactionEventModel.js';
import { getUserById } from '../models/userModel.js';
import { disburseLoan } from './momoApiClient.js';
import { DeniedError } from '../lib/errors.js';

export async function evaluateLoanApplication(db, env, userId, requestedAmount, options = {}) {
  const { productType = 'general_advance', merchantPhone, merchantName, note } = options;

  const user = await getUserById(db, userId);
  if (!user) throw new DeniedError('USER_NOT_FOUND', 'User profile not found');

  // Hard gate 1 — KYC
  if (user.kyc_tier !== 'verified') {
    throw new DeniedError('KYC_NOT_VERIFIED', 'KYC verification required before borrowing');
  }

  // Hard gate 2 — account age
  const firstDate = await getFirstEventDate(db, userId);
  const ageDays = firstDate
    ? Math.floor((Date.now() - new Date(firstDate).getTime()) / (1000 * 60 * 60 * 24))
    : 0;
  if (ageDays < 60) {
    throw new DeniedError('ACCOUNT_TOO_NEW', `Account must be at least 60 days old (currently ${ageDays} days)`);
  }

  // Hard gate 3 — transaction history
  const txnCount = await countUserTransactions(db, userId);
  if (txnCount < 10) {
    throw new DeniedError('INSUFFICIENT_HISTORY', `At least 10 transactions required (${txnCount} found)`);
  }

  // Hard gate 4 — no active defaults
  const hasDefault = await hasActiveDefault(db, userId);
  if (hasDefault) {
    throw new DeniedError('ACTIVE_DEFAULT', 'Outstanding defaulted loan must be resolved first');
  }

  // Score + tier lookup
  const scoreRecord = await getLatestScore(db, userId);
  if (!scoreRecord) {
    throw new DeniedError('NO_SCORE', 'Credit score not yet computed. Try again after the next scoring cycle.');
  }

  // Normalize tier name (start, grow, thrive, prime or legacy bronze, silver, gold, platinum)
  const tierName = scoreRecord.tier.toLowerCase();
  let limit = await getTierLimit(db, tierName);
  if (!limit) {
    // Check legacy aliases
    const alias = tierName === 'start' ? 'bronze' : tierName === 'grow' ? 'silver' : tierName === 'thrive' ? 'gold' : 'platinum';
    limit = await getTierLimit(db, alias);
  }
  if (!limit) {
    limit = { max_amount: 5000, interest_rate: 0.05, instant_approval: 1 };
  }

  if (requestedAmount > limit.max_amount) {
    throw new DeniedError(
      'EXCEEDS_TIER_LIMIT',
      `Maximum advance for ${tierName} tier is ${limit.max_amount}. Requested: ${requestedAmount}`
    );
  }

  // Create loan record
  const loan = await createLoanRecord(db, userId, tierName, requestedAmount, limit.interest_rate);

  // ── ROUTING BASED ON 4-TIER ARCHITECTURE ──
  const isTier2Advance = productType === 'airtimeAdvance' || productType === 'airtime_advance' ||
                         productType === 'dataAdvance' || productType === 'data_advance';
  
  let disbursedRef = `MOCREDIT-${loan.id}`;
  let status = 'pending_disbursement';

  if (isTier2Advance) {
    // Tier 2 — Airtime / Data: Approved by MoCredit & queued for operator fulfilment (No fake telco endpoints)
    disbursedRef = `OPERATOR-QUEUE-${loan.id}`;
    status = 'approved_queued_operator';

    await db.prepare(
      "UPDATE loans SET disbursed_ref = ?, status = ? WHERE id = ?"
    ).bind(disbursedRef, status, loan.id).run();

    // Log fulfilment event
    try {
      await db.prepare(
        "INSERT OR IGNORE INTO transaction_events (id, user_id, type, amount, currency, counterparty_id, status, reference_id, created_at) VALUES (?, ?, ?, ?, 'ZAR', ?, 'QUEUED', ?, datetime('now'))"
      ).bind(
        `ev_${loan.id}`,
        userId,
        productType.toLowerCase(),
        requestedAmount,
        'MTN_NETWORK',
        loan.id
      ).run();
    } catch (_) {}

  } else {
    // Tier 3 / 4 Disbursements:
    // MoMo Move pays transport merchant; Emergency Finance pays user; Device/Merchant pays supplier
    let recipientMsisdn = user.momo_user_id || userId;
    if (merchantPhone) {
      recipientMsisdn = merchantPhone;
    }

    try {
      const result = await disburseLoan(
        env,
        recipientMsisdn,
        requestedAmount,
        loan.id,
        note || `${productType} disbursement for ${merchantName || userId}`
      );
      disbursedRef = result.referenceId || disbursedRef;
      status = 'disbursed';
    } catch (err) {
      if (env.DEMO_MODE === 'true' || env.DEMO_MODE === true) {
        console.warn('[decisionEngine] Live MoMo Transfer fallback to simulated success in Demo Mode:', err.message);
        status = 'disbursed';
      } else {
        console.error('[decisionEngine] Disbursement error:', err.message);
        await db.prepare("UPDATE loans SET status = 'failed' WHERE id = ?").bind(loan.id).run();
        throw new DeniedError('DISBURSEMENT_FAILED', 'Failed to disburse funds: ' + err.message);
      }
    }

    await db.prepare("UPDATE loans SET disbursed_ref = ?, status = ? WHERE id = ?")
      .bind(disbursedRef, status, loan.id).run();
  }

  return {
    approved: true,
    loan: { ...loan, status, disbursed_ref: disbursedRef, product_type: productType },
    tier: tierName,
    fulfilment: isTier2Advance
      ? 'Approved by MoCredit • Queued for Operator Fulfilment (MTN MoMo Collections shared repayment)'
      : 'Disbursed via MTN MoMo Disbursement Transfer',
    limit: {
      max_amount: limit.max_amount,
      interest_rate: limit.interest_rate,
      instant_approval: limit.instant_approval === 1,
    },
  };
}

export async function checkEligibilityPreview(db, userId) {
  const [user, scoreRecord, firstDate, txnCount, hasDefault] = await Promise.all([
    getUserById(db, userId),
    getLatestScore(db, userId),
    getFirstEventDate(db, userId),
    countUserTransactions(db, userId),
    hasActiveDefault(db, userId),
  ]);

  const ageDays = firstDate
    ? Math.floor((Date.now() - new Date(firstDate).getTime()) / (1000 * 60 * 60 * 24))
    : 0;

  let limit = null;
  if (scoreRecord) {
    limit = await getTierLimit(db, scoreRecord.tier);
  }

  const allGatesPass =
    user?.kyc_tier === 'verified' &&
    ageDays >= 60 &&
    txnCount >= 10 &&
    !hasDefault &&
    !!scoreRecord;

  return {
    user_id: userId,
    gates: {
      kyc_verified: user?.kyc_tier === 'verified',
      account_age_ok: ageDays >= 60,
      account_age_days: ageDays,
      sufficient_history: txnCount >= 10,
      txn_count: txnCount,
      no_active_default: !hasDefault,
    },
    all_gates_pass: allGatesPass,
    score: scoreRecord?.score ?? null,
    tier: scoreRecord?.tier ?? null,
    max_eligible_amount: limit?.max_amount ?? 0,
    interest_rate: limit?.interest_rate ?? null,
    instant_approval: limit?.instant_approval === 1,
  };
}
