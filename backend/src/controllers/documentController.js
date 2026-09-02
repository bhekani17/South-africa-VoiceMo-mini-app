import { getLoan, getLoanRepayments } from '../models/loanModel.js';
import { getUserById } from '../models/userModel.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';

export async function getLoanStatementHTML(c) {
  try {
    const loanId = c.req.param('loanId');
    const loan = await getLoan(c.env.DB, loanId);
    if (!loan) throw new NotFoundError('Loan');
    
    const user = await getUserById(c.env.DB, loan.user_id);
    const repayments = await getLoanRepayments(c.env.DB, loanId);

    const isSettled = loan.outstanding_balance <= 0;
    const title = isSettled ? 'Official Settlement Certificate' : 'Loan Statement';

    let repaymentsHtml = repayments.map(r => `
      <tr>
        <td style="padding: 8px; border-bottom: 1px solid #ddd;">${new Date(r.created_at).toLocaleDateString()}</td>
        <td style="padding: 8px; border-bottom: 1px solid #ddd;">R${r.amount.toFixed(2)}</td>
        <td style="padding: 8px; border-bottom: 1px solid #ddd;">${r.collections_ref || 'N/A'}</td>
      </tr>
    `).join('');

    if (repayments.length === 0) {
      repaymentsHtml = `<tr><td colspan="3" style="padding: 8px; text-align: center;">No payments recorded yet.</td></tr>`;
    }

    const html = `
      <!DOCTYPE html>
      <html>
      <head>
        <title>${title} - MoMo Credit</title>
        <style>
          body { font-family: Arial, sans-serif; padding: 40px; max-width: 800px; margin: auto; }
          .header { text-align: center; margin-bottom: 40px; }
          .settled-badge { background: #4CAF50; color: white; padding: 10px 20px; border-radius: 5px; font-weight: bold; display: inline-block; }
          table { width: 100%; border-collapse: collapse; margin-top: 20px; }
          th { background: #f4f4f4; padding: 10px; text-align: left; }
        </style>
      </head>
      <body>
        <div class="header">
          <h1>MoMo Credit</h1>
          <h2>${title}</h2>
          <p>Date Generated: ${new Date().toLocaleDateString()}</p>
        </div>
        
        <div>
          <h3>Account Details</h3>
          <p><strong>Phone Number:</strong> ${user.phone_number}</p>
          <p><strong>Loan Reference:</strong> ${loan.id}</p>
          <p><strong>Disbursed On:</strong> ${new Date(loan.created_at).toLocaleDateString()}</p>
        </div>

        <div style="margin-top: 30px;">
          <h3>Financial Ledger</h3>
          <p><strong>Principal Disbursed:</strong> R${loan.principal.toFixed(2)}</p>
          <p><strong>Fees & Interest:</strong> R${((loan.total_due - loan.principal) + (loan.penalty_fees || 0)).toFixed(2)}</p>
          <p><strong>Amount Settled:</strong> R${(loan.amount_settled || 0).toFixed(2)}</p>
          <h3 style="color: ${isSettled ? '#4CAF50' : '#D32F2F'}">Current Outstanding Balance: R${loan.outstanding_balance.toFixed(2)}</h3>
          
          ${isSettled ? '<div class="settled-badge">PAID IN FULL</div>' : ''}
        </div>

        <div style="margin-top: 40px;">
          <h3>Transaction History</h3>
          <table>
            <thead>
              <tr><th>Date</th><th>Amount Paid</th><th>Reference</th></tr>
            </thead>
            <tbody>
              ${repaymentsHtml}
            </tbody>
          </table>
        </div>
        
        <p style="margin-top: 50px; font-size: 0.8em; color: #777;">
          This document is generated automatically and serves as an official record of your account with MoMo Credit (Pty) Ltd.
        </p>
      </body>
      </html>
    `;

    return c.html(html);
  } catch (err) {
    return errorResponse(c, err);
  }
}
