// ── Session JWT (Cloudflare Workers Web Crypto, no external deps) ──────────

function b64uEncode(str) {
  return btoa(str).replace(/\+/g, '-').replace(/\//g, '_').replace(/=/g, '');
}

function b64uDecode(str) {
  const pad = str.length % 4;
  return atob((pad ? str + '='.repeat(4 - pad) : str).replace(/-/g, '+').replace(/_/g, '/'));
}

async function hmacKey(secret, usage) {
  return crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    [usage]
  );
}

/**
 * Sign a session JWT with HMAC-SHA256.
 * payload should include { sub, phone, iat, exp }.
 */
export async function signSessionToken(payload, secret) {
  const header = b64uEncode(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const body = b64uEncode(JSON.stringify(payload));
  const signing = `${header}.${body}`;
  const key = await hmacKey(secret, 'sign');
  const sig = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(signing));
  const signature = b64uEncode(String.fromCharCode(...new Uint8Array(sig)));
  return `${signing}.${signature}`;
}

/**
 * Verify a session JWT. Returns the decoded payload or null if invalid/expired.
 */
export async function verifySessionToken(token, secret) {
  if (!token) return null;
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const [header, body, signature] = parts;
  try {
    const key = await hmacKey(secret, 'verify');
    const sigBytes = Uint8Array.from(atob(signature.replace(/-/g, '+').replace(/_/g, '/')), ch => ch.charCodeAt(0));
    const valid = await crypto.subtle.verify('HMAC', key, sigBytes, new TextEncoder().encode(`${header}.${body}`));
    if (!valid) return null;
    const payload = JSON.parse(b64uDecode(body));
    if (payload.exp && Math.floor(Date.now() / 1000) > payload.exp) return null;
    return payload;
  } catch {
    return null;
  }
}

// ── Webhook / API-key utilities ──────────────────────────────────────────────

export async function verifyWebhookSignature(request, secret) {
  const signature =
    request.headers.get('x-callback-signature') ||
    request.headers.get('x-mtn-signature');
  if (!signature) return false;

  const body = await request.clone().text();
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign']
  );
  const mac = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(body));
  const expected = Array.from(new Uint8Array(mac))
    .map(b => b.toString(16).padStart(2, '0'))
    .join('');

  return signature === expected || signature === `sha256=${expected}`;
}

export async function hashApiKey(key) {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(key));
  return Array.from(new Uint8Array(buf))
    .map(b => b.toString(16).padStart(2, '0'))
    .join('');
}

export async function verifyPartnerApiKey(db, apiKey) {
  const hash = await hashApiKey(apiKey);
  return db
    .prepare('SELECT * FROM partners WHERE api_key_hash = ? AND active = 1')
    .bind(hash)
    .first();
}

export function verifyAdminToken(request, secret) {
  const token =
    request.headers.get('x-admin-token') ||
    (request.headers.get('authorization') || '').replace('Bearer ', '');
  return token === secret;
}

export function getBearerToken(request) {
  const auth = request.headers.get('authorization') || '';
  return auth.startsWith('Bearer ') ? auth.slice(7) : null;
}
