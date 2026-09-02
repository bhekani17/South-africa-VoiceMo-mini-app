import { getUsersWithFeatures } from '../models/userFeatureModel.js';
import { computeScoreForUser } from '../services/scoringEngine.js';

export async function runWeeklyScoringJob(env) {
  const { DB, SCORE_CACHE } = env;

  const userIds = await getUsersWithFeatures(DB);
  console.log(`[weeklyScoringJob] Scoring ${userIds.length} users`);

  let processed = 0;
  let errors = 0;

  for (const userId of userIds) {
    try {
      await computeScoreForUser(DB, SCORE_CACHE, userId);
      processed++;
    } catch (err) {
      console.error(`[weeklyScoringJob] Failed for user ${userId}:`, err.message);
      errors++;
    }
  }

  console.log(`[weeklyScoringJob] Done — processed: ${processed}, errors: ${errors}`);
  return { processed, errors, total: userIds.length };
}
