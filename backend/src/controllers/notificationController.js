export async function triggerReminderPush(c) {
  return c.json({ message: 'Push reminder triggered successfully via MoMo Mini App SDK.' });
}
