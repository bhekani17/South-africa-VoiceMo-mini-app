import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { swaggerUI } from '@hono/swagger-ui';
import { openapiDocument } from './docs/openapi.js';

// Controllers
import { handleCollectionWebhook, handleDisbursementWebhook } from './controllers/webhookController.js';
import { momoSSOLogin, syncMomoHistory, getUserSummary, deleteUser } from './controllers/userController.js';
import { claimDailyLogin, completeQuiz } from './controllers/gamificationController.js';
import { getAiCoachFeedback } from './controllers/aiCoachController.js';
import { getScore, getLoanEligibilityPreview } from './controllers/scoreController.js';
import { applyForLoan, getLoanDetail, listUserLoans, repayLoan, rolloverLoan, checkLoanPaymentStatus, getMomoWalletBalance } from './controllers/loanController.js';
import { triggerPenaltyJob, triggerScoreDecay, triggerAutoCollect, triggerHardshipCheck } from './controllers/systemJobsController.js';
import { getLoanStatementHTML } from './controllers/documentController.js';
import { submitDispute } from './controllers/supportController.js';
import { triggerReminderPush } from './controllers/notificationController.js';

import { sendMoneyTransfer, requestPayment, getTransferStatus, createPaymentV2Controller, getPaymentV2Controller } from './controllers/transferController.js';
import { verifySessionToken, getBearerToken } from './lib/auth.js';

const router = new Hono();

router.use('*', cors({
  origin: (origin) => origin || '*',
  allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],
  credentials: true,
}));

router.options('*', (c) => c.text('', 204));

// Protect all /v1/users/* and /v1/loans/* routes with a valid session token.
// Registered after CORS so preflight OPTIONS requests are never blocked.
// The SSO, webhook, health, docs, and system-job routes are intentionally excluded.
async function requireSession(c, next) {
  const token = getBearerToken(c.req.raw);
  const secret = c.env.JWT_SECRET || 'voicemo-dev-secret-change-in-prod';
  const payload = await verifySessionToken(token, secret);
  if (!payload) return c.json({ error: 'UNAUTHORIZED', message: 'Valid session token required' }, 401);
  c.set('sessionUser', payload);
  return next();
}

router.use('/v1/users/*', requireSession);
router.use('/v1/loans/*', requireSession);

// ── Health ──────────────────────────────────────────────
router.get('/', c => c.json({ service: 'MoMo Credit Mini-App API', version: '2.0.0', status: 'ok' }));
router.get('/health', c => c.json({ status: 'ok', timestamp: new Date().toISOString() }));
router.get('/v1/momo/balance', getMomoWalletBalance);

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
// Auth is entirely delegated to MoMo — the mini app SDK provides the token.
router.post('/v1/auth/momo-sso',               momoSSOLogin);
router.post('/v1/users/:userId/sync-history',  syncMomoHistory);
router.get('/v1/users/:userId/summary',        getUserSummary);
router.delete('/v1/users/:userId/account', deleteUser);

// ── 2. The Core Lending & Scoring Engine ────────────────
router.get('/v1/users/:userId/score',                    getScore);
router.get('/v1/users/:userId/ai-coach',                  getAiCoachFeedback);
router.post('/v1/users/:userId/gamification/login', claimDailyLogin);
router.post('/v1/users/:userId/gamification/quiz', completeQuiz);
router.get('/v1/users/:userId/loan-eligibility-preview', getLoanEligibilityPreview);

router.post('/v1/loans/apply',                 applyForLoan);
router.get('/v1/loans/:loanId',                getLoanDetail);
router.get('/v1/loans/:loanId/statement', getLoanStatementHTML);
router.get('/v1/loans/status/:referenceId',   checkLoanPaymentStatus);
router.get('/v1/users/:userId/loans',          listUserLoans);
router.post('/v1/loans/:loanId/repay',         repayLoan);

// ── 3. Advanced Loan Management ─────────────────────────
router.post('/v1/loans/:loanId/rollover',      rolloverLoan);

// ── 4. Background System Triggers (Crons) ───────────────
router.post('/v1/system/jobs/assess-penalties', triggerPenaltyJob);
router.post('/v1/system/jobs/hardship-check',    triggerHardshipCheck);
router.post('/v1/system/jobs/score-decay',      triggerScoreDecay);
router.post('/v1/system/jobs/auto-collect',     triggerAutoCollect);

// ── 5. Push Notifications ───────────────────────────────
router.post('/v1/notifications/trigger-reminder', triggerReminderPush);
router.post('/v1/support/disputes/:userId', submitDispute);

// ── Webhooks (MTN MoMo callbacks) ────────────────────────
router.post('/v1/webhooks/momo/collection',   handleCollectionWebhook);
router.post('/v1/webhooks/momo/disbursement', handleDisbursementWebhook);

export default router;
