import { verifyPartnerApiKey } from '../lib/auth.js';
import { getLatestScore } from '../models/userScoreModel.js';
import { getUserFeatures } from '../models/userFeatureModel.js';
import {
  partnerScoreResponse,
  bnplRiskResponse,
  underwritingReportResponse,
} from '../views/partnerScoreView.js';
import { errorResponse, UnauthorizedError } from '../lib/errors.js';
import { ulid } from '../lib/normalize.js';

async function authenticatePartner(c) {
  const apiKey =
    c.req.header('x-api-key') ||
    (c.req.header('authorization') || '').replace('Bearer ', '');
  if (!apiKey) throw new UnauthorizedError('Partner API key required (x-api-key header)');

  const partner = await verifyPartnerApiKey(c.env.DB, apiKey);
  if (!partner) throw new UnauthorizedError('Invalid or inactive API key');
  return partner;
}

async function logUsage(db, partnerId, endpoint, userId) {
  try {
    await db
      .prepare(
        `INSERT INTO partner_api_usage (id, partner_id, endpoint, user_id, called_at)
         VALUES (?, ?, ?, ?, datetime('now'))`
      )
      .bind(ulid(), partnerId, endpoint, userId || null)
      .run();
  } catch {
    // Usage logging is non-critical
  }
}

export async function partnerGetScore(c) {
  try {
    const partner = await authenticatePartner(c);
    const userId = c.req.param('userId');
    await logUsage(c.env.DB, partner.id, '/v1/partner/users/:userId/score', userId);
    const scoreRecord = await getLatestScore(c.env.DB, userId);
    return c.json(partnerScoreResponse(userId, scoreRecord));
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function bnplRiskCheck(c) {
  try {
    const partner = await authenticatePartner(c);
    const body = await c.req.json();
    const { user_id, amount } = body;

    if (!user_id || !amount) {
      return c.json({ error: 'MISSING_FIELDS', message: 'user_id and amount are required' }, 400);
    }

    await logUsage(c.env.DB, partner.id, '/v1/partner/bnpl/risk-check', user_id);
    const scoreRecord = await getLatestScore(c.env.DB, user_id);
    return c.json(bnplRiskResponse(user_id, scoreRecord, parseFloat(amount)));
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function underwritingReport(c) {
  try {
    const partner = await authenticatePartner(c);
    const body = await c.req.json();
    const { user_id } = body;

    if (!user_id) {
      return c.json({ error: 'MISSING_FIELDS', message: 'user_id is required' }, 400);
    }

    await logUsage(c.env.DB, partner.id, '/v1/partner/underwriting/report', user_id);

    const [scoreRecord, features] = await Promise.all([
      getLatestScore(c.env.DB, user_id),
      getUserFeatures(c.env.DB, user_id),
    ]);

    return c.json(underwritingReportResponse(user_id, scoreRecord, features));
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function getPartnerUsage(c) {
  try {
    const partner = await authenticatePartner(c);

    const [byEndpoint, total] = await Promise.all([
      c.env.DB.prepare(
        'SELECT endpoint, COUNT(*) as calls FROM partner_api_usage WHERE partner_id = ? GROUP BY endpoint ORDER BY calls DESC'
      )
        .bind(partner.id)
        .all()
        .then(r => r.results || []),
      c.env.DB.prepare(
        'SELECT COUNT(*) as total FROM partner_api_usage WHERE partner_id = ?'
      )
        .bind(partner.id)
        .first(),
    ]);

    return c.json({
      partner_id: partner.id,
      partner_name: partner.name,
      partner_type: partner.type,
      billing_plan: partner.billing_plan,
      usage_by_endpoint: byEndpoint,
      total_calls: total?.total || 0,
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}
