import { getUserByPhone, registerUser } from '../models/userModel.js';
import { requestToPay, checkRequestToPayStatus } from '../services/momoApiClient.js';
import { errorResponse } from '../lib/errors.js';
import crypto from 'crypto'; // Cloudflare workers support crypto.randomUUID

export async function requestLogin(c) {
  try {
    const body = await c.req.json();
    const { phone_number } = body;

    if (!phone_number) {
      return c.json({ error: 'MISSING_PHONE', message: 'Phone number is required' }, 400);
    }

    const referenceId = crypto.randomUUID();
    
    // We request 1 ZAR (or UGX depending on environment) from the user to verify ownership
    // In Sandbox this will immediately go to PENDING and we can mock it
    await requestToPay(c.env, phone_number, '1.00', referenceId, 'MoMo Credit Login Verification');

    return c.json({
      message: 'Payment request sent. Please check your phone to enter your MoMo PIN.',
      referenceId,
      status: 'PENDING'
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function checkLoginStatus(c) {
  try {
    const { referenceId } = c.req.param();
    const { phone_number } = c.req.query(); // Pass phone number in query so we can register if needed

    if (!referenceId || !phone_number) {
      return c.json({ error: 'MISSING_PARAMS', message: 'referenceId and phone_number are required' }, 400);
    }

    const txStatus = await checkRequestToPayStatus(c.env, referenceId);

    if (txStatus.status === 'PENDING') {
      return c.json({ status: 'PENDING', message: 'Waiting for user to enter PIN...' });
    }

    if (txStatus.status === 'FAILED' || txStatus.status === 'REJECTED') {
      return c.json({ error: 'AUTH_FAILED', message: `Verification failed: ${txStatus.reason || txStatus.status}` }, 401);
    }

    if (txStatus.status === 'SUCCESSFUL') {
      // User successfully entered their PIN on their phone! We know they own it.
      let user = await getUserByPhone(c.env.DB, phone_number);
      
      if (!user) {
        // Auto-register them
        user = await registerUser(c.env.DB, phone_number, phone_number, 'MoMo User', 'momo-verified', '0000');
      }

      return c.json({
        status: 'SUCCESSFUL',
        user,
        session_token: `session-${crypto.randomUUID()}`,
        message: 'Successfully authenticated via MoMo!'
      }, 200);
    }

    return c.json({ status: txStatus.status, message: 'Unknown status' });
  } catch (err) {
    return errorResponse(c, err);
  }
}
