import { disburseLoan, requestToPay, checkTransferStatus, checkRequestToPayStatus, formatMsisdn, generateReferenceId } from '../services/momoApiClient.js';
import { errorResponse } from '../lib/errors.js';

/**
 * ── SEND / TRANSFER MONEY TO A RECIPIENT ──
 * Calls MTN MoMo Disbursement Transfer API: POST /disbursement/v1_0/transfer
 */
export async function sendMoneyTransfer(c) {
  try {
    const body = await c.req.json();
    const { user_id, recipient_phone, recipient_name, amount, note } = body;

    if (!recipient_phone || !amount) {
      return c.json({ error: 'MISSING_FIELDS', message: 'recipient_phone and amount are required' }, 400);
    }

    const transferAmount = parseFloat(amount);
    if (isNaN(transferAmount) || transferAmount <= 0) {
      return c.json({ error: 'INVALID_AMOUNT', message: 'Transfer amount must be greater than 0' }, 400);
    }

    const referenceId = generateReferenceId();
    const formattedPhone = formatMsisdn(recipient_phone);
    const transferNote = note || `Transfer to ${recipient_name || formattedPhone}`;

    // Call live MTN MoMo Disbursement API
    const momoResult = await disburseLoan(c.env, formattedPhone, transferAmount, referenceId, transferNote);

    // If user_id is provided, deduct from local ledger & record transaction
    if (user_id && c.env.DB) {
      try {
        await c.env.DB.prepare('UPDATE users SET wallet_balance = MAX(0, wallet_balance - ?) WHERE id = ?')
          .bind(transferAmount, user_id)
          .run();

        await c.env.DB.prepare(
          'INSERT INTO transaction_events (id, user_id, event_type, amount, channel, counterparty, status) VALUES (?, ?, ?, ?, ?, ?, ?)'
        )
          .bind(
            `tx_send_${Date.now()}`,
            user_id,
            'TRANSFER_OUT',
            transferAmount,
            'MOMO_API',
            formattedPhone,
            'PENDING'
          )
          .run();
      } catch (dbErr) {
        console.warn('[transferController] DB record skipped:', dbErr.message);
      }
    }

    return c.json({
      success: true,
      message: `R ${transferAmount.toFixed(2)} transfer initiated to ${recipient_name || formattedPhone} via MTN MoMo API.`,
      reference_id: referenceId,
      recipient_phone: formattedPhone,
      amount: transferAmount,
      currency: c.env.MOMO_CURRENCY || 'ZAR',
      status: momoResult.status || 'PENDING'
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}

/**
 * ── REQUEST MONEY / PAYMENT FROM SOMEONE ──
 * Calls MTN MoMo Collection RequestToPay API: POST /collection/v1_0/requesttopay
 */
export async function requestPayment(c) {
  try {
    const body = await c.req.json();
    const { payer_phone, amount, message } = body;

    if (!payer_phone || !amount) {
      return c.json({ error: 'MISSING_FIELDS', message: 'payer_phone and amount are required' }, 400);
    }

    const reqAmount = parseFloat(amount);
    const referenceId = generateReferenceId();
    const formattedPhone = formatMsisdn(payer_phone);
    const payMessage = message || 'MoMo Money Request';

    // Call live MTN MoMo Collection API
    const momoResult = await requestToPay(c.env, formattedPhone, reqAmount, referenceId, payMessage);

    return c.json({
      success: true,
      message: `Request to pay of R ${reqAmount.toFixed(2)} sent to ${formattedPhone}. A PIN prompt has been sent to their phone.`,
      reference_id: referenceId,
      payer_phone: formattedPhone,
      amount: reqAmount,
      currency: c.env.MOMO_CURRENCY || 'ZAR',
      status: momoResult.status || 'PENDING'
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}

/**
 * ── CHECK TRANSFER STATUS ──
 * GET /v1/momo/transfers/:referenceId
 */
export async function getTransferStatus(c) {
  try {
    const referenceId = c.req.param('referenceId');
    const result = await checkTransferStatus(c.env, referenceId);
    return c.json({ reference_id: referenceId, result });
  } catch (err) {
    return errorResponse(c, err);
  }
}
