import { getAllActiveUsers } from '../models/userModel.js';
import { getAllUserIds } from '../models/transactionEventModel.js';
import { computeFeaturesForUser } from '../services/featureEngine.js';

export async function runNightlyFeatureJob(env) {
  const { DB } = env;

  const [activeUserIds, txnUserIds] = await Promise.all([
    getAllActiveUsers(DB),
    getAllUserIds(DB),
  ]);

  // Union of registered users and users who have transaction events
  const allUserIds = [...new Set([...activeUserIds, ...txnUserIds])];
  console.log(`[nightlyFeatureJob] Computing features for ${allUserIds.length} users`);

  let processed = 0;
  let errors = 0;

  for (const userId of allUserIds) {
    try {
      await computeFeaturesForUser(DB, userId);
      processed++;
    } catch (err) {
      console.error(`[nightlyFeatureJob] Failed for user ${userId}:`, err.message);
      errors++;
    }
  }

  console.log(`[nightlyFeatureJob] Done — processed: ${processed}, errors: ${errors}`);
  return { processed, errors, total: allUserIds.length };
}
