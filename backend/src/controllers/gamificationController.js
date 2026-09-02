import { getUserById } from '../models/userModel.js';
import { errorResponse, NotFoundError } from '../lib/errors.js';

async function getOrCreateGamification(db, userId) {
  let row = await db.prepare('SELECT * FROM user_gamification WHERE user_id = ?').bind(userId).first();
  if (!row) {
    const now = new Date().toISOString();
    await db.prepare(
      'INSERT INTO user_gamification (user_id, xp_points, login_streak, last_login_date, quizzes_completed, updated_at) VALUES (?, 0, 0, NULL, 0, ?)'
    ).bind(userId, now).run();
    row = { user_id: userId, xp_points: 0, login_streak: 0, last_login_date: null, quizzes_completed: 0, updated_at: now };
  }
  return row;
}

export async function claimDailyLogin(c) {
  try {
    const userId = c.req.param('userId');
    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    const g = await getOrCreateGamification(c.env.DB, userId);
    const todayStr = new Date().toISOString().slice(0, 10);
    const lastStr = g.last_login_date ? g.last_login_date.slice(0, 10) : null;

    if (lastStr === todayStr) {
      return c.json({ message: 'Daily login already claimed today', xp_points: g.xp_points, login_streak: g.login_streak }, 200);
    }

    const yesterday = new Date(Date.now() - 86400000).toISOString().slice(0, 10);
    const newStreak = lastStr === yesterday ? g.login_streak + 1 : 1;

    // XP: 10 base, 20 at 7-day streak, 30 at 30-day streak
    let xpAwarded = 10;
    if (newStreak >= 30) xpAwarded = 30;
    else if (newStreak >= 7) xpAwarded = 20;

    const newXp = g.xp_points + xpAwarded;
    const now = new Date().toISOString();

    await c.env.DB.prepare(
      'UPDATE user_gamification SET xp_points = ?, login_streak = ?, last_login_date = ?, updated_at = ? WHERE user_id = ?'
    ).bind(newXp, newStreak, now, now, userId).run();

    return c.json({
      message: `Daily login claimed! +${xpAwarded} XP`,
      xp_awarded: xpAwarded,
      xp_points: newXp,
      login_streak: newStreak,
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function completeQuiz(c) {
  try {
    const userId = c.req.param('userId');
    const body = await c.req.json().catch(() => ({}));
    const quizScore = parseFloat(body.score ?? 100);

    const user = await getUserById(c.env.DB, userId);
    if (!user) throw new NotFoundError('User');

    const g = await getOrCreateGamification(c.env.DB, userId);

    // XP: 5 for <60%, 15 for 60–89%, 25 for 90%+
    let xpAwarded = 5;
    if (quizScore >= 90) xpAwarded = 25;
    else if (quizScore >= 60) xpAwarded = 15;

    const newXp = g.xp_points + xpAwarded;
    const newQuizzes = g.quizzes_completed + 1;
    const now = new Date().toISOString();

    await c.env.DB.prepare(
      'UPDATE user_gamification SET xp_points = ?, quizzes_completed = ?, updated_at = ? WHERE user_id = ?'
    ).bind(newXp, newQuizzes, now, userId).run();

    return c.json({
      message: `Quiz completed! +${xpAwarded} XP`,
      xp_awarded: xpAwarded,
      xp_points: newXp,
      quizzes_completed: newQuizzes,
      quiz_score: quizScore,
    });
  } catch (err) {
    return errorResponse(c, err);
  }
}
