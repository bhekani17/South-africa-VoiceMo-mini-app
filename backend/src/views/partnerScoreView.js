function scoreBand(score) {
  if (score == null) return 'unknown';
  if (score >= 800) return 'very_high';
  if (score >= 600) return 'high';
  if (score >= 400) return 'medium';
  return 'low';
}

function riskLevel(tier) {
  const map = { platinum: 'very_low', gold: 'low', silver: 'medium', bronze: 'high' };
  return map[tier] || 'unknown';
}

export function partnerScoreResponse(userId, scoreRecord) {
  return {
    user_id: userId,
    score: scoreRecord?.score ?? null,
    tier: scoreRecord?.tier ?? null,
    score_band: scoreBand(scoreRecord?.score),
    risk_level: riskLevel(scoreRecord?.tier),
    computed_at: scoreRecord?.computed_at ?? null,
  };
}

export function bnplRiskResponse(userId, scoreRecord, amount) {
  const tier = scoreRecord?.tier || 'bronze';
  const score = scoreRecord?.score || 0;
  const tierMaxAmounts = { bronze: 500, silver: 2000, gold: 5000, platinum: 10000 };
  const maxAllowed = tierMaxAmounts[tier] || 0;
  const approved = score >= 300 && amount <= maxAllowed;

  return {
    user_id: userId,
    score,
    tier,
    score_band: scoreBand(score),
    risk_level: riskLevel(tier),
    requested_amount: amount,
    approved,
    max_approved_amount: maxAllowed,
    decline_reason: !approved
      ? score < 300
        ? 'SCORE_TOO_LOW'
        : 'EXCEEDS_TIER_LIMIT'
      : null,
  };
}

export function underwritingReportResponse(userId, scoreRecord, features) {
  return {
    user_id: userId,
    score: scoreRecord?.score ?? null,
    tier: scoreRecord?.tier ?? null,
    score_band: scoreBand(scoreRecord?.score),
    risk_level: riskLevel(scoreRecord?.tier),
    features: features
      ? {
          avg_monthly_inflow: features.avg_monthly_inflow,
          inflow_regularity: features.inflow_regularity,
          balance_floor_ratio: features.balance_floor_ratio,
          txn_frequency_30d: features.txn_frequency_30d,
          bill_payment_ontime_rate: features.bill_payment_ontime_rate,
          repayment_success_rate: features.repayment_success_rate,
          account_age_days: features.account_age_days,
          kyc_tier: features.kyc_tier,
          features_computed_at: features.computed_at,
        }
      : null,
    generated_at: new Date().toISOString(),
  };
}
