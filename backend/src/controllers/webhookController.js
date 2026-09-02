import { verifyWebhookSignature } from '../lib/auth.js';
import {
  normalizeCollectionPayload,
  normalizeDisbursementPayload,
  normalizeRemittancePayload,
} from '../services/ingestionService.js';
import { enqueueTransactionEvent } from '../queues/txnEventProducer.js';
import { errorResponse } from '../lib/errors.js';

async function processWebhook(c, normalizer) {
  const env = c.env;

  // Signature check (skipped in dev when secret not set)
  if (env.MOMO_WEBHOOK_SECRET) {
    const valid = await verifyWebhookSignature(c.req.raw, env.MOMO_WEBHOOK_SECRET);
    if (!valid) return c.json({ error: 'INVALID_SIGNATURE' }, 401);
  }

  const raw = await c.req.json();
  const refId =
    raw.financialTransactionId || raw.referenceId || raw.externalId || `unknown-${Date.now()}`;

  // Idempotency: reject duplicates (MTN retries same reference)
  const seen = await env.IDEMPOTENCY.get(`webhook:${refId}`);
  if (seen) return c.json({ status: 'duplicate', reference_id: refId }, 200);

  const event = normalizer(raw);
  await enqueueTransactionEvent(env.TXN_QUEUE, event);
  await env.IDEMPOTENCY.put(`webhook:${refId}`, '1', { expirationTtl: 172800 }); // 48h TTL

  return c.json({ status: 'accepted', reference_id: refId }, 202);
}

export async function handleCollectionWebhook(c) {
  try {
    return await processWebhook(c, normalizeCollectionPayload);
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function handleDisbursementWebhook(c) {
  try {
    return await processWebhook(c, normalizeDisbursementPayload);
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function handleRemittanceWebhook(c) {
  try {
    return await processWebhook(c, normalizeRemittancePayload);
  } catch (err) {
    return errorResponse(c, err);
  }
}
