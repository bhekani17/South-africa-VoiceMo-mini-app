import { decayScores } from '../models/userScoreModel.js';
import { errorResponse } from '../lib/errors.js';

export async function triggerScoreDecay(c) {
  try {
    // This job would run monthly. It reduces scores slightly for inactivity.
    await decayScores(c.env.DB);
    return c.json({ status: 'success', message: 'Score decay applied' });
  } catch (err) {
    return errorResponse(c, err);
  }
}
