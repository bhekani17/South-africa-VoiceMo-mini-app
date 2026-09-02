import { getUserById } from '../models/userModel.js';
import { countUserTransactions } from '../models/transactionEventModel.js';
import { getUserLoans } from '../models/loanModel.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';
import { GoogleGenAI } from '@google/genai';

export async function getAiCoachFeedback(c) {
  try {
    const userId = c.req.param('userId');
    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    const txnCount = await countUserTransactions(c.env.DB, userId);
    const loans = await getUserLoans(c.env.DB, userId);
    
    // Calculate balances
    const activeLoan = loans.find(l => l.status === 'active' || l.status === 'overdue');
    let financialContext = `User is on KYC tier: ${user.kyc_tier}. They have made ${txnCount} transactions. `;
    
    if (activeLoan) {
      financialContext += `They currently have an active loan of R${activeLoan.amount}. Outstanding balance is R${activeLoan.total_due}. Status is ${activeLoan.status}. `;
    } else {
      financialContext += `They currently have NO active loans. `;
    }

    // Initialize Gemini AI
    if (!c.env.GEMINI_API_KEY) {
      return c.json({
        coach_message: "Keep using the MoMo app to build your score! (Set GEMINI_API_KEY in env for AI coaching)",
        level_up_tips: ["Make a R10 deposit", "Pay your next loan on time"]
      });
    }

    const ai = new GoogleGenAI({ apiKey: c.env.GEMINI_API_KEY });
    
    const prompt = `
    You are a friendly, highly encouraging financial coach for an 18-year-old minimum wage earner in South Africa who just finished high school.
    Our app is a gamified credit builder. 
    Here is their current data: ${financialContext}
    
    Your goal is to give them personalized feedback. Speak to them like an older sibling who wants them to succeed, not a bank. Use emojis.
    Keep it very brief (under 50 words). 
    Suggest exactly what they need to do to "Level Up" their credit score (e.g., "You just need 2 more transactions this week to hit Level 2!").
    
    Return the response strictly as a JSON object with this format:
    {
      "coach_message": "The personalized encouraging message",
      "level_up_tips": ["Tip 1", "Tip 2"]
    }
    `;

    const response = await ai.models.generateContent({
      model: 'gemini-2.5-flash',
      contents: prompt,
      config: {
        responseMimeType: "application/json",
      }
    });

    const aiFeedback = JSON.parse(response.text);

    return c.json({
      user_id: userId,
      ai_coach: aiFeedback
    });

  } catch (err) {
    return errorResponse(c, err);
  }
}
