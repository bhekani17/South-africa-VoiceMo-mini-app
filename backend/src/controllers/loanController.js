import { evaluateLoanApplication } from '../services/decisionEngine.js';
import { getLoan, getUserLoans, getLoanRepayments, createRepaymentRecord } from '../models/loanModel.js';
import { getUserById } from '../models/userModel.js';
import { requestToPay } from '../services/momoApiClient.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';

export async function applyForLoan(c) {
  try {
    const body = await c.req.json();
    const { user_id, amount, product_type, merchant_phone, merchant_name, note } = body;
    if (!user_id || !amount) return c.json({ error: 'MISSING_FIELDS', message: 'user_id and amount required' }, 400);

    // decisionEngine handles 4-tier routing, underwriting, MoMo Collections vs Disbursements, and queues
    const result = await evaluateLoanApplication(c.env.DB, c.env, user_id, parseFloat(amount), {
      productType: product_type,
      merchantPhone: merchant_phone,
      merchantName: merchant_name,
      note,
    });
    return c.json(result, 201);
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function repayLoan(c) {
  try {
    const loanId = c.req.param('loanId');
    const body = await c.req.json();
    const loan = await getLoan(c.env.DB, loanId);
    if (!loan) throw new NotFoundError('Loan');

    const amountToPay = parseFloat(body.amount);
    if (amountToPay <= 0) return c.json({ error: 'INVALID_AMOUNT' }, 400);

    const user = await getUserById(c.env.DB, loan.user_id);
    
    // Trigger MoMo RequestToPay SDK/API
    const rtpResult = await requestToPay(c.env, user.momo_user_id, amountToPay, loanId);
    
    // Do NOT update granular ledger synchronously here!
    // The webhook will do it when the user actually approves the prompt and the transaction is SUCCESSFUL.

    // Just insert a PENDING repayment record
    await c.env.DB.prepare(
      `INSERT INTO loan_repayments (id, loan_id, amount, status, collections_ref, created_at)
       VALUES (lower(hex(randomblob(16))), ?, ?, 'pending', ?, datetime('now'))`
    ).bind(loanId, amountToPay, rtpResult.referenceId).run();

    return c.json({ 
      message: `Repayment of R${amountToPay} processing via MoMo. Check your phone to approve.`,
      status: 'pending',
      outstanding_balance: loan.outstanding_balance,
      xp_awarded: 0
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function rolloverLoan(c) {
  try {
    const loanId = c.req.param('loanId');
    const loan = await getLoan(c.env.DB, loanId);
    
    const fee = 50.00;
    const newOutstanding = loan.outstanding_balance + fee;
    const newPenalty = (loan.penalty_fees || 0) + fee;
    
    await c.env.DB.prepare('UPDATE loans SET outstanding_balance = ?, penalty_fees = ?, rollover_count = rollover_count + 1 WHERE id = ?')
      .bind(newOutstanding, newPenalty, loanId).run();

    return c.json({ message: 'Rollover applied. R50 fee added.', outstanding_balance: newOutstanding });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function listUserLoans(c) {
  try {
    const userId = c.req.param('userId');
    const loans = await getUserLoans(c.env.DB, userId);
    return c.json({ user_id: userId, loans });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getLoanDetail(c) {
  try {
    const loanId = c.req.param('loanId');
    const loan = await getLoan(c.env.DB, loanId);
    return c.json({ loan });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function checkLoanPaymentStatus(c) {
  try {
    const referenceId = c.req.param('referenceId');
    const { checkRequestToPayStatus } = await import('../services/momoApiClient.js');
    const statusData = await checkRequestToPayStatus(c.env, referenceId);
    return c.json({ referenceId, momo_status: statusData });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getMomoWalletBalance(c) {
  try {
    const product = c.req.query('product') || 'collection';
    const { getAccountBalance } = await import('../services/momoApiClient.js');
    const balance = await getAccountBalance(c.env, product);
    return c.json({ balance });
  } catch (err) {
    return errorResponse(c, err);
  }
}
