import { describe, it, expect } from 'vitest';
import app from '../src/index.js';

describe('MoMo Credit - Mini-App Flow Acceptance Tests', () => {
  const env = {
    MOMO_BASE_URL: 'https://proxy.momoapi.mtn.com',
    MOMO_ENV: 'mtnsouthafrica',
    MOMO_CURRENCY: 'ZAR',
    MOMO_SUBSCRIPTION_KEY: 'dbb663a2429e4d9ca84dbbcbe2bb59e6',
    MOMO_COLLECTION_KEY: 'c6aa9738-7e6b-4de5-ad8c-947fbdee032f:07069f088b8c4e48ade327c18289609a',
    DEMO_MODE: 'true',
    DB: {
      prepare: () => ({
        bind: () => ({
          first: async () => ({ id: 'usr_demo', phone_number: '27788033288', full_name: 'MoMo Demo User' }),
          run: async () => ({ success: true }),
          all: async () => ({ results: [] })
        })
      })
    }
  };

  it('1. Should hit health endpoint', async () => {
    const res = await app.fetch(new Request('http://localhost/health'), env);
    expect(res.status).toBe(200);
    const body = await res.json();
    expect(body.status).toBe('ok');
  });

  it('2. Should reject SSO without authorization token', async () => {
    const res = await app.fetch(new Request('http://localhost/v1/auth/momo-sso', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({})
    }), env);
    
    expect(res.status).toBe(400);
  });

  it('3. Should handle MoMo Money Transfer endpoint', async () => {
    const res = await app.fetch(new Request('http://localhost/v1/momo/transfer', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        recipient_phone: '27788033288',
        recipient_name: 'Test Beneficiary',
        amount: 25.0,
        note: 'Acceptance Test Transfer'
      })
    }), env);

    expect(res.status).toBe(200);
    const body = await res.json();
    expect(body.success).toBe(true);
    expect(body.amount).toBe(25.0);
    expect(body.currency).toBe('ZAR');
    expect(body.reference_id).toBeDefined();
  });

  it('4. Should handle MoMo Request to Pay endpoint', async () => {
    const res = await app.fetch(new Request('http://localhost/v1/momo/requesttopay', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        payer_phone: '27788033288',
        amount: 50.0,
        message: 'Acceptance Test Repayment'
      })
    }), env);

    expect(res.status).toBe(200);
    const body = await res.json();
    expect(body.success).toBe(true);
    expect(body.amount).toBe(50.0);
    expect(body.currency).toBe('ZAR');
    expect(body.reference_id).toBeDefined();
  });
});

