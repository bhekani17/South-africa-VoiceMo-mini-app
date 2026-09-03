import { getUserById } from '../models/userModel.js';
import { getUserFeatures } from '../models/userFeatureModel.js';
import { getLatestScore } from '../models/userScoreModel.js';
import { getUserLoans } from '../models/loanModel.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';
import { GoogleGenAI } from '@google/genai';

export async function getAiCoachFeedback(c) {
  try {
    const userId = c.req.param('userId');
    const userQuery = c.req.query('q') || null;

    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    const [features, scoreRecord, loans] = await Promise.all([
      getUserFeatures(c.env.DB, userId),
      getLatestScore(c.env.DB, userId),
      getUserLoans(c.env.DB, userId),
    ]);

    const activeLoan = loans.find(l => ['disbursed', 'repaying', 'overdue'].includes(l.status));
    const score = scoreRecord?.score ?? 0;
    const tier = scoreRecord?.tier ?? 'bronze';

    const financialContext = [
      `KYC tier: ${user.kyc_tier}`,
      `Credit score: ${score}/1000 (${tier} tier)`,
      `Avg monthly inflow: R${features?.avg_monthly_inflow?.toFixed(2) ?? '0.00'}`,
      `Repayment rate: ${((features?.repayment_success_rate ?? 1) * 100).toFixed(0)}%`,
      `Bill payment rate: ${((features?.bill_payment_ontime_rate ?? 0.5) * 100).toFixed(0)}%`,
      `Account age: ${features?.account_age_days ?? 0} days`,
      activeLoan
        ? `Active loan: R${activeLoan.principal} (outstanding R${activeLoan.outstanding_balance ?? activeLoan.total_due}, status: ${activeLoan.status})`
        : 'No active loans',
    ].join('. ');

    const question = userQuery
      || `Give me 3 personalised tips to raise my MoMo Credit Score from ${score} to the next tier.`;

    if (!c.env.GEMINI_API_KEY) {
      return c.json({
        user_id: userId,
        score,
        tier,
        advice: buildFallbackAdvice(score, tier, question),
        credit_impact_tag: 'Credit Insight',
        source: 'local',
      });
    }

    const ai = new GoogleGenAI({ apiKey: c.env.GEMINI_API_KEY });

    const systemPrompt = `You are MoMo AI Financial Advisor — a personalized credit coach for South African MoMo mobile money users.
You help users improve their MoMo Credit Score (0–1000), understand their tier (Tier 1: START, Tier 2: GROW, Tier 3: THRIVE, Tier 4: PRIME), and make smart financial decisions.
South African context: Spaza shops, stokvels, Eskom prepaid electricity, MoMo Move transit, airtime/data advances, RSA Retail Savings Bonds, Satrix Top 40 ETF.

User profile: ${financialContext}

Give specific, actionable advice in 2–3 short paragraphs. Be encouraging and practical. Do not use generic advice.
Return JSON: { "advice": "string", "credit_impact_tag": "string (e.g. 'Score Booster', 'Debt Alert', 'Savings Tip')", "level_up_tips": ["Tip 1", "Tip 2", "Tip 3"] }`;

    let aiFeedback;
    try {
      const response = await ai.models.generateContent({
        model: 'gemini-2.0-flash',
        contents: `${systemPrompt}\n\nUser question: ${question}`,
        config: { responseMimeType: 'application/json' },
      });
      aiFeedback = JSON.parse(response.text);
    } catch (geminiErr) {
      console.error('[aiCoach] Gemini error:', geminiErr.message);
      aiFeedback = {
        advice: buildFallbackAdvice(score, tier, question),
        credit_impact_tag: 'Credit Insight',
        level_up_tips: [],
      };
    }

    return c.json({
      user_id: userId,
      score,
      tier,
      advice: aiFeedback.advice,
      credit_impact_tag: aiFeedback.credit_impact_tag,
      level_up_tips: aiFeedback.level_up_tips || [],
      source: 'gemini',
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

function buildFallbackAdvice(score, tier, query) {
  const q = (query || '').toLowerCase();
  if (q.includes('spaza') || q.includes('kasi') || q.includes('informal')) {
    return `Your Spaza and informal merchant payments are a unique MoMo Credit advantage. Traditional banks ignore informal economy transactions — MoMo Credit rewards consistent payments at local businesses with up to +15 stability score points per month. Keep shopping local and paying via MoMo.`;
  }
  if (q.includes('invest') || q.includes('bond') || q.includes('stokvel')) {
    return `Top South African investments to start today: RSA Retail Savings Bonds at 9.75% p.a. are Treasury-guaranteed (minimum R500). The Satrix Top 40 ETF gives JSE equity exposure from R100. Each also boosts your Credit Stability factor immediately.`;
  }
  const normTier = (tier || 'start').toLowerCase();
  const nextTarget = (normTier === 'start' || normTier === 'bronze') ? 400 : (normTier === 'grow' || normTier === 'silver') ? 600 : (normTier === 'thrive' || normTier === 'gold') ? 800 : 1000;
  const pointsNeeded = Math.max(0, nextTarget - score);
  return `Your ${normTier.toUpperCase()} score of ${score}/1000 is your financial identity on MoMo. Top actions: complete KYC verification (+20 pts instantly), maintain daily wallet activity, pay bills via MoMo, and repay active loans on time (+35 pts each). You need ${pointsNeeded} more points to reach the next tier.`;
}

export async function chatAiCoach(c) {
  try {
    const userId = c.req.param('userId');
    const body = await c.req.json();
    const userQuery = body.message || '';
    const history = body.history || [];

    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    const [features, scoreRecord, loans] = await Promise.all([
      getUserFeatures(c.env.DB, userId),
      getLatestScore(c.env.DB, userId),
      getUserLoans(c.env.DB, userId),
    ]);

    const activeLoan = loans.find(l => ['disbursed', 'repaying', 'overdue'].includes(l.status));
    const score = scoreRecord?.score ?? 0;
    const tier = scoreRecord?.tier ?? 'bronze';

    const financialContext = [
      `KYC tier: ${user.kyc_tier}`,
      `Credit score: ${score}/1000 (${tier} tier)`,
      `Avg monthly inflow: R${features?.avg_monthly_inflow?.toFixed(2) ?? '0.00'}`,
      `Repayment rate: ${((features?.repayment_success_rate ?? 1) * 100).toFixed(0)}%`,
      `Bill payment rate: ${((features?.bill_payment_ontime_rate ?? 0.5) * 100).toFixed(0)}%`,
      `Account age: ${features?.account_age_days ?? 0} days`,
      activeLoan
        ? `Active loan: R${activeLoan.principal} (outstanding R${activeLoan.outstanding_balance ?? activeLoan.total_due}, status: ${activeLoan.status})`
        : 'No active loans',
    ].join('. ');

    if (!c.env.GEMINI_API_KEY) {
      return c.json({
        user_id: userId,
        score,
        tier,
        advice: buildFallbackAdvice(score, tier, userQuery),
        credit_impact_tag: 'Credit Insight',
        source: 'local',
      });
    }

    const ai = new GoogleGenAI({ apiKey: c.env.GEMINI_API_KEY });

    const systemPrompt = `You are MoMo AI Financial Advisor — a personalized credit coach for South African MoMo mobile money users.
You help users improve their MoMo Credit Score (0–1000), understand their tier (Tier 1: START, Tier 2: GROW, Tier 3: THRIVE, Tier 4: PRIME), and make smart financial decisions.
South African context: Spaza shops, stokvels, Eskom prepaid electricity, MoMo Move transit, airtime/data advances, RSA Retail Savings Bonds, Satrix Top 40 ETF.

User profile: ${financialContext}

Give specific, actionable advice in 1-3 short paragraphs. Be encouraging and practical. Do not use generic advice.
Return JSON: { "advice": "string", "credit_impact_tag": "string (or null)", "level_up_tips": ["Tip 1", "Tip 2"] }`;

    let aiFeedback;
    try {
      const contents = history.map(h => ({
        role: h.role,
        parts: [{ text: h.text }]
      }));
      contents.push({ role: 'user', parts: [{ text: userQuery }] });

      const response = await ai.models.generateContent({
        model: 'gemini-2.0-flash',
        contents: contents,
        config: { 
          systemInstruction: systemPrompt,
          responseMimeType: 'application/json' 
        },
      });
      aiFeedback = JSON.parse(response.text);
    } catch (geminiErr) {
      console.error('[aiCoach chat] Gemini error:', geminiErr.message);
      aiFeedback = {
        advice: buildFallbackAdvice(score, tier, userQuery),
        credit_impact_tag: 'Credit Insight',
        level_up_tips: [],
      };
    }

    return c.json({
      user_id: userId,
      score,
      tier,
      advice: aiFeedback.advice,
      credit_impact_tag: aiFeedback.credit_impact_tag,
      level_up_tips: aiFeedback.level_up_tips || [],
      source: 'gemini',
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}
