export function loanResponse(loan, repayments = []) {
  return {
    id: loan.id,
    user_id: loan.user_id,
    tier_at_issuance: loan.tier_at_issuance,
    principal: loan.principal,
    interest_rate: loan.interest_rate,
    total_due: loan.total_due,
    status: loan.status,
    disbursed_ref: loan.disbursed_ref || null,
    due_date: loan.due_date,
    created_at: loan.created_at,
    updated_at: loan.updated_at,
    repayments: repayments.map(r => ({
      id: r.id,
      amount: r.amount,
      status: r.status,
      collections_ref: r.collections_ref,
      created_at: r.created_at,
    })),
  };
}

export function loanScheduleResponse(loan, repayments) {
  const completed = repayments.filter(r => r.status === 'completed');
  const totalPaid = completed.reduce((s, r) => s + r.amount, 0);
  const remaining = Math.max(0, parseFloat((loan.total_due - totalPaid).toFixed(2)));

  return {
    loan_id: loan.id,
    principal: loan.principal,
    interest_rate: loan.interest_rate,
    total_due: loan.total_due,
    total_paid: parseFloat(totalPaid.toFixed(2)),
    remaining,
    due_date: loan.due_date,
    status: loan.status,
    is_overdue: loan.due_date && new Date(loan.due_date) < new Date() && loan.status !== 'completed',
    repayments: repayments.map(r => ({
      id: r.id,
      amount: r.amount,
      status: r.status,
      collections_ref: r.collections_ref,
      date: r.created_at,
    })),
  };
}
