import { ulid } from '../lib/normalize.js';

export async function createUser(db, momoUserId, phoneNumber) {
  const id = ulid();
  const now = new Date().toISOString();

  await db
    .prepare(
      `INSERT INTO users (id, momo_user_id, phone_number, kyc_tier, status, created_at, updated_at)
       VALUES (?, ?, ?, 'basic', 'active', ?, ?)`
    )
    .bind(id, momoUserId, phoneNumber || null, now, now)
    .run();

  return { id, momo_user_id: momoUserId, phone_number: phoneNumber, kyc_tier: 'basic', status: 'active', created_at: now };
}

/**
 * Create or update a user whose identity comes from MoMo.
 * MoMo is the identity provider — no PIN or password stored here.
 * KYC tier is set to 'verified' because MTN has already KYC'd the account.
 */
export async function upsertMomoUser(db, formattedPhone, profile = {}) {
  const now = new Date().toISOString();
  const existing = await getUserByMomoId(db, formattedPhone);

  if (existing) {
    if (profile.full_name) {
      await db
        .prepare(`UPDATE users SET full_name = ?, kyc_tier = 'verified', updated_at = ? WHERE momo_user_id = ?`)
        .bind(profile.full_name, now, formattedPhone)
        .run();
    }
    return getUserByMomoId(db, formattedPhone);
  }

  const id = ulid();
  await db
    .prepare(
      `INSERT INTO users (id, momo_user_id, phone_number, full_name, kyc_tier, status, created_at, updated_at)
       VALUES (?, ?, ?, ?, 'verified', 'active', ?, ?)`
    )
    .bind(id, formattedPhone, formattedPhone, profile.full_name || null, now, now)
    .run();

  return { id, momo_user_id: formattedPhone, phone_number: formattedPhone, full_name: profile.full_name || null, kyc_tier: 'verified', status: 'active', created_at: now };
}

export async function getUserByMomoId(db, momoUserId) {
  return db
    .prepare('SELECT * FROM users WHERE momo_user_id = ?')
    .bind(momoUserId)
    .first();
}

export async function getUserById(db, userId) {
  return db.prepare('SELECT * FROM users WHERE id = ?').bind(userId).first();
}

export async function updateUserKyc(db, userId, kycTier) {
  return db
    .prepare(`UPDATE users SET kyc_tier = ?, updated_at = datetime('now') WHERE id = ?`)
    .bind(kycTier, userId)
    .run();
}

export async function getAllActiveUsers(db) {
  const r = await db
    .prepare(`SELECT id FROM users WHERE status = 'active'`)
    .all();
  return (r.results || []).map(row => row.id);
}

