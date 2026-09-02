import { errorResponse } from '../lib/errors.js';

export async function submitDispute(c) {
  try {
    const userId = c.req.param('userId');
    const body = await c.req.json();
    const { loan_id, reason, description } = body;

    if (!loan_id || !reason) {
      return c.json({ error: 'MISSING_FIELDS', message: 'loan_id and reason are required' }, 400);
    }

    const disputeId = crypto.randomUUID();
    const now = new Date().toISOString();

    await c.env.DB.prepare(
      'INSERT INTO disputes (id, user_id, loan_id, reason, description, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)'
    ).bind(disputeId, userId, loan_id, reason, description || '', 'open', now).run();

    if (reason.toLowerCase().includes('payment')) {
      await c.env.DB.prepare('UPDATE loans SET status = "in_dispute" WHERE id = ?').bind(loan_id).run();
    }

    return c.json({
      message: 'Dispute submitted. Our team will review within 2 business days.',
      dispute_id: disputeId,
      status: 'open',
    }, 201);
  } catch (err) {
    return errorResponse(c, err);
  }
}
