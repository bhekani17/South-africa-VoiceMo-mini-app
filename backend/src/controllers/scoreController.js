import { getLatestScore, fetchScoreHistory } from '../models/userScoreModel.js';
import { getUserFeatures } from '../models/userFeatureModel.js';
import { scoreResponse, scoreTipsResponse } from '../views/scoreView.js';
import { checkEligibilityPreview } from '../services/decisionEngine.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';

export async function getScore(c) {
  try {
    const userId = c.req.param('userId');

    // KV cache first — sub-millisecond on cache hit
    const cached = await c.env.SCORE_CACHE.get(`score:${userId}`);
    if (cached) {
      const parsed = JSON.parse(cached);
      return c.json({ ...parsed, source: 'cache' });
    }

    // D1 fallback
    const record = await getLatestScore(c.env.DB, userId);
    if (!record) {
      return c.json({ score: null, tier: null, message: 'Score not yet computed. Check back after the next scoring cycle.' }, 200);
    }

    const breakdown =
      typeof record.breakdown === 'string' ? JSON.parse(record.breakdown) : record.breakdown;

    return c.json(scoreResponse(record.score, record.tier, breakdown, record.computed_at));
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getScoreBreakdown(c) {
  try {
    const userId = c.req.param('userId');
    const record = await getLatestScore(c.env.DB, userId);
    if (!record) throw new NotFoundError('Score');

    const breakdown =
      typeof record.breakdown === 'string' ? JSON.parse(record.breakdown) : record.breakdown;

    return c.json({
      user_id: userId,
      score: record.score,
      tier: record.tier,
      breakdown,
      computed_at: record.computed_at,
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getScoreTips(c) {
  try {
    const userId = c.req.param('userId');
    const [features, record] = await Promise.all([
      getUserFeatures(c.env.DB, userId),
      getLatestScore(c.env.DB, userId),
    ]);
    return c.json(scoreTipsResponse(features, record?.score ?? null));
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getScoreHistoryHandler(c) {
  try {
    const userId = c.req.param('userId');
    const limit = Math.min(parseInt(c.req.query('limit') || '12', 10), 52);
    const history = await fetchScoreHistory(c.env.DB, userId, limit);
    return c.json({ user_id: userId, history });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getLoanEligibilityPreview(c) {
  try {
    const userId = c.req.param('userId');
    const preview = await checkEligibilityPreview(c.env.DB, userId);
    return c.json(preview);
  } catch (err) {
    return errorResponse(c, err);
  }
}
