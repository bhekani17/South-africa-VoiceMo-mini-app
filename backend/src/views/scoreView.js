const TIER_INFO = {
  start:    { label: 'Tier 1 — START',   max_loan: 0,     next_tier: 'GROW',   interest_rate: 0.00, products: ['Credit Health assessment', 'Score', 'Recommendations'] },
  grow:     { label: 'Tier 2 — GROW',    max_loan: 500,   next_tier: 'THRIVE', interest_rate: 0.05, products: ['Airtime Advance', 'Data Advance'] },
  thrive:   { label: 'Tier 3 — THRIVE',  max_loan: 3000,  next_tier: 'PRIME',  interest_rate: 0.04, products: ['MoMo Move', 'Emergency Finance'] },
  prime:    { label: 'Tier 4 — PRIME',   max_loan: 10000, next_tier: null,     interest_rate: 0.03, products: ['Device Finance', 'Merchant Finance', 'Partner Offers'] },
  // Backward compatibility aliases
  bronze:   { label: 'Tier 1 — START',   max_loan: 0,     next_tier: 'GROW',   interest_rate: 0.00, products: ['Credit Health assessment', 'Score', 'Recommendations'] },
  silver:   { label: 'Tier 2 — GROW',    max_loan: 500,   next_tier: 'THRIVE', interest_rate: 0.05, products: ['Airtime Advance', 'Data Advance'] },
  gold:     { label: 'Tier 3 — THRIVE',  max_loan: 3000,  next_tier: 'PRIME',  interest_rate: 0.04, products: ['MoMo Move', 'Emergency Finance'] },
  platinum: { label: 'Tier 4 — PRIME',   max_loan: 10000, next_tier: null,     interest_rate: 0.03, products: ['Device Finance', 'Merchant Finance', 'Partner Offers'] },
};

export function scoreResponse(score, tier, breakdown, computedAt) {
  const normTier = (tier || 'start').toLowerCase();
  return {
    score,
    tier: normTier,
    tier_info: TIER_INFO[normTier] || TIER_INFO.start,
    breakdown,
    computed_at: computedAt || new Date().toISOString(),
  };
}

export function scoreTipsResponse(features, score) {
  const tips = [];

  if ((features?.repayment_success_rate ?? 1) < 0.9) {
    tips.push({ category: 'repayment', priority: 'high', tip: 'Repay your loans on time — repayment history is the single biggest factor (35%) in your score.' });
  }
  if ((features?.bill_payment_ontime_rate ?? 0.5) < 0.8) {
    tips.push({ category: 'bill_payment', priority: 'medium', tip: 'Pay your bills on time. Even 2–3 more on-time payments will move your bill-payment score.' });
  }
  if ((features?.txn_frequency_30d ?? 0) < 15) {
    tips.push({ category: 'consistency', priority: 'medium', tip: 'Use your MoMo wallet daily for airtime, groceries, or transfers to improve consistency.' });
  }
  if ((features?.kyc_tier ?? 'basic') === 'basic') {
    tips.push({ category: 'account_age_kyc', priority: 'medium', tip: 'Complete full KYC verification to unlock a 20% boost on your account score category.' });
  }
  if ((features?.balance_floor_ratio ?? 0) < 0.5) {
    tips.push({ category: 'balance_stability', priority: 'low', tip: 'Keep a balance in your wallet more days each month to improve your stability score.' });
  }
  if ((features?.avg_monthly_inflow ?? 0) === 0) {
    tips.push({ category: 'income_regularity', priority: 'high', tip: 'Receive income or transfers regularly into your wallet to establish an income profile.' });
  }

  if (tips.length === 0) {
    tips.push({ category: 'general', priority: 'low', tip: "You're doing great! Keep up your current financial habits to maintain your score." });
  }

  return { score, tips };
}
