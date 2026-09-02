export async function notifyScoreUpdate(env, userId, score, tier, previousTier) {
  if (!env?.NOTIFICATION_WEBHOOK) return;
  try {
    await fetch(env.NOTIFICATION_WEBHOOK, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        type: 'SCORE_UPDATE',
        user_id: userId,
        score,
        tier,
        previous_tier: previousTier,
        message:
          tier !== previousTier
            ? `Congratulations! You've moved to ${tier} tier.`
            : `Your credit score has been updated to ${score}.`,
        timestamp: new Date().toISOString(),
      }),
    });
  } catch (err) {
    console.warn('[notificationService] notifyScoreUpdate failed:', err.message);
  }
}

export async function notifyLoanDisbursed(env, userId, loanId, amount) {
  if (!env?.NOTIFICATION_WEBHOOK) return;
  try {
    await fetch(env.NOTIFICATION_WEBHOOK, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        type: 'LOAN_DISBURSED',
        user_id: userId,
        loan_id: loanId,
        amount,
        message: `Your loan of ${amount} has been disbursed to your MoMo wallet.`,
        timestamp: new Date().toISOString(),
      }),
    });
  } catch (err) {
    console.warn('[notificationService] notifyLoanDisbursed failed:', err.message);
  }
}
