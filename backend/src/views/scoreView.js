const TIER_INFO = {
  bronze:   { label: 'Bronze',   max_loan: 500,   next_tier: 'Silver',   interest_rate: 0.15 },
  silver:   { label: 'Silver',   max_loan: 2000,  next_tier: 'Gold',     interest_rate: 0.12 },
  gold:     { label: 'Gold',     max_loan: 5000,  next_tier: 'Platinum', interest_rate: 0.09 },
  platinum: { label: 'Platinum', max_loan: 10000, next_tier: null,       interest_rate: 0.06 },
};

export function scoreResponse(score, tier, breakdown, computedAt) {
  return {
    score,
    tier,
    tier_info: TIER_INFO[tier] || TIER_INFO.bronze,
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
