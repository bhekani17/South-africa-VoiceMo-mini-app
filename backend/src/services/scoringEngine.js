import { getUserFeatures, getAllFeatureValues } from '../models/userFeatureModel.js';
import { getScoringWeights } from '../models/scoringConfigModel.js';
import { saveScore } from '../models/userScoreModel.js';
import { percentileRank, tierForScore, clamp01 } from '../lib/normalize.js';

export async function computeScoreForUser(db, kv, userId) {
  const f = await getUserFeatures(db, userId);
  if (!f) return null;

  const weights = await getCachedWeights(db, kv);

  // Population percentile ranks for normalization
  const [
    allInflows,
    allRegularity,
    allBalanceFloors,
    allFreqs,
    allBillRates,
    allRepayRates,
    allAges,
  ] = await Promise.all([
    getAllFeatureValues(db, 'avg_monthly_inflow'),
    getAllFeatureValues(db, 'inflow_regularity'),
    getAllFeatureValues(db, 'balance_floor_ratio'),
    getAllFeatureValues(db, 'txn_frequency_30d'),
    getAllFeatureValues(db, 'bill_payment_ontime_rate'),
    getAllFeatureValues(db, 'repayment_success_rate'),
    getAllFeatureValues(db, 'account_age_days'),
  ]);

  // KYC adds a bonus to the age/kyc composite
  const kycBonus = f.kyc_tier === 'verified' ? 0.2 : 0;
  const agePctl = percentileRank(allAges, f.account_age_days);
  const account_age_kyc_pctl = clamp01((agePctl + kycBonus) / (1 + kycBonus > 0 ? 1 + kycBonus : 1));

  const contributions = {
    repayment:         clamp01(percentileRank(allRepayRates,    f.repayment_success_rate))  * (weights.repayment         ?? 0.35),
    income_regularity: clamp01(percentileRank(allRegularity,    f.inflow_regularity))       * (weights.income_regularity ?? 0.20),
    balance_stability: clamp01(percentileRank(allBalanceFloors, f.balance_floor_ratio))     * (weights.balance_stability ?? 0.15),
    consistency:       clamp01(percentileRank(allFreqs,         f.txn_frequency_30d))       * (weights.consistency       ?? 0.10),
    account_age_kyc:   account_age_kyc_pctl                                                 * (weights.account_age_kyc  ?? 0.10),
    bill_payment:      clamp01(percentileRank(allBillRates,     f.bill_payment_ontime_rate)) * (weights.bill_payment     ?? 0.10),
  };

  const rawScore = Object.values(contributions).reduce((a, b) => a + b, 0);
  const score = Math.round(Math.min(1000, Math.max(0, rawScore * 1000)));
  const tier = tierForScore(score);

  await saveScore(db, userId, score, tier, contributions);
  await kv.put(`score:${userId}`, JSON.stringify({ score, tier, computed_at: new Date().toISOString() }));

  return { score, tier, contributions };
}

async function getCachedWeights(db, kv) {
  const cached = await kv.get('weights:current');
  if (cached) {
    try { return JSON.parse(cached); } catch { /* fall through */ }
  }
  const weights = await getScoringWeights(db);
  await kv.put('weights:current', JSON.stringify(weights), { expirationTtl: 3600 });
  return weights;
}
