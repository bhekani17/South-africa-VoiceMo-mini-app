export function percentileRank(arr, value) {
  if (!arr || arr.length === 0) return 0.5;
  const below = arr.filter(v => v < value).length;
  return below / arr.length;
}

export function stdDev(values) {
  if (!values || values.length < 2) return 0;
  const mean = values.reduce((a, b) => a + b, 0) / values.length;
  const variance =
    values.map(v => (v - mean) ** 2).reduce((a, b) => a + b, 0) / values.length;
  return Math.sqrt(variance);
}

export function clamp01(v) {
  return Math.max(0, Math.min(1, v || 0));
}

export function tierForScore(score) {
  if (score >= 800) return 'platinum';
  if (score >= 600) return 'gold';
  if (score >= 400) return 'silver';
  return 'bronze';
}

export function ulid() {
  const chars = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  const now = Date.now();
  let ts = now;
  let result = '';
  for (let i = 9; i >= 0; i--) {
    result = chars[ts % 32] + result;
    ts = Math.floor(ts / 32);
  }
  let rand = '';
  for (let i = 0; i < 16; i++) {
    rand += chars[Math.floor(Math.random() * 32)];
  }
  return result + rand;
}
