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

export async function registerUser(db, momoUserId, phoneNumber, fullName, saId, pin) {
  const id = ulid();
  const now = new Date().toISOString();

  await db
    .prepare(
      `INSERT INTO users (id, momo_user_id, phone_number, full_name, sa_id, pin, kyc_tier, status, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, 'basic', 'active', ?, ?)`
    )
    .bind(id, momoUserId, phoneNumber || null, fullName || null, saId || null, pin || null, now, now)
    .run();

  return { id, momo_user_id: momoUserId, phone_number: phoneNumber, full_name: fullName, sa_id: saId, kyc_tier: 'basic', status: 'active', created_at: now };
}

export async function getUserByPhone(db, phoneNumber) {
  if (!phoneNumber) return null;
  const digitsOnly = String(phoneNumber).replace(/\D/g, '');
  const local = digitsOnly.startsWith('27') ? '0' + digitsOnly.substring(2) : digitsOnly;
  const intlWithPlus = digitsOnly.startsWith('27') ? '+' + digitsOnly : (digitsOnly.startsWith('0') ? '+27' + digitsOnly.substring(1) : '+27' + digitsOnly);
  const intlNoPlus = intlWithPlus.replace('+', '');

  return db
    .prepare('SELECT * FROM users WHERE phone_number = ? OR phone_number = ? OR phone_number = ? OR phone_number = ? LIMIT 1')
    .bind(phoneNumber, local, intlWithPlus, intlNoPlus)
    .first();
}

