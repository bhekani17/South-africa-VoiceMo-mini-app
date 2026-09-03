import { disburseLoan, requestToPay, checkTransferStatus, checkRequestToPayStatus, createPaymentsV2, getPaymentV2Status, formatMsisdn, generateReferenceId } from '../services/momoApiClient.js';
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

    // Call live MTN MoMo Disbursement API (with demo mode simulation fallback)
    let momoResult = { status: 'PENDING' };
    try {
      momoResult = await disburseLoan(c.env, formattedPhone, transferAmount, referenceId, transferNote);
    } catch (momoErr) {
      if (c.env.DEMO_MODE === 'true' || c.env.DEMO_MODE === true) {
        console.warn('[sendMoneyTransfer] Live MoMo Transfer failed, simulating success in Demo Mode:', momoErr.message);
        momoResult = { referenceId, status: 'SUCCESSFUL' };
      } else {
        throw momoErr;
      }
    }

    // If user_id is provided, deduct from local ledger & record transaction
    if (user_id && c.env.DB) {
      try {
        await c.env.DB.prepare('UPDATE users SET wallet_balance = MAX(0, wallet_balance - ?) WHERE id = ?')
          .bind(transferAmount, user_id)
          .run();

        await c.env.DB.prepare(
          'INSERT OR IGNORE INTO transaction_events (id, user_id, type, amount, currency, counterparty_id, status, reference_id, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, datetime(\'now\'))'
        )
          .bind(
            `tx_send_${Date.now()}`,
            user_id,
            'disbursement',
            transferAmount,
            c.env.MOMO_CURRENCY || 'ZAR',
            formattedPhone,
            'COMPLETED',
            referenceId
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

    // Call live MTN MoMo Collection API (with demo mode simulation fallback)
    let momoResult = { status: 'PENDING' };
    try {
      momoResult = await requestToPay(c.env, formattedPhone, reqAmount, referenceId, payMessage);
    } catch (momoErr) {
      if (c.env.DEMO_MODE === 'true' || c.env.DEMO_MODE === true) {
        console.warn('[requestPayment] Live MoMo RequestToPay failed, simulating in Demo Mode:', momoErr.message);
        momoResult = { referenceId, status: 'PENDING' };
      } else {
        throw momoErr;
      }
    }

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

/**
 * ── CREATE PAYMENT v2.0 (Collection v2_0/payment) ──
 * POST /v1/momo/v2/payment
 */
export async function createPaymentV2Controller(c) {
  try {
    const body = await c.req.json();
    const {
      amount,
      currency,
      customer_reference,
      service_provider_user_name,
      external_transaction_id,
      coupon_id,
      product_id,
      product_offering_id,
      receiver_message,
      sender_note,
      max_retries,
      include_sender_charges
    } = body;

    if (!amount || !customer_reference) {
      return c.json({ error: 'MISSING_FIELDS', message: 'customer_reference and amount are required' }, 400);
    }

    const payAmount = parseFloat(amount);
    if (isNaN(payAmount) || payAmount <= 0) {
      return c.json({ error: 'INVALID_AMOUNT', message: 'Amount must be greater than 0' }, 400);
    }

    const referenceId = generateReferenceId();

    const momoResult = await createPaymentsV2(c.env, {
      amount: payAmount,
      currency,
      customerReference: customer_reference,
      serviceProviderUserName: service_provider_user_name || 'MOCREDIT',
      externalTransactionId: external_transaction_id,
      couponId: coupon_id,
      productId: product_id,
      productOfferingId: product_offering_id,
      receiverMessage: receiver_message || 'MoMo v2 Payment',
      senderNote: sender_note || 'MoMo v2 Payment',
      maxNumberOfRetries: max_retries,
      includeSenderCharges: include_sender_charges,
      referenceId,
    });

    return c.json({
      success: true,
      message: `Payment v2.0 initiated for ${customer_reference}.`,
      reference_id: referenceId,
      external_transaction_id: momoResult.externalTransactionId,
      status: momoResult.status || 'PENDING'
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}

/**
 * ── GET PAYMENT STATUS v2.0 ──
 * GET /v1/momo/v2/payment/:referenceId
 */
export async function getPaymentV2Controller(c) {
  try {
    const referenceId = c.req.param('referenceId');
    const result = await getPaymentV2Status(c.env, referenceId);
    return c.json({ reference_id: referenceId, result });
  } catch (err) {
    return errorResponse(c, err);
  }
}

