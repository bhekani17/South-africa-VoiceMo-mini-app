import { getEventsSince, getAllEvents, getFirstEventDate } from '../models/transactionEventModel.js';
import { getLoanHistory } from '../models/loanModel.js';
import { getUserById } from '../models/userModel.js';
import { upsertUserFeatures } from '../models/userFeatureModel.js';
import { stdDev, clamp01 } from '../lib/normalize.js';

export async function computeFeaturesForUser(db, userId) {
  const [events30d, allEvents, loans, user, firstDate] = await Promise.all([
    getEventsSince(db, userId, 30),
    getAllEvents(db, userId),
    getLoanHistory(db, userId),
    getUserById(db, userId),
    getFirstEventDate(db, userId),
  ]);

  // avg_monthly_inflow: mean of successful inflow amounts in last 30d
  const inflows = events30d.filter(e => e.type === 'collection' && e.status === 'SUCCESSFUL');
  const inflowAmounts = inflows.map(e => e.amount);
  const avg_monthly_inflow =
    inflowAmounts.length > 0
      ? inflowAmounts.reduce((a, b) => a + b, 0) / inflowAmounts.length
      : 0;

  // inflow_regularity: 1 = perfectly regular, 0 = highly erratic
  const rawStd = stdDev(inflowAmounts);
  const inflow_regularity =
    avg_monthly_inflow > 0 ? clamp01(1 - rawStd / (avg_monthly_inflow + 1)) : 0;

  // balance_floor_ratio: fraction of days with at least one transaction
  const activeDays = new Set(events30d.map(e => e.created_at.slice(0, 10))).size;
  const balance_floor_ratio = clamp01(activeDays / 30);

  const txn_frequency_30d = events30d.length;

  // bill_payment_ontime_rate: from bill/airtime events across all history
  const billEvents = allEvents.filter(e => e.type === 'bill' || e.type === 'airtime');
  const onTimeBills = billEvents.filter(e => e.status === 'SUCCESSFUL').length;
  const bill_payment_ontime_rate =
    billEvents.length > 0 ? clamp01(onTimeBills / billEvents.length) : 0.5;

  // repayment_success_rate
  const settledLoans = loans.filter(l => ['completed', 'defaulted'].includes(l.status));
  const completedLoans = settledLoans.filter(l => l.status === 'completed').length;
  const repayment_success_rate =
    settledLoans.length > 0 ? clamp01(completedLoans / settledLoans.length) : 1.0;

  const account_age_days = firstDate
    ? Math.floor((Date.now() - new Date(firstDate).getTime()) / (1000 * 60 * 60 * 24))
    : 0;

  const kyc_tier = user?.kyc_tier || 'basic';

  const features = {
    avg_monthly_inflow,
    inflow_regularity,
    balance_floor_ratio,
    txn_frequency_30d,
    bill_payment_ontime_rate,
    repayment_success_rate,
    account_age_days,
    kyc_tier,
    computed_at: new Date().toISOString(),
  };

  await upsertUserFeatures(db, userId, features);
  return features;
}
