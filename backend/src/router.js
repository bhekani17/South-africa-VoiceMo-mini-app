import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { swaggerUI } from '@hono/swagger-ui';
import { openapiDocument } from './docs/openapi.js';

// Controllers
import { momoSSOLogin, syncMomoHistory, getUserSummary, deleteUser } from './controllers/userController.js';
import { claimDailyLogin, completeQuiz } from './controllers/gamificationController.js';
import { getAiCoachFeedback, chatAiCoach } from './controllers/aiCoachController.js';
import { getScore } from './controllers/scoreController.js';
// import { triggerScoreDecay } from './controllers/systemJobsController.js';
import { submitDispute } from './controllers/supportController.js';
import { triggerReminderPush } from './controllers/notificationController.js';
import { sendMoneyTransfer, requestPayment, getTransferStatus, createPaymentV2Controller, getPaymentV2Controller } from './controllers/transferController.js';
import { partnerGetScore, bnplRiskCheck, underwritingReport, getPartnerUsage } from './controllers/partnerController.js';

import { verifySessionToken, getBearerToken } from './lib/auth.js';

const router = new Hono();

router.use('*', cors({
  origin: (origin) => origin || '*',
  allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],
  credentials: true,
}));

router.options('*', (c) => c.text('', 204));

async function requireSession(c, next) {
  const token = getBearerToken(c.req.raw);
  const secret = c.env.JWT_SECRET || 'voicemo-dev-secret-change-in-prod';
  const payload = await verifySessionToken(token, secret);
  if (!payload) return c.json({ error: 'UNAUTHORIZED', message: 'Valid session token required' }, 401);
  c.set('sessionUser', payload);
  return next();
}

router.use('/v1/users/*', requireSession);

// ── Health ──────────────────────────────────────────────
router.get('/', c => c.json({ service: 'MoMo Credit Builder & Marketplace API', version: '2.0.0', status: 'ok' }));
router.get('/health', c => c.json({ status: 'ok', timestamp: new Date().toISOString() }));

// ── MoMo Transfers & Payments ───────────────────────────
router.post('/v1/momo/transfer', sendMoneyTransfer);
router.post('/v1/momo/requesttopay', requestPayment);
router.get('/v1/momo/transfers/:referenceId', getTransferStatus);
router.post('/v1/momo/v2/payment', createPaymentV2Controller);
router.get('/v1/momo/v2/payment/:referenceId', getPaymentV2Controller);

// ── API Documentation (Swagger) ───────────────────────
router.get('/docs', swaggerUI({ url: '/openapi.json' }));
router.get('/openapi.json', c => c.json(openapiDocument));

// ── 1. Mini-App Single Sign-On (SSO) & Data Sync ────────
router.post('/v1/auth/momo-sso',               momoSSOLogin);
router.post('/v1/users/:userId/sync-history',  syncMomoHistory);
router.get('/v1/users/:userId/summary',        getUserSummary);
router.delete('/v1/users/:userId/account',     deleteUser);

// ── 2. Credit Builder Engine (Missions, Score, AI) ────────
router.get('/v1/users/:userId/score',                    getScore);
router.get('/v1/users/:userId/ai-coach',                  getAiCoachFeedback);
router.post('/v1/users/:userId/ai-coach/chat',            chatAiCoach);
router.post('/v1/users/:userId/gamification/login',      claimDailyLogin);
router.post('/v1/users/:userId/gamification/quiz',       completeQuiz);

// ── 3. Partner Marketplace & B2B API (External Lenders) ────────
// Note: These routes would typically be authenticated via x-api-key inside the controller
router.get('/v1/partner/users/:userId/score',   partnerGetScore);
router.post('/v1/partner/bnpl/risk-check',      bnplRiskCheck);
router.post('/v1/partner/underwriting/report',  underwritingReport);
router.get('/v1/partner/usage',                 getPartnerUsage);

// ── 4. Background System Triggers (Crons) ───────────────
// router.post('/v1/system/jobs/score-decay',      triggerScoreDecay);

// ── 5. Push Notifications & Support ───────────────────────────────
router.post('/v1/notifications/trigger-reminder', triggerReminderPush);
router.post('/v1/support/disputes/:userId', submitDispute);

export default router;
