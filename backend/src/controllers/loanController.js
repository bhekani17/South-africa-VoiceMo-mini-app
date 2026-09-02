import { evaluateLoanApplication } from '../services/decisionEngine.js';
import { getLoan, getUserLoans, getLoanRepayments, createRepaymentRecord } from '../models/loanModel.js';
import { getUserById } from '../models/userModel.js';
import { requestToPay } from '../services/momoApiClient.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';

export async function applyForLoan(c) {
  try {
    const body = await c.req.json();
    const { user_id, amount } = body;
    if (!user_id || !amount) return c.json({ error: 'MISSING_FIELDS', message: 'user_id and amount required' }, 400);

    // decisionEngine handles eligibility, creates the loan record, disburses via MoMo, and marks it disbursed
    const result = await evaluateLoanApplication(c.env.DB, c.env, user_id, parseFloat(amount));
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
    
    // Update Granular Ledger
    const newSettled = (loan.amount_settled || 0) + amountToPay;
    const newOutstanding = Math.max(0, loan.outstanding_balance - amountToPay);
    const newStatus = newOutstanding <= 0 ? 'paid' : loan.status;

    await c.env.DB.prepare('UPDATE loans SET amount_settled = ?, outstanding_balance = ?, status = ? WHERE id = ?')
      .bind(newSettled, newOutstanding, newStatus, loanId)
      .run();

    await createRepaymentRecord(c.env.DB, loanId, amountToPay, rtpResult.referenceId);

    // If fully paid, give them +30 XP!
    if (newStatus === 'paid') {
      await c.env.DB.prepare('UPDATE users SET xp = xp + 30 WHERE id = ?').bind(user.id).run();
    }

    return c.json({ 
      message: `Repayment of R${amountToPay} processing via MoMo.`,
      status: newStatus,
      outstanding_balance: newOutstanding,
      xp_awarded: newStatus === 'paid' ? 30 : 0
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
