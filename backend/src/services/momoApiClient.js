// MTN MoMo API client — Collections, Disbursements, Remittance
// Follows strictly the Official MTN API Specs (Authorization, X-Target-Environment, etc)

class MoMoApiError extends Error {
  constructor(status, errorReason) {
    super(errorReason.message || 'MoMo API Error');
    this.status = status;
    this.code = errorReason.code || 'UNKNOWN';
    this.name = 'MoMoApiError';
  }
}

/**
 * Handles API responses according to the MTN MoMo specification
 */
async function handleResponse(res) {
  if (res.status === 202) return true; // MoMo uses 202 Accepted for async financial transactions
  if (res.ok) return await res.json(); // For GET requests like balance

  // MTN MoMo uses ErrorReason object { code, message } for 400, 409, 500
  let errorReason = {};
  try {
    errorReason = await res.json();
  } catch (e) {
    errorReason = { message: await res.text() };
  }
  throw new MoMoApiError(res.status, errorReason);
}

/**
 * Creates the Bearer Token for the specific MoMo product
 */
export async function getAccessToken(env, product = 'collection') {
  // Use mock if no keys are provided
  if (!env.MOMO_SUBSCRIPTION_KEY) return 'mock-token';

  const key = product === 'collection' ? env.MOMO_COLLECTION_KEY : 
              product === 'disbursement' ? env.MOMO_DISBURSEMENT_KEY : 
              env.MOMO_REMITTANCE_KEY; // remittance

  const baseUrl = env.MOMO_BASE_URL || 'https://sandbox.momodeveloper.mtn.com';

  const res = await fetch(`${baseUrl}/${product}/token/`, {
    method: 'POST',
    headers: {
      'Authorization': `Basic ${btoa(key)}`,
      'Ocp-Apim-Subscription-Key': env.MOMO_SUBSCRIPTION_KEY,
    },
  });

  const data = await handleResponse(res);
  return data.access_token;
}

/**
 * ── ACCOUNT BALANCE API (COLLECTION / DISBURSEMENT / REMITTANCE) ──
 * GET /collection/v1_0/account/balance
 */
export async function getAccountBalance(env, product = 'collection') {
  if (!env?.MOMO_SUBSCRIPTION_KEY) {
    return { availableBalance: "100000.00", currency: "EUR" }; // Mock
  }

  const baseUrl = env.MOMO_BASE_URL || 'https://sandbox.momodeveloper.mtn.com';
  const token = await getAccessToken(env, product);

  const res = await fetch(`${baseUrl}/${product}/v1_0/account/balance`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': env.MOMO_ENV || 'sandbox',
      'Ocp-Apim-Subscription-Key': env.MOMO_SUBSCRIPTION_KEY,
    },
  });

  return await handleResponse(res);
}

/**
 * ── COLLECTION API (REQUEST TO PAY) ──
 * POST /collection/v1_0/requesttopay
 */
export async function requestToPay(env, momoUserId, amount, referenceId) {
  if (!env?.MOMO_SUBSCRIPTION_KEY) return { referenceId, status: 'SUCCESSFUL' };

  const baseUrl = env.MOMO_BASE_URL || 'https://sandbox.momodeveloper.mtn.com';
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v1_0/requesttopay`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': env.MOMO_ENV || 'sandbox',
      'Ocp-Apim-Subscription-Key': env.MOMO_SUBSCRIPTION_KEY,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      amount: String(amount),
      currency: env.MOMO_CURRENCY || 'EUR',
      externalId: referenceId,
      payer: { partyIdType: 'MSISDN', partyId: momoUserId },
      payerMessage: 'MoMo Credit Repayment',
      payeeNote: `Repayment for ${referenceId}`,
    }),
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── DISBURSEMENT API (TRANSFER TO USER) ──
 * POST /disbursement/v1_0/transfer
 */
export async function disburseLoan(env, momoUserId, amount, referenceId) {
  if (!env?.MOMO_SUBSCRIPTION_KEY) return { referenceId, status: 'SUCCESSFUL' };

  const baseUrl = env.MOMO_BASE_URL || 'https://sandbox.momodeveloper.mtn.com';
  const token = await getAccessToken(env, 'disbursement');

  const res = await fetch(`${baseUrl}/disbursement/v1_0/transfer`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': env.MOMO_ENV || 'sandbox',
      'Ocp-Apim-Subscription-Key': env.MOMO_SUBSCRIPTION_KEY,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      amount: String(amount),
      currency: env.MOMO_CURRENCY || 'EUR',
      externalId: referenceId,
      payee: { partyIdType: 'MSISDN', partyId: momoUserId },
      payerMessage: 'MoMo Credit Loan',
      payeeNote: `Loan disbursement ${referenceId}`,
    }),
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── REMITTANCE API (TRANSFER ACROSS BORDERS/SYSTEMS) ──
 * POST /remittance/v1_0/transfer
 */
export async function sendRemittance(env, momoUserId, amount, referenceId) {
  if (!env?.MOMO_SUBSCRIPTION_KEY) return { referenceId, status: 'SUCCESSFUL' };

  const baseUrl = env.MOMO_BASE_URL || 'https://sandbox.momodeveloper.mtn.com';
  const token = await getAccessToken(env, 'remittance');

  const res = await fetch(`${baseUrl}/remittance/v1_0/transfer`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': env.MOMO_ENV || 'sandbox',
      'Ocp-Apim-Subscription-Key': env.MOMO_SUBSCRIPTION_KEY,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      amount: String(amount),
      currency: env.MOMO_CURRENCY || 'EUR',
      externalId: referenceId,
      payee: { partyIdType: 'MSISDN', partyId: momoUserId },
      payerMessage: 'MoMo Credit Remittance',
      payeeNote: `Remittance ${referenceId}`,
    }),
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── ACCOUNT HOLDER API (Verify if user exists and is active) ──
 * GET /collection/v1_0/accountholder/{partyIdType}/{partyId}/active
 */
export async function checkAccountHolderActive(env, phone, product = 'collection') {
  if (!env?.MOMO_SUBSCRIPTION_KEY) return true; // Mock as true for local dev without keys

  const baseUrl = env.MOMO_BASE_URL || 'https://sandbox.momodeveloper.mtn.com';
  const token = await getAccessToken(env, product);

  try {
    const res = await fetch(`${baseUrl}/${product}/v1_0/accountholder/MSISDN/${phone}/active`, {
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${token}`,
        'X-Target-Environment': env.MOMO_ENV || 'sandbox',
        'Ocp-Apim-Subscription-Key': env.MOMO_SUBSCRIPTION_KEY,
      },
    });

    if (res.ok) {
      const data = await res.json();
      return data.result === true;
    }
    return false;
  } catch (e) {
    console.error("Failed to check account holder status", e);
    return false;
  }
}
