import { describe, it, expect } from 'vitest';
import app from '../src/index.js';

describe('MoMo Credit Mini-App API', () => {
  it('GET / should return 200 and version', async () => {
    const res = await app.fetch(new Request('http://localhost/'));
    expect(res.status).toBe(200);
    const body = await res.json();
    expect(body.service).toBe('MoMo Credit Builder & Marketplace API');
  });

  it('POST /v1/auth/momo-sso should return 400 without token', async () => {
    const req = new Request('http://localhost/v1/auth/momo-sso', {
      method: 'POST',
      body: JSON.stringify({}),
      headers: { 'Content-Type': 'application/json' }
    });
    
    // We pass empty object for env since D1 is mocked or handled via test bindings usually
    // But since it might crash without env.DB, we mock it
    const env = { DB: {} };
    const res = await app.fetch(req, env);
    expect(res.status).toBe(400);
  });
  
  it('GET /health should return 200', async () => {
    const res = await app.fetch(new Request('http://localhost/health'));
    expect(res.status).toBe(200);
    const body = await res.json();
    expect(body.status).toBe('ok');
  });

  it('OPTIONS /v1/auth/momo-sso should return 204 for CORS preflight', async () => {
    const req = new Request('http://localhost/v1/auth/momo-sso', {
      method: 'OPTIONS',
      headers: {
        'Origin': 'https://momo-credit-app.pages.dev',
        'Access-Control-Request-Method': 'POST',
        'Access-Control-Request-Headers': 'Content-Type'
      }
    });
    
    const env = { DB: {} };
    const res = await app.fetch(req, env);
    expect(res.status).toBe(204);
    const allowOrigin = res.headers.get('Access-Control-Allow-Origin');
    expect(allowOrigin === '*' || allowOrigin === 'https://momo-credit-app.pages.dev').toBe(true);
  });
});
