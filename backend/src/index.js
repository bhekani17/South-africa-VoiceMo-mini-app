import router from './router.js';
import { handleQueueBatch } from './queues/txnEventConsumer.js';
import { runNightlyFeatureJob } from './jobs/nightlyFeatureJob.js';
import { runWeeklyScoringJob } from './jobs/weeklyScoringJob.js';

export default {
  // HTTP requests — routed through Hono
  async fetch(request, env, ctx) {
    return router.fetch(request, env, ctx);
  },

  // Queue consumer — processes batches from the txn-events queue
  async queue(batch, env) {
    await handleQueueBatch(batch, env);
  },

  // Scheduled triggers (wrangler.toml crons):
  //   "0 2 * * *"   → nightly feature computation
  //   "0 3 * * 1"   → weekly scoring (Monday 03:00 UTC)
  async scheduled(event, env, ctx) {
    const hour = new Date(event.scheduledTime).getUTCHours();
    const day = new Date(event.scheduledTime).getUTCDay(); // 0=Sun, 1=Mon

    if (hour === 2) {
      ctx.waitUntil(runNightlyFeatureJob(env));
    } else if (hour === 3 && day === 1) {
      ctx.waitUntil(runWeeklyScoringJob(env));
    }
  },
};
