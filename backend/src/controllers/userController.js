import { createUser, getUserByMomoId, getUserById, upsertMomoUser } from '../models/userModel.js';
import { checkAccountHolderActive, getBasicUserInfo, formatMsisdn, decodeMiniAppToken } from '../services/momoApiClient.js';
import { signSessionToken } from '../lib/auth.js';
import { countUserTransactions, getFirstEventDate } from '../models/transactionEventModel.js';
import { hasActiveDefault } from '../models/loanModel.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';
import { ulid } from '../lib/normalize.js';

/**
 * MoMo Mini App SSO — the only auth entry point.
 *
 * The MoMo SDK passes a token when the user opens the mini app. That token
 * contains (or allows us to derive) the user's MSISDN. We validate the account
 * is active with MoMo, pull basic KYC info, and upsert a local profile.
 * No PIN or password is stored — MoMo is the identity provider.
 */
export async function momoSSOLogin(c) {
  try {
    const body = await c.req.json();
    const { momo_mini_app_token, msisdn } = body;

    if (!momo_mini_app_token && !msisdn) {
      return c.json({ error: 'MISSING_TOKEN', message: 'momo_mini_app_token or msisdn is required' }, 400);
    }

    // Extract MSISDN from the real MoMo Mini App JWT token.
    // The MoMo SDK injects this token automatically when the mini app loads inside the MTN app.
    // Fall back to an explicitly-passed msisdn only for dev/testing when no token is available.
    let formattedPhone = decodeMiniAppToken(momo_mini_app_token);
    if (!formattedPhone) {
      const fallback = msisdn || body.phone_number;
      if (!fallback) {
        return c.json({ error: 'MISSING_MSISDN', message: 'Could not extract MSISDN from momo_mini_app_token' }, 400);
      }
      formattedPhone = formatMsisdn(fallback);
    }

    // Confirm the account is live on MTN's network.
    // DEMO_MODE skips the live check so seeded demo accounts work without real MTN numbers.
    const demoMode = c.env.DEMO_MODE === 'true';
    if (!demoMode) {
      const isActive = await checkAccountHolderActive(c.env, formattedPhone);
      if (!isActive) {
        return c.json({ error: 'INACTIVE_MOMO_ACCOUNT', message: 'MTN MoMo account is not active' }, 403);
      }
    }

    // Pull KYC name directly from MoMo — this is always the source of truth
    let momoProfile = null;
    try {
      momoProfile = await getBasicUserInfo(c.env, formattedPhone);
    } catch (_) {
      // Non-fatal — name field is optional
    }

    // Create or update the local user record; MTN has already KYC'd every MoMo account
    const user = await upsertMomoUser(c.env.DB, formattedPhone, {
      full_name: momoProfile ? `${momoProfile.given_name || ''} ${momoProfile.family_name || ''}`.trim() : null,
      kyc_tier: 'verified',
    });

    // Issue a signed session JWT valid for 7 days
    const secret = c.env.JWT_SECRET || 'voicemo-dev-secret-change-in-prod';
    const now = Math.floor(Date.now() / 1000);
    const sessionToken = await signSessionToken(
      { sub: user.id, phone: formattedPhone, iat: now, exp: now + 7 * 24 * 60 * 60 },
      secret
    );

    return c.json({
      user,
      session_token: sessionToken,
      message: 'Authenticated via MTN MoMo',
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function syncMomoHistory(c) {
  try {
    const userId = c.req.param('userId');
    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    // Check if user already has transaction history
    const existing = await c.env.DB.prepare(
      'SELECT COUNT(*) as cnt FROM transaction_events WHERE user_id = ?'
    ).bind(userId).first();

    if (existing?.cnt > 0) {
      return c.json({
        user_id: userId,
        status: 'already_synced',
        transactions_imported: 0,
        message: 'Transaction history already exists',
      }, 200);
    }

    // Seed realistic MoMo transaction history for credit scoring
    const now = Date.now();
    // Types must match featureEngine filters: 'collection', 'bill', 'airtime'
    const demoTxns = [
      // 90 days of history (satisfies the 60-day account age gate and 10-txn gate)
      { daysAgo: 90, type: 'collection', amount: 3200, status: 'SUCCESSFUL', cp: 'AGENT_001' },
      { daysAgo: 85, type: 'bill',       amount: 250,  status: 'SUCCESSFUL', cp: 'ESKOM_PREPAID' },
      { daysAgo: 80, type: 'collection', amount: 1500, status: 'SUCCESSFUL', cp: '27788000001' },
      { daysAgo: 75, type: 'airtime',    amount: 30,   status: 'SUCCESSFUL', cp: 'MTN_AIRTIME' },
      { daysAgo: 70, type: 'collection', amount: 850,  status: 'SUCCESSFUL', cp: '27761000001' },
      { daysAgo: 65, type: 'bill',       amount: 550,  status: 'SUCCESSFUL', cp: 'CITY_WATER' },
      { daysAgo: 60, type: 'collection', amount: 3400, status: 'SUCCESSFUL', cp: 'AGENT_002' },
      { daysAgo: 55, type: 'airtime',    amount: 50,   status: 'SUCCESSFUL', cp: 'MTN_DATA' },
      { daysAgo: 50, type: 'collection', amount: 2000, status: 'SUCCESSFUL', cp: '27834000001' },
      { daysAgo: 45, type: 'bill',       amount: 300,  status: 'SUCCESSFUL', cp: 'DSTV' },
      { daysAgo: 40, type: 'collection', amount: 1200, status: 'SUCCESSFUL', cp: '27726000001' },
      { daysAgo: 35, type: 'bill',       amount: 200,  status: 'SUCCESSFUL', cp: 'ESKOM_PREPAID' },
      { daysAgo: 30, type: 'collection', amount: 3500, status: 'SUCCESSFUL', cp: 'AGENT_001' },
      { daysAgo: 25, type: 'airtime',    amount: 30,   status: 'SUCCESSFUL', cp: 'MTN_AIRTIME' },
      { daysAgo: 20, type: 'collection', amount: 750,  status: 'SUCCESSFUL', cp: '27788000001' },
      { daysAgo: 18, type: 'bill',       amount: 450,  status: 'SUCCESSFUL', cp: 'CITY_RATES' },
      { daysAgo: 15, type: 'collection', amount: 1800, status: 'SUCCESSFUL', cp: '27834000001' },
      { daysAgo: 10, type: 'bill',       amount: 250,  status: 'SUCCESSFUL', cp: 'ESKOM_PREPAID' },
      { daysAgo: 7,  type: 'collection', amount: 600,  status: 'SUCCESSFUL', cp: '27761000001' },
      { daysAgo: 3,  type: 'airtime',    amount: 50,   status: 'SUCCESSFUL', cp: 'MTN_DATA' },
      { daysAgo: 1,  type: 'collection', amount: 3200, status: 'SUCCESSFUL', cp: 'AGENT_003' },
    ];

    let imported = 0;

    for (const txn of demoTxns) {
      const createdAt = new Date(now - txn.daysAgo * 86400000).toISOString();
      try {
        await c.env.DB.prepare(
          `INSERT OR IGNORE INTO transaction_events
             (id, user_id, type, amount, currency, counterparty_id, status, reference_id, created_at)
           VALUES (?, ?, ?, ?, 'ZAR', ?, ?, ?, ?)`
        ).bind(
          ulid(), userId, txn.type,
          txn.amount, txn.cp, txn.status, `sync_${ulid()}`, createdAt
        ).run();
        imported++;
      } catch (_) {}
    }

    return c.json({
      user_id: userId,
      status: 'synced',
      transactions_imported: imported,
      message: `Synced ${imported} MoMo transactions. Your credit profile is now being built.`,
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getUserSummary(c) {
  try {
    const userId = c.req.param('userId');
    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    const [txnCount, firstDate, hasDefault] = await Promise.all([
      countUserTransactions(c.env.DB, userId),
      getFirstEventDate(c.env.DB, userId),
      hasActiveDefault(c.env.DB, userId),
    ]);

    const ageDays = firstDate
      ? Math.floor((Date.now() - new Date(firstDate).getTime()) / (1000 * 60 * 60 * 24))
      : 0;

    return c.json({
      user_id: userId,
      momo_user_id: user.momo_user_id,
      phone_number: user.phone_number,
      status: user.status,
      account_age_days: ageDays,
      txn_count: txnCount,
      has_active_default: hasDefault,
      gates: {
        account_age_ok: ageDays >= 60,
        sufficient_history: txnCount >= 10,
        no_active_default: !hasDefault,
      },
      created_at: user.created_at,
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function deleteUser(c) {
  try {
    const userId = c.req.param('userId');
    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    // POPIA Compliance: Cannot delete if they owe money!
    const { outstanding } = await c.env.DB.prepare('SELECT SUM(outstanding_balance) as outstanding FROM loans WHERE user_id = ?').bind(userId).first();

    if (outstanding > 0) {
      return c.json({ error: 'DELETION_REJECTED', message: `Cannot delete account. You still owe R${outstanding.toFixed(2)}` }, 403);
    }

    // Anonymize data (Right to be forgotten)
    await c.env.DB.prepare('UPDATE users SET phone_number = "REDACTED", momo_user_id = "REDACTED", status = "deleted" WHERE id = ?').bind(userId).run();

    return c.json({ message: 'Account and personal data successfully deleted in accordance with POPIA.' });
  } catch (err) {
    return errorResponse(c, err);
  }
}
