import { describe, it, expect } from 'vitest';
import { evaluateLoanApplication, checkEligibilityPreview } from '../src/services/decisionEngine.js';

describe('Decision & Underwriting Engine Tests', () => {
  const mockDb = {
    prepare: (query) => ({
      bind: (...args) => ({
        first: async () => {
          if (query.includes('users WHERE id')) {
            return { id: 'usr_1', kyc_tier: 'verified', momo_user_id: '27788033288' };
          }
          if (query.includes('scores')) {
            return { score: 750, tier: 'thrive' };
          }
          if (query.includes('tier_limits')) {
            return { max_amount: 5000, interest_rate: 0.05, instant_approval: 1 };
          }
          if (query.includes('transaction_events')) {
            return { cnt: 25, first: '2025-01-01T00:00:00Z' };
          }

          if (query.includes('loans WHERE user_id')) {
            return null; // no default
          }
          return null;
        },
        run: async () => ({ success: true }),
        all: async () => ({ results: [] })
      })
    })
  };

  const mockEnv = {
    DEMO_MODE: 'true',
    MOMO_CURRENCY: 'ZAR'
  };

  it('checkEligibilityPreview should verify all 4 hard gates pass for verified user', async () => {
    const preview = await checkEligibilityPreview(mockDb, 'usr_1');
    expect(preview.user_id).toBe('usr_1');
    expect(preview.gates.kyc_verified).toBe(true);
    expect(preview.gates.sufficient_history).toBe(true);
    expect(preview.all_gates_pass).toBe(true);
  });

  it('evaluateLoanApplication should approve loan within tier limit', async () => {
    const result = await evaluateLoanApplication(mockDb, mockEnv, 'usr_1', 500, {
      productType: 'emergency_advance'
    });

    expect(result.approved).toBe(true);
    expect(result.tier).toBe('thrive');
    expect(result.loan.principal).toBe(500);
  });
});


