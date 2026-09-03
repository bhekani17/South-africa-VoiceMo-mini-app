import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { swaggerUI } from '@hono/swagger-ui';
import { openapiDocument } from './docs/openapi.js';

// Controllers
import { momoSSOLogin, syncMomoHistory, getUserSummary, deleteUser } from './controllers/userController.js';
import { claimDailyLogin, completeQuiz } from './controllers/gamificationController.js';
import { getAiCoachFeedback, chatAiCoach } from './controllers/aiCoachController.js';
import { getScore, getScoreBreakdown, getScoreTips, getScoreHistoryHandler } from './controllers/scoreController.js';
import { applyLoanController, getUserLoansController, repayLoanController, rolloverLoanController, getLoanStatementController, getLoanEligibilityController } from './controllers/loanController.js';
import { submitDispute } from './controllers/supportController.js';
import { triggerReminderPush } from './controllers/notificationController.js';
import { sendMoneyTransfer, requestPayment, getTransferStatus, createPaymentV2Controller, getPaymentV2Controller } from './controllers/transferController.js';
import { partnerGetScore, bnplRiskCheck, underwritingReport, getPartnerUsage } from './controllers/partnerController.js';
import { handleMomoWebhook } from './controllers/webhookController.js';
import { getScoringConfig, updateScoringConfigHandler, getTierLimitsHandler, updateTierLimitsHandler, triggerFeatureEngine, triggerScoringEngine } from './controllers/adminController.js';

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
router.get('/v1/users/:userId/score/breakdown',          getScoreBreakdown);
router.get('/v1/users/:userId/score/history',            getScoreHistoryHandler);
router.get('/v1/users/:userId/score/tips',               getScoreTips);
router.get('/v1/users/:userId/loan-eligibility-preview', getLoanEligibilityController);
router.get('/v1/users/:userId/loans',                    getUserLoansController);
router.get('/v1/users/:userId/ai-coach',                 getAiCoachFeedback);
router.post('/v1/users/:userId/ai-coach/chat',           chatAiCoach);
router.post('/v1/users/:userId/gamification/login',      claimDailyLogin);
router.post('/v1/users/:userId/gamification/quiz',       completeQuiz);

// ── 3. Loans & Advances ────────────────────────────────────
router.post('/v1/loans/apply',                  applyLoanController);
router.post('/v1/loans/:loanId/repay',          repayLoanController);
router.post('/v1/loans/:loanId/rollover',       rolloverLoanController);
router.get('/v1/loans/:loanId/statement',       getLoanStatementController);

// ── 4. Partner Marketplace & B2B API (External Lenders) ────────
router.get('/v1/partner/users/:userId/score',   partnerGetScore);
router.post('/v1/partner/bnpl/risk-check',      bnplRiskCheck);
router.post('/v1/partner/underwriting/report',  underwritingReport);
router.get('/v1/partner/usage',                 getPartnerUsage);

// ── 5. MoMo Payment Webhooks ───────────────────────────────
router.post('/v1/webhooks/momo',                handleMomoWebhook);

// ── 6. Admin (requires x-admin-token) ───────────────────────
router.get('/v1/admin/config',                  getScoringConfig);
router.post('/v1/admin/config',                 updateScoringConfigHandler);
router.get('/v1/admin/tier-limits',             getTierLimitsHandler);
router.post('/v1/admin/tier-limits',            updateTierLimitsHandler);
router.post('/v1/admin/jobs/features',          triggerFeatureEngine);
router.post('/v1/admin/jobs/scoring',           triggerScoringEngine);

// ── 7. Push Notifications & Support ───────────────────────────────
router.post('/v1/notifications/trigger-reminder', triggerReminderPush);
router.post('/v1/support/disputes/:userId', submitDispute);

export default router;
