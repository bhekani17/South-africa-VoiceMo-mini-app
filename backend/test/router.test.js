import { describe, it, expect } from 'vitest';
import app from '../src/index.js';
import {
  formatMsisdn,
  generateReferenceId,
  decodeMiniAppToken,
} from '../src/services/momoApiClient.js';
import { tierForScore, clamp01 } from '../src/lib/normalize.js';
import { signSessionToken, verifySessionToken } from '../src/lib/auth.js';

describe('MoMo Credit Mini-App Router & Core Endpoints', () => {
  it('GET / should return 200 and version', async () => {
    const res = await app.fetch(new Request('http://localhost/'));
    expect(res.status).toBe(200);
    const body = await res.json();
    expect(body.service).toContain('MoMo Credit');
    expect(body.status).toBe('ok');
  });

  it('GET /health should return 200 and timestamp', async () => {
    const res = await app.fetch(new Request('http://localhost/health'));
    expect(res.status).toBe(200);
    const body = await res.json();
    expect(body.status).toBe('ok');
    expect(body.timestamp).toBeDefined();
  });

  it('POST /v1/auth/momo-sso should return 400 without token', async () => {
    const req = new Request('http://localhost/v1/auth/momo-sso', {
      method: 'POST',
      body: JSON.stringify({}),
      headers: { 'Content-Type': 'application/json' }
    });
    
    const env = { DB: {} };
    const res = await app.fetch(req, env);
    expect(res.status).toBe(400);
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

describe('MoMo API Client Utilities & Normalization', () => {
  it('formatMsisdn should format South African numbers correctly', () => {
    expect(formatMsisdn('0831234567')).toBe('27831234567');
    expect(formatMsisdn('+27831234567')).toBe('27831234567');
    expect(formatMsisdn('27831234567')).toBe('27831234567');
    expect(formatMsisdn('831234567')).toBe('27831234567');
  });

  it('generateReferenceId should generate valid UUID v4', () => {
    const uuid = generateReferenceId();
    expect(uuid).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i);
  });

  it('decodeMiniAppToken should decode base64 JWT payload', () => {
    const header = btoa(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
    const payload = btoa(JSON.stringify({ msisdn: '0831234567' }));
    const fakeJwt = `${header}.${payload}.fakesignature`;
    
    const msisdn = decodeMiniAppToken(fakeJwt);
    expect(msisdn).toBe('27831234567');
  });

  it('tierForScore and clamp01 should categorize credit scores accurately', () => {
    expect(tierForScore(850)).toBe('prime');
    expect(tierForScore(720)).toBe('thrive');
    expect(tierForScore(580)).toBe('grow');
    expect(tierForScore(250)).toBe('start');

    expect(clamp01(-0.5)).toBe(0);
    expect(clamp01(1.5)).toBe(1);
    expect(clamp01(0.75)).toBe(0.75);
  });

  it('signSessionToken and verifySessionToken should sign and verify JWT correctly', async () => {
    const secret = 'super-secret-key-1234567890';
    const payload = { sub: 'usr_test_1', phone: '27830001111' };
    const token = await signSessionToken(payload, secret);
    expect(typeof token).toBe('string');

    const decoded = await verifySessionToken(token, secret);
    expect(decoded.sub).toBe('usr_test_1');
    expect(decoded.phone).toBe('27830001111');
  });
});
