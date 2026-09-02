import { getLatestScore } from '../models/userScoreModel.js';
import { getTierLimit } from '../models/scoringConfigModel.js';
import { createLoanRecord, markLoanDisbursed, hasActiveDefault } from '../models/loanModel.js';
import { countUserTransactions, getFirstEventDate } from '../models/transactionEventModel.js';
import { getUserById } from '../models/userModel.js';
import { disburseLoan } from './momoApiClient.js';
import { DeniedError } from '../lib/errors.js';

export async function evaluateLoanApplication(db, env, userId, requestedAmount) {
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

  const limit = await getTierLimit(db, scoreRecord.tier);
  if (!limit) throw new DeniedError('NO_TIER_LIMIT', 'Tier configuration error — contact support');

  if (requestedAmount > limit.max_amount) {
    throw new DeniedError(
      'EXCEEDS_TIER_LIMIT',
      `Maximum loan for ${scoreRecord.tier} tier is ${limit.max_amount}. Requested: ${requestedAmount}`
    );
  }

  // Create pending loan record
  const loan = await createLoanRecord(db, userId, scoreRecord.tier, requestedAmount, limit.interest_rate);

  // Disburse via MTN MoMo
  let disbursedRef = `MOCK-${loan.id}`;
  try {
    const result = await disburseLoan(env, user.momo_user_id || userId, requestedAmount, loan.id);
    disbursedRef = result.referenceId || disbursedRef;
  } catch (err) {
    console.error('[decisionEngine] Disbursement error:', err.message);
    // DO NOT swallow error in production. Delete the pending loan or mark failed.
    await db.prepare("UPDATE loans SET status = 'failed' WHERE id = ?").bind(loan.id).run();
    throw new DeniedError('DISBURSEMENT_FAILED', 'Failed to disburse funds: ' + err.message);
  }

  // Update loan to reflect the disbursement initiation
  await db.prepare("UPDATE loans SET disbursed_ref = ?, status = 'pending_disbursement' WHERE id = ?").bind(disbursedRef, loan.id).run();

  return {
    approved: true,
    loan: { ...loan, status: 'pending_disbursement', disbursed_ref: disbursedRef },
    tier: scoreRecord.tier,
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
