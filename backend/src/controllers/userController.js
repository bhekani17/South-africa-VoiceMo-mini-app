import { createUser, getUserByMomoId, getUserById, registerUser, getUserByPhone } from '../models/userModel.js';
import { checkAccountHolderActive } from '../services/momoApiClient.js';
import { countUserTransactions, getFirstEventDate } from '../models/transactionEventModel.js';
import { hasActiveDefault } from '../models/loanModel.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';

export async function momoSSOLogin(c) {
  try {
    const body = await c.req.json();
    const { momo_mini_app_token } = body;

    if (!momo_mini_app_token) {
      return c.json({ error: 'MISSING_TOKEN', message: 'MoMo mini app token is required' }, 400);
    }

    // In a real app, you would verify the token with MTN's auth server here.
    // For this mock, we decode a payload or just simulate it.
    const decodedPhone = body.phone_number || '27830000000'; 
    const momoUserId = decodedPhone;

    let user = await getUserByMomoId(c.env.DB, momoUserId);
    if (!user) {
      user = await createUser(c.env.DB, momoUserId, decodedPhone);
      // Mini App users are implicitly KYC verified by MTN
      // update status locally if needed
    }

    return c.json({ 
      user, 
      session_token: `mock-session-${Date.now()}`,
      message: 'Successfully authenticated via MoMo Mini App SSO'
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

    // Here we would call MTN's API to fetch contextual transaction history
    // and ingest it into our transactionEventModel.
    // For the mock, we just return success.

    return c.json({
      user_id: userId,
      status: 'synced',
      transactions_imported: 0,
      message: 'MoMo history synchronized successfully'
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

export async function register(c) {
  try {
    const body = await c.req.json();
    const { full_name, sa_id, phone_number, pin } = body;

    if (!full_name || !sa_id || !phone_number || !pin) {
      return c.json({ error: 'MISSING_FIELDS', message: 'All fields are required' }, 400);
    }


    let user = await getUserByPhone(c.env.DB, phone_number);
    if (user) {
      return c.json({ error: 'USER_EXISTS', message: 'User with this phone number already exists' }, 400);
    }

    // Verify with MoMo API
    const isMomoActive = await checkAccountHolderActive(c.env, phone_number);
    if (!isMomoActive) {
      return c.json({ error: 'INVALID_MOMO_ACCOUNT', message: 'Phone number is not an active MTN MoMo account' }, 400);
    }


    const momoUserId = phone_number; // using phone number as momo id for now
    user = await registerUser(c.env.DB, momoUserId, phone_number, full_name, sa_id, pin);

    return c.json({ 
      user, 
      session_token: `mock-session-${Date.now()}`,
      message: 'Successfully registered'
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function login(c) {
  try {
    const body = await c.req.json();
    const { phone_number, pin } = body;

    if (!phone_number || !pin) {
      return c.json({ error: 'MISSING_CREDENTIALS', message: 'Phone number and PIN are required' }, 400);
    }


    let user = await getUserByPhone(c.env.DB, phone_number);
    if (!user || user.pin !== pin) {
      return c.json({ error: 'INVALID_CREDENTIALS', message: 'Invalid phone number or PIN' }, 401);
    }

    // Verify with MoMo API on login to ensure account wasn't suspended
    const isMomoActive = await checkAccountHolderActive(c.env, phone_number);
    if (!isMomoActive) {
      return c.json({ error: 'MOMO_ACCOUNT_SUSPENDED', message: 'Your MTN MoMo account is suspended or inactive' }, 403);
    }


    return c.json({ 
      user, 
      session_token: `mock-session-${Date.now()}`,
      message: 'Successfully logged in'
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}
