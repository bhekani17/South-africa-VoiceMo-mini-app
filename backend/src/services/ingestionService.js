import { ulid } from '../lib/normalize.js';

export function normalizeCollectionPayload(raw) {
  return {
    id: ulid(),
    user_id:
      raw.payer?.partyId ||
      raw.externalId ||
      raw.payerMessage?.split(':')[1]?.trim() ||
      'unknown',
    type: 'collection',
    amount: parseFloat(raw.amount) || 0,
    currency: raw.currency || 'ZAR',
    counterparty_id: raw.payer?.partyId || null,
    status: raw.status || 'SUCCESSFUL',
    reference_id:
      raw.financialTransactionId || raw.referenceId || raw.externalId || ulid(),
    raw_payload: JSON.stringify(raw),
    created_at: new Date().toISOString(),
  };
}

export function normalizeDisbursementPayload(raw) {
  return {
    id: ulid(),
    user_id: raw.payee?.partyId || raw.externalId || 'unknown',
    type: 'disbursement',
    amount: parseFloat(raw.amount) || 0,
    currency: raw.currency || 'ZAR',
    counterparty_id: raw.payee?.partyId || null,
    status: raw.status || 'SUCCESSFUL',
    reference_id:
      raw.financialTransactionId || raw.referenceId || raw.externalId || ulid(),
    raw_payload: JSON.stringify(raw),
    created_at: new Date().toISOString(),
  };
}

export function normalizeRemittancePayload(raw) {
  return {
    id: ulid(),
    user_id: raw.payee?.partyId || raw.externalId || 'unknown',
    type: 'remittance',
    amount: parseFloat(raw.amount) || 0,
    currency: raw.currency || 'ZAR',
    counterparty_id: raw.payer?.partyId || null,
    status: raw.status || 'SUCCESSFUL',
    reference_id:
      raw.financialTransactionId || raw.referenceId || raw.externalId || ulid(),
    raw_payload: JSON.stringify(raw),
    created_at: new Date().toISOString(),
  };
}
