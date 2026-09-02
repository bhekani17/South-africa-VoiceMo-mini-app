import { verifyAdminToken } from '../lib/auth.js';
import {
  getAllScoringConfig,
  updateScoringConfig,
  getTierLimits,
  updateTierLimit,
} from '../models/scoringConfigModel.js';
import { runNightlyFeatureJob } from '../jobs/nightlyFeatureJob.js';
import { runWeeklyScoringJob } from '../jobs/weeklyScoringJob.js';
import { errorResponse, UnauthorizedError } from '../lib/errors.js';

const VALID_CATEGORIES = [
  'repayment', 'income_regularity', 'balance_stability',
  'consistency', 'account_age_kyc', 'bill_payment',
];

function requireAdmin(c) {
  const ok = verifyAdminToken(c.req.raw, c.env.ADMIN_TOKEN || 'dev-admin-token');
  if (!ok) throw new UnauthorizedError('Admin token required (x-admin-token or Authorization: Bearer)');
}

export async function getScoringConfig(c) {
  try {
    requireAdmin(c);
    const config = await getAllScoringConfig(c.env.DB);
    return c.json({ config });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function updateScoringConfigHandler(c) {
  try {
    requireAdmin(c);
    const updates = await c.req.json();

    for (const [category, weight] of Object.entries(updates)) {
      if (!VALID_CATEGORIES.includes(category)) {
        return c.json({ error: 'INVALID_CATEGORY', message: `Unknown category: ${category}. Valid: ${VALID_CATEGORIES.join(', ')}` }, 400);
      }
      if (typeof weight !== 'number' || weight < 0 || weight > 1) {
        return c.json({ error: 'INVALID_WEIGHT', message: `Weight for '${category}' must be a number between 0 and 1` }, 400);
      }
    }

    for (const [category, weight] of Object.entries(updates)) {
      await updateScoringConfig(c.env.DB, category, weight);
    }

    // Invalidate the hot weight cache so next score run picks up new weights
    await c.env.CONFIG_CACHE.delete('weights:current');

    return c.json({
      updated: true,
      categories_updated: Object.keys(updates),
      message: 'Config updated. CONFIG_CACHE invalidated — next scoring run will use new weights.',
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getTierLimitsHandler(c) {
  try {
    requireAdmin(c);
    const limits = await getTierLimits(c.env.DB);
    return c.json({ limits });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function updateTierLimitsHandler(c) {
  try {
    requireAdmin(c);
    const body = await c.req.json();
    const { tier, ...updates } = body;

    if (!tier) {
      return c.json({ error: 'MISSING_TIER', message: 'tier field is required' }, 400);
    }
    if (!['bronze', 'silver', 'gold', 'platinum'].includes(tier)) {
      return c.json({ error: 'INVALID_TIER', message: 'tier must be bronze, silver, gold, or platinum' }, 400);
    }

    await updateTierLimit(c.env.DB, tier, updates);
    return c.json({ updated: true, tier });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function triggerFeatureEngine(c) {
  try {
    requireAdmin(c);
    const result = await runNightlyFeatureJob(c.env);
    return c.json({ job: 'nightlyFeatureJob', ...result });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function triggerScoringEngine(c) {
  try {
    requireAdmin(c);
    const result = await runWeeklyScoringJob(c.env);
    return c.json({ job: 'weeklyScoringJob', ...result });
  } catch (err) {
    return errorResponse(c, err);
  }
}
