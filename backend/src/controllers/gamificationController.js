import { getUserById } from '../models/userModel.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';

async function addXP(db, userId, points) {
  const user = await getUserById(db, userId);
  if (!user) throw new NotFoundError('User');
  
  let newXp = (user.xp || 0) + points;
  let newLevel = 1;
  if (newXp >= 150) newLevel = 3;
  else if (newXp >= 50) newLevel = 2;

  await db.prepare('UPDATE users SET xp = ?, level = ? WHERE id = ?')
    .bind(newXp, newLevel, userId)
    .run();
    
  return { xp: newXp, level: newLevel };
}

export async function claimDailyLogin(c) {
  try {
    const userId = c.req.param('userId');
    const result = await addXP(c.env.DB, userId, 5);
    return c.json({ message: 'Daily login claimed! +5 XP', ...result });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function completeQuiz(c) {
  try {
    const userId = c.req.param('userId');
    const result = await addXP(c.env.DB, userId, 20);
    return c.json({ message: 'Quiz completed! +20 XP', ...result });
  } catch (err) {
    return errorResponse(c, err);
  }
}
