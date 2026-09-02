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
