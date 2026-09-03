// MTN MoMo API client — Collections (v1.0 & v2.0), Disbursements, KYC, Balances, Sandbox Provisioning
// Follows strictly the Official MTN API Specs (Authorization, X-Target-Environment, UUIDs, ISO 4217 Currency)

export class MoMoApiError extends Error {
  constructor(status, errorReason) {
    const msg = typeof errorReason === 'string'
      ? errorReason
      : (errorReason.message || errorReason.error || errorReason.errorReason || `MoMo API Error (${status})`);
    super(msg);
    this.status = status;
    this.code = errorReason.code || errorReason.statusCode || 'UNKNOWN';
    this.name = 'MoMoApiError';
    this.details = errorReason;
  }
}

/**
 * Format phone number to MTN South Africa / International MSISDN standard without '+'
 */
export function formatMsisdn(phone) {
  if (!phone) return '27788033288';
  let cleaned = String(phone).replace(/\D/g, '');
  if (cleaned.startsWith('0')) {
    cleaned = '27' + cleaned.substring(1);
  } else if (!cleaned.startsWith('27') && cleaned.length === 9) {
    cleaned = '27' + cleaned;
  }
  return cleaned;
}

/**
 * Generate a standard UUID v4 for X-Reference-Id if not provided
 */
export function generateReferenceId() {
  if (typeof crypto !== 'undefined' && crypto.randomUUID) {
    return crypto.randomUUID();
  }
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (c) {
    const r = (Math.random() * 16) | 0,
      v = c === 'x' ? r : (r & 0x3) | 0x8;
    return v.toString(16);
  });
}

/**
 * Decode the MTN MoMo Mini App JWT token and extract the MSISDN.
 */
export function decodeMiniAppToken(token) {
  if (!token) return null;
  try {
    const parts = token.split('.');
    if (parts.length !== 3) return null;
    const pad = parts[1].length % 4;
    const padded = pad ? parts[1] + '='.repeat(4 - pad) : parts[1];
    const payload = JSON.parse(atob(padded.replace(/-/g, '+').replace(/_/g, '/')));
    const raw = payload.msisdn || payload.sub || payload.phone_number || payload.phoneNumber;
    return raw ? formatMsisdn(String(raw)) : null;
  } catch {
    return null;
  }
}

/**
 * Get the configured MTN MoMo Base URL
 */
export function getBaseUrl(env = {}) {
  return (env.MOMO_BASE_URL || 'https://sandbox.momodeveloper.mtn.com').replace(/\/+$/, '');
}

/**
 * Get the configured Target Environment (sandbox | mtnsouthafrica | live)
 */
export function getTargetEnvironment(env = {}) {
  return env.MOMO_ENV || 'sandbox';
}

/**
 * Handles API responses according to the MTN MoMo specification
 */
async function handleResponse(res) {
  if (res.status === 202) return true; // MoMo uses 202 Accepted for asynchronous financial transactions
  if (res.ok) {
    const text = await res.text();
    return text ? JSON.parse(text) : true;
  }

  let errorReason = {};
  try {
    errorReason = await res.json();
  } catch {
    errorReason = { message: await res.text() };
  }
  throw new MoMoApiError(res.status, errorReason);
}

/**
 * Get Subscription Key for specific product
 */
export function getSubscriptionKey(env = {}, product = 'collection') {
  if (product === 'collection') {
    return env.MOMO_COLLECTION_SUB_KEY || env.MOMO_SUBSCRIPTION_KEY || 'dbb663a2429e4d9ca84dbbcbe2bb59e6';
  }
  if (product === 'disbursement') {
    return env.MOMO_DISBURSEMENT_SUB_KEY || env.MOMO_DISBURSEMENT_KEY_SUB || '5d9c941af2ed4afd95093161e6f9da93';
  }
  if (product === 'remittance') {
    return env.MOMO_REMITTANCE_SUB_KEY || '22cac9cfc762463c8ad17823b2cf07ab';
  }
  return env.MOMO_SUBSCRIPTION_KEY || 'dbb663a2429e4d9ca84dbbcbe2bb59e6';
}

/**
 * Extract API User ID and API Key from env
 */
export function getApiCredentials(env = {}, product = 'collection') {
  let raw = '';
  if (product === 'disbursement' && env.MOMO_DISBURSEMENT_KEY) {
    raw = env.MOMO_DISBURSEMENT_KEY;
  } else if (env.MOMO_COLLECTION_KEY) {
    raw = env.MOMO_COLLECTION_KEY;
  }

  if (raw && raw.includes(':')) {
    const [apiUser, apiKey] = raw.split(':');
    return { apiUser: apiUser.trim(), apiKey: apiKey.trim() };
  }

  if (env.MOMO_API_USER && env.MOMO_API_KEY) {
    return { apiUser: env.MOMO_API_USER.trim(), apiKey: env.MOMO_API_KEY.trim() };
  }

  // Fallback defaults for sandbox testing
  return {
    apiUser: 'c6aa9738-7e6b-4de5-ad8c-947fbdee032f',
    apiKey: '07069f088b8c4e48ade327c18289609a'
  };
}

/**
 * Creates the Bearer Token for the specific MoMo product via OAuth2
 */
export async function getAccessToken(env = {}, product = 'collection') {
  const subKey = getSubscriptionKey(env, product);
  
  const cacheKey = `momo_token:${product}`;
  if (env.CONFIG_CACHE) {
    const cachedToken = await env.CONFIG_CACHE.get(cacheKey);
    if (cachedToken) return cachedToken;
  }

  const { apiUser, apiKey } = getApiCredentials(env, product);
  const authString = `${apiUser}:${apiKey}`;

  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);

  const res = await fetch(`${baseUrl}/${product}/token/`, {
    method: 'POST',
    headers: {
      'Authorization': `Basic ${btoa(authString)}`,
      'Ocp-Apim-Subscription-Key': subKey,
      'X-Target-Environment': targetEnv,
      'Content-Type': 'application/x-www-form-urlencoded',
    },
  });

  const data = await handleResponse(res);
  
  if (env.CONFIG_CACHE && data.access_token) {
    await env.CONFIG_CACHE.put(cacheKey, data.access_token, { expirationTtl: 3500 });
  }
  
  return data.access_token;
}

/**
 * ── ACCOUNT BALANCE API ──
 * GET /{product}/v1_0/account/balance
 */
export async function getAccountBalance(env = {}, product = 'collection') {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, product);
  const token = await getAccessToken(env, product);

  const res = await fetch(`${baseUrl}/${product}/v1_0/account/balance`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── GET ACCOUNT BALANCE IN SPECIFIC CURRENCY ──
 * GET /{product}/v1_0/account/balance/{currencyCode}
 */
export async function getAccountBalanceInSpecificCurrency(env = {}, currencyCode = 'ZAR', product = 'collection') {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, product);
  const token = await getAccessToken(env, product);

  const res = await fetch(`${baseUrl}/${product}/v1_0/account/balance/${currencyCode}`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── COLLECTION API v1.0 (REQUEST TO PAY) ──
 * POST /collection/v1_0/requesttopay
 */
export async function requestToPay(env = {}, momoUserId, amount, referenceId = generateReferenceId(), message = 'MoMo Payment') {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');
  const formattedPhone = formatMsisdn(momoUserId);

  const res = await fetch(`${baseUrl}/collection/v1_0/requesttopay`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      amount: String(amount),
      currency: env.MOMO_CURRENCY || 'ZAR',
      externalId: referenceId.substring(0, 8),
      payer: { partyIdType: 'MSISDN', partyId: formattedPhone },
      payerMessage: message,
      payeeNote: message,
    }),
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── CHECK COLLECTION STATUS v1.0 ──
 * GET /collection/v1_0/requesttopay/{referenceId}
 */
export async function checkRequestToPayStatus(env = {}, referenceId) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v1_0/requesttopay/${referenceId}`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── COLLECTION API v2.0 (CREATE PAYMENTS) ──
 * POST /collection/v2_0/payment
 * Makes it possible to perform payments via partner gateway (bills, airtime, products)
 */
export async function createPaymentsV2(env = {}, {
  amount,
  currency,
  customerReference,
  serviceProviderUserName = 'MOCREDIT',
  externalTransactionId,
  couponId,
  productId,
  productOfferingId,
  receiverMessage = 'MoMo Payment v2.0',
  senderNote = 'MoMo Payment v2.0',
  maxNumberOfRetries = 3,
  includeSenderCharges = false,
  referenceId = generateReferenceId(),
  callbackUrl
}) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');
  const formattedCustomer = customerReference ? formatMsisdn(customerReference) : undefined;
  const payCurrency = currency || env.MOMO_CURRENCY || 'ZAR';

  const headers = {
    'Authorization': `Bearer ${token}`,
    'X-Reference-Id': referenceId,
    'X-Target-Environment': targetEnv,
    'Ocp-Apim-Subscription-Key': subKey,
    'Content-Type': 'application/json',
  };

  if (callbackUrl) {
    headers['X-Callback-Url'] = callbackUrl;
  }

  const payload = {
    externalTransactionId: externalTransactionId || referenceId.substring(0, 12),
    money: {
      amount: String(amount),
      currency: payCurrency,
    },
    customerReference: formattedCustomer,
    serviceProviderUserName,
    receiverMessage,
    senderNote,
    maxNumberOfRetries,
    includeSenderCharges,
  };

  if (couponId) payload.couponId = couponId;
  if (productId) payload.productId = productId;
  if (productOfferingId) payload.productOfferingId = productOfferingId;

  const res = await fetch(`${baseUrl}/collection/v2_0/payment`, {
    method: 'POST',
    headers,
    body: JSON.stringify(payload),
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING', externalTransactionId: payload.externalTransactionId };
}

/**
 * ── CHECK COLLECTION STATUS v2.0 (GET PAYMENT STATUS) ──
 * GET /collection/v2_0/payment/{referenceId}
 */
export async function getPaymentV2Status(env = {}, referenceId) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v2_0/payment/${referenceId}`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── DISBURSEMENT API (TRANSFER / LOAN DISBURSEMENT) ──
 * POST /disbursement/v1_0/transfer
 */
export async function disburseLoan(env = {}, momoUserId, amount, referenceId = generateReferenceId(), note = 'MoMo Loan Disbursement') {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'disbursement');
  const token = await getAccessToken(env, 'disbursement');
  const formattedPhone = formatMsisdn(momoUserId);

  const res = await fetch(`${baseUrl}/disbursement/v1_0/transfer`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      amount: String(amount),
      currency: env.MOMO_CURRENCY || 'ZAR',
      externalId: referenceId.substring(0, 8),
      payee: { partyIdType: 'MSISDN', partyId: formattedPhone },
      payerMessage: note,
      payeeNote: note,
    }),
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── CHECK DISBURSEMENT STATUS ──
 * GET /disbursement/v1_0/transfer/{referenceId}
 */
export async function checkTransferStatus(env = {}, referenceId) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'disbursement');
  const token = await getAccessToken(env, 'disbursement');

  const res = await fetch(`${baseUrl}/disbursement/v1_0/transfer/${referenceId}`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── ACCOUNT HOLDER API (Verify if user exists and is active) ──
 * GET /disbursement/v1_0/accountholder/msisdn/{phone}/active
 */
export async function checkAccountHolderActive(env = {}, phone, product = 'collection') {
  try {
    const baseUrl = getBaseUrl(env);
    const targetEnv = getTargetEnvironment(env);
    const subKey = getSubscriptionKey(env, product);
    const token = await getAccessToken(env, product);
    const formattedPhone = formatMsisdn(phone);

    const res = await fetch(`${baseUrl}/${product}/v1_0/accountholder/msisdn/${formattedPhone}/active`, {
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${token}`,
        'X-Target-Environment': targetEnv,
        'Ocp-Apim-Subscription-Key': subKey,
      },
    });

    if (res.ok) {
      const data = await res.json();
      return data.result === true;
    }
    return false;
  } catch (err) {
    console.error('[checkAccountHolderActive] MoMo API Error:', err.message);
    return false;
  }
}

/**
 * ── BASIC USER INFO (KYC name confirmation) ──
 * GET /collection/v1_0/accountholder/MSISDN/{phone}/basicuserinfo
 */
export async function getBasicUserInfo(env = {}, phone) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');
  const formattedPhone = formatMsisdn(phone);

  const res = await fetch(`${baseUrl}/collection/v1_0/accountholder/MSISDN/${formattedPhone}/basicuserinfo`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── SANDBOX PROVISIONING: CREATE API USER ──
 * POST /v1_0/apiuser
 */
export async function createSandboxApiUser(env = {}, apiUserUuid = generateReferenceId(), providerCallbackHost = 'webhook.site') {
  const baseUrl = getBaseUrl(env);
  const subKey = getSubscriptionKey(env, 'collection');

  const res = await fetch(`${baseUrl}/v1_0/apiuser`, {
    method: 'POST',
    headers: {
      'X-Reference-Id': apiUserUuid,
      'Ocp-Apim-Subscription-Key': subKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      providerCallbackHost,
    }),
  });

  if (res.status === 201 || res.status === 200 || res.status === 202) {
    return { apiUser: apiUserUuid, created: true };
  }

  return await handleResponse(res);
}

/**
 * ── SANDBOX PROVISIONING: GET API USER DETAILS ──
 * GET /v1_0/apiuser/{apiUserUuid}
 */
export async function getSandboxApiUserDetails(env = {}, apiUserUuid) {
  const baseUrl = getBaseUrl(env);
  const subKey = getSubscriptionKey(env, 'collection');

  const res = await fetch(`${baseUrl}/v1_0/apiuser/${apiUserUuid}`, {
    method: 'GET',
    headers: {
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── SANDBOX PROVISIONING: CREATE API KEY ──
 * POST /v1_0/apiuser/{apiUserUuid}/apikey
 */
export async function createSandboxApiKey(env = {}, apiUserUuid) {
  const baseUrl = getBaseUrl(env);
  const subKey = getSubscriptionKey(env, 'collection');

  const res = await fetch(`${baseUrl}/v1_0/apiuser/${apiUserUuid}/apikey`, {
    method: 'POST',
    headers: {
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  const data = await handleResponse(res);
  return data.apiKey;
}

/**
 * ── 1. BC-AUTHORIZE (OpenID Connect CIBA Backchannel Authorize) ──
 * POST /collection/v1_0/bc-authorize
 */
export async function bcAuthorize(env = {}, { msisdn, scope = 'profile', callbackUrl }) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');
  const formattedPhone = formatMsisdn(msisdn);

  const bodyParams = new URLSearchParams();
  bodyParams.append('login_hint', `ID:${formattedPhone}/MSISDN`);
  bodyParams.append('scope', scope);
  bodyParams.append('access_type', 'offline');

  const headers = {
    'Authorization': `Bearer ${token}`,
    'X-Target-Environment': targetEnv,
    'Ocp-Apim-Subscription-Key': subKey,
    'Content-Type': 'application/x-www-form-urlencoded',
  };
  if (callbackUrl) headers['X-Callback-Url'] = callbackUrl;

  const res = await fetch(`${baseUrl}/collection/v1_0/bc-authorize`, {
    method: 'POST',
    headers,
    body: bodyParams.toString(),
  });

  return await handleResponse(res);
}

/**
 * ── 2. CREATE INVOICE ──
 * POST /collection/v1_0/invoice
 */
export async function createInvoice(env = {}, {
  referenceId = generateReferenceId(),
  amount,
  currency,
  recipientPhone,
  intendedPayerPhone,
  description = 'MoMo Invoice',
  validityDuration = 86400
}) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const payload = {
    externalId: referenceId.substring(0, 8),
    amount: String(amount),
    currency: currency || env.MOMO_CURRENCY || 'ZAR',
    validityDuration,
    intendedPayer: {
      partyIdType: 'MSISDN',
      partyId: formatMsisdn(intendedPayerPhone || recipientPhone)
    },
    payee: {
      partyIdType: 'MSISDN',
      partyId: formatMsisdn(recipientPhone)
    },
    description
  };

  const res = await fetch(`${baseUrl}/collection/v1_0/invoice`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload)
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── 3. GET INVOICE STATUS ──
 * GET /collection/v1_0/invoice/{referenceId}
 */
export async function getInvoiceStatus(env = {}, referenceId) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v1_0/invoice/${referenceId}`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── 4. CANCEL INVOICE ──
 * DELETE /collection/v1_0/invoice/{referenceId}
 */
export async function cancelInvoice(env = {}, referenceId) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v1_0/invoice/${referenceId}`, {
    method: 'DELETE',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── 5. PRE-APPROVAL (RECURRING PAYMENTS / MANDATE) ──
 * POST /collection/v1_0/preapproval
 */
export async function preApproval(env = {}, {
  referenceId = generateReferenceId(),
  payerPhone,
  payerCurrency = 'ZAR',
  payerMessage = 'MoMo Pre-Approval Mandate',
  validityTime = 86400 * 30
}) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const payload = {
    payer: {
      partyIdType: 'MSISDN',
      partyId: formatMsisdn(payerPhone)
    },
    payerCurrency: payerCurrency || env.MOMO_CURRENCY || 'ZAR',
    payerMessage,
    validityTime
  };

  const res = await fetch(`${baseUrl}/collection/v1_0/preapproval`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload)
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── 6. GET PRE-APPROVAL STATUS ──
 * GET /collection/v1_0/preapproval/{referenceId}
 */
export async function getPreApprovalStatus(env = {}, referenceId) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v1_0/preapproval/${referenceId}`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── 7. GET APPROVED PRE-APPROVALS ──
 * GET /collection/v1_0/preapproval
 */
export async function getApprovedPreApprovals(env = {}) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v1_0/preapproval`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── 8. CANCEL PRE-APPROVAL ──
 * PUT /collection/v1_0/preapproval/{referenceId}
 */
export async function cancelPreApproval(env = {}, referenceId) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v1_0/preapproval/${referenceId}`, {
    method: 'PUT',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── 9. GET USER INFO WITH CONSENT ──
 * GET /collection/v1_0/accountholder/MSISDN/{phone}/userinfo
 */
export async function getUserInfoWithConsent(env = {}, phone) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');
  const formattedPhone = formatMsisdn(phone);

  const res = await fetch(`${baseUrl}/collection/v1_0/accountholder/MSISDN/${formattedPhone}/userinfo`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * ── 10. REQUEST TO PAY DELIVERY NOTIFICATION ──
 * POST /collection/v1_0/requesttopay/{referenceId}/deliverynotification
 */
export async function requestToPayDeliveryNotification(env = {}, referenceId, notificationMessage = 'Payment Processed Successfully') {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'collection');
  const token = await getAccessToken(env, 'collection');

  const res = await fetch(`${baseUrl}/collection/v1_0/requesttopay/${referenceId}/deliverynotification`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
      'Content-Type': 'application/json',
      'notificationMessage': notificationMessage
    },
    body: JSON.stringify({
      notificationMessage
    })
  });

  return await handleResponse(res);
}

/**
 * ── 11. REQUEST TO WITHDRAW (V1) ──
 * POST /disbursement/v1_0/deposit
 */
export async function requestToWithdrawV1(env = {}, {
  referenceId = generateReferenceId(),
  phone,
  amount,
  currency,
  payerMessage = 'MoMo Withdrawal',
  payeeNote = 'MoMo Withdrawal'
}) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'disbursement');
  const token = await getAccessToken(env, 'disbursement');
  const formattedPhone = formatMsisdn(phone);

  const payload = {
    amount: String(amount),
    currency: currency || env.MOMO_CURRENCY || 'ZAR',
    externalId: referenceId.substring(0, 8),
    payee: {
      partyIdType: 'MSISDN',
      partyId: formattedPhone
    },
    payerMessage,
    payeeNote
  };

  const res = await fetch(`${baseUrl}/disbursement/v1_0/deposit`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload)
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── 12. REQUEST TO WITHDRAW (V2) ──
 * POST /disbursement/v2_0/deposit
 */
export async function requestToWithdrawV2(env = {}, {
  referenceId = generateReferenceId(),
  phone,
  amount,
  currency,
  payerMessage = 'MoMo Withdrawal v2.0'
}) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'disbursement');
  const token = await getAccessToken(env, 'disbursement');
  const formattedPhone = formatMsisdn(phone);

  const payload = {
    externalTransactionId: referenceId.substring(0, 12),
    money: {
      amount: String(amount),
      currency: currency || env.MOMO_CURRENCY || 'ZAR'
    },
    customerReference: formattedPhone,
    serviceProviderUserName: 'MOCREDIT',
    receiverMessage: payerMessage,
    senderNote: payerMessage
  };

  const res = await fetch(`${baseUrl}/disbursement/v2_0/deposit`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Reference-Id': referenceId,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload)
  });

  await handleResponse(res);
  return { referenceId, status: 'PENDING' };
}

/**
 * ── 13. REQUEST TO WITHDRAW TRANSACTION STATUS ──
 * GET /disbursement/v1_0/deposit/{referenceId}
 */
export async function requestToWithdrawTransactionStatus(env = {}, referenceId) {
  const baseUrl = getBaseUrl(env);
  const targetEnv = getTargetEnvironment(env);
  const subKey = getSubscriptionKey(env, 'disbursement');
  const token = await getAccessToken(env, 'disbursement');

  const res = await fetch(`${baseUrl}/disbursement/v1_0/deposit/${referenceId}`, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'X-Target-Environment': targetEnv,
      'Ocp-Apim-Subscription-Key': subKey,
    },
  });

  return await handleResponse(res);
}

/**
 * Aliases for catalog conformance:
 */
export const validateAccountHolderStatus = checkAccountHolderActive;
export const getPaymentStatus = getPaymentV2Status;
export const requesttoPay = requestToPay;
export const requesttoPayTransactionStatus = checkRequestToPayStatus;
export const createAccessToken = getAccessToken;

