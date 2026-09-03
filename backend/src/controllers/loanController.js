import { getUserById } from '../models/userModel.js';
import { getLoan, getUserLoans, createRepaymentRecord, getLoanRepayments } from '../models/loanModel.js';
import { evaluateLoanApplication, checkEligibilityPreview } from '../services/decisionEngine.js';
import { requestToPay, formatMsisdn } from '../services/momoApiClient.js';
import { errorResponse, NotFoundError, DeniedError } from '../lib/errors.js';

export async function applyLoanController(c) {
  try {
    const body = await c.req.json();
    const { user_id, amount, product_type, merchant_phone, merchant_name, note } = body;

    if (!user_id || !amount) {
      return c.json({ error: 'MISSING_FIELDS', message: 'user_id and amount are required' }, 400);
    }

    const requestedAmount = parseFloat(amount);
    if (isNaN(requestedAmount) || requestedAmount <= 0) {
      return c.json({ error: 'INVALID_AMOUNT', message: 'amount must be a positive number' }, 400);
    }

    const result = await evaluateLoanApplication(c.env.DB, c.env, user_id, requestedAmount, {
      productType: product_type || 'general_advance',
      merchantPhone: merchant_phone,
      merchantName: merchant_name,
      note,
    });

    return c.json(result, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getUserLoansController(c) {
  try {
    const userId = c.req.param('userId');
    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    const loans = await getUserLoans(c.env.DB, userId);

    const loansWithRepayments = await Promise.all(
      loans.map(async (loan) => {
        const repayments = await getLoanRepayments(c.env.DB, loan.id);
        const totalPaid = repayments.reduce((s, r) => s + r.amount, 0);
        return {
          ...loan,
          amount_paid: totalPaid,
          outstanding_balance: Math.max(0, (loan.total_due || 0) - totalPaid),
          repayments,
        };
      })
    );

    return c.json({ user_id: userId, loans: loansWithRepayments, total: loans.length });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function repayLoanController(c) {
  try {
    const loanId = c.req.param('loanId');
    const body = await c.req.json();
    const repayAmount = parseFloat(body.amount);

    if (isNaN(repayAmount) || repayAmount <= 0) {
      return c.json({ error: 'INVALID_AMOUNT', message: 'Repayment amount must be a positive number' }, 400);
    }

    const loan = await getLoan(c.env.DB, loanId);
    if (!loan) throw new NotFoundError('Loan');

    if (['completed', 'cancelled'].includes(loan.status)) {
      return c.json({ error: 'LOAN_CLOSED', message: `Loan is already ${loan.status}` }, 400);
    }

    const user = await getUserById(c.env.DB, loan.user_id);
    const payerPhone = user?.phone_number ? formatMsisdn(user.phone_number) : null;

    let collectionsRef = `REPAY-${loanId}-${Date.now()}`;

    if (payerPhone) {
      try {
        const result = await requestToPay(
          c.env,
          payerPhone,
          repayAmount,
          collectionsRef,
          `MoCredit loan repayment - ${loanId}`
        );
        collectionsRef = result.referenceId || collectionsRef;
      } catch (momoErr) {
        if (c.env.DEMO_MODE !== 'true' && c.env.DEMO_MODE !== true) {
          return c.json({ error: 'PAYMENT_FAILED', message: 'MoMo collection failed: ' + momoErr.message }, 502);
        }
        console.warn('[repayLoan] Demo mode — simulating collection success');
      }
    }

    const repayRecord = await createRepaymentRecord(c.env.DB, loanId, repayAmount, collectionsRef);

    const updatedLoan = await getLoan(c.env.DB, loanId);
    const repayments = await getLoanRepayments(c.env.DB, loanId);
    const totalPaid = repayments.reduce((s, r) => s + r.amount, 0);
    const outstanding = Math.max(0, (updatedLoan.total_due || 0) - totalPaid);

    return c.json({
      success: true,
      loan_id: loanId,
      amount_paid: repayAmount,
      collections_ref: collectionsRef,
      outstanding_balance: outstanding,
      status: updatedLoan.status,
      message: outstanding <= 0
        ? 'Loan fully repaid. Well done!'
        : `Repayment processed. Outstanding: R${outstanding.toFixed(2)}`,
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function rolloverLoanController(c) {
  try {
    const loanId = c.req.param('loanId');
    const loan = await getLoan(c.env.DB, loanId);
    if (!loan) throw new NotFoundError('Loan');

    if (!['disbursed', 'repaying', 'overdue'].includes(loan.status)) {
      throw new DeniedError('LOAN_NOT_ELIGIBLE', `Cannot roll over a loan with status: ${loan.status}`);
    }

    const ROLLOVER_FEE = 50;
    const newDueDate = new Date(
      new Date(loan.due_date).getTime() + 14 * 24 * 60 * 60 * 1000
    ).toISOString();

    await c.env.DB.prepare(
      `UPDATE loans
         SET due_date = ?,
             outstanding_balance = outstanding_balance + ?,
             total_due = total_due + ?,
             status = 'repaying',
             updated_at = datetime('now')
       WHERE id = ?`
    ).bind(newDueDate, ROLLOVER_FEE, ROLLOVER_FEE, loanId).run();

    const updatedLoan = await getLoan(c.env.DB, loanId);

    return c.json({
      success: true,
      loan_id: loanId,
      new_due_date: newDueDate,
      rollover_fee: ROLLOVER_FEE,
      new_outstanding_balance: updatedLoan.outstanding_balance,
      message: `Loan extended by 14 days. R${ROLLOVER_FEE} rollover fee added.`,
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getLoanStatementController(c) {
  try {
    const loanId = c.req.param('loanId');
    const loan = await getLoan(c.env.DB, loanId);
    if (!loan) throw new NotFoundError('Loan');

    const repayments = await getLoanRepayments(c.env.DB, loanId);
    const totalPaid = repayments.reduce((s, r) => s + r.amount, 0);
    const outstanding = Math.max(0, (loan.total_due || 0) - totalPaid);

    const html = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>MoCredit Loan Statement</title>
<style>
  body { font-family: Arial, sans-serif; background: #0A1628; color: #F5F5F5; padding: 20px; margin: 0; }
  .card { background: #1A2840; border-radius: 12px; padding: 20px; margin-bottom: 16px; }
  h1 { color: #FFD700; font-size: 22px; margin: 0 0 4px; }
  .label { color: #9CA3AF; font-size: 12px; }
  .value { font-weight: bold; font-size: 15px; }
  .row { display: flex; justify-content: space-between; margin-bottom: 12px; }
  .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: bold; }
  .badge-green { background: rgba(16,185,129,0.2); color: #10B981; }
  .badge-yellow { background: rgba(255,215,0,0.2); color: #FFD700; }
  .badge-red { background: rgba(239,68,68,0.2); color: #EF4444; }
  table { width: 100%; border-collapse: collapse; }
  th { color: #9CA3AF; font-size: 12px; text-align: left; padding-bottom: 8px; border-bottom: 1px solid #2A3F5A; }
  td { padding: 10px 0; border-bottom: 1px solid #1F3050; font-size: 13px; }
</style>
</head>
<body>
<div class="card">
  <h1>MoCredit Loan Statement</h1>
  <div class="label">Loan ID: ${loanId}</div>
</div>
<div class="card">
  <div class="row"><div><div class="label">Principal</div><div class="value">R ${parseFloat(loan.principal).toFixed(2)}</div></div>
  <div><div class="label">Total Due</div><div class="value">R ${parseFloat(loan.total_due).toFixed(2)}</div></div></div>
  <div class="row"><div><div class="label">Interest Rate</div><div class="value">${((loan.interest_rate || 0) * 100).toFixed(1)}%</div></div>
  <div><div class="label">Due Date</div><div class="value">${loan.due_date ? new Date(loan.due_date).toLocaleDateString('en-ZA') : 'N/A'}</div></div></div>
  <div class="row"><div><div class="label">Amount Paid</div><div class="value" style="color:#10B981">R ${totalPaid.toFixed(2)}</div></div>
  <div><div class="label">Outstanding</div><div class="value" style="color:${outstanding > 0 ? '#EF4444' : '#10B981'}">R ${outstanding.toFixed(2)}</div></div></div>
  <div><div class="label">Status</div>
  <span class="badge ${loan.status === 'completed' ? 'badge-green' : loan.status === 'defaulted' ? 'badge-red' : 'badge-yellow'}">${(loan.status || '').toUpperCase()}</span></div>
</div>
${repayments.length > 0 ? `
<div class="card">
  <div style="font-weight:bold;margin-bottom:12px">Repayment History</div>
  <table>
    <tr><th>Date</th><th>Amount</th><th>Reference</th></tr>
    ${repayments.map(r => `<tr><td>${new Date(r.created_at).toLocaleDateString('en-ZA')}</td><td>R ${parseFloat(r.amount).toFixed(2)}</td><td style="color:#9CA3AF;font-size:11px">${r.collections_ref || '-'}</td></tr>`).join('')}
  </table>
</div>` : ''}
</body>
</html>`;

    return new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8' } });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getLoanEligibilityController(c) {
  try {
    const userId = c.req.param('userId');
    const preview = await checkEligibilityPreview(c.env.DB, userId);
    return c.json(preview);
  } catch (err) {
    return errorResponse(c, err);
  }
}
