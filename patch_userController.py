import re

with open('backend/src/controllers/userController.js', 'r') as f:
    content = f.read()

content = content.replace("import { createUser, getUserByMomoId, getUserById } from '../models/userModel.js';", "import { createUser, getUserByMomoId, getUserById, registerUser, getUserByPhone } from '../models/userModel.js';")

new_funcs = """
export async function register(c) {
  try {
    const body = await c.req.json();
    const { full_name, sa_id, phone_number, pin } = body;

    if (!full_name || !sa_id || !phone_number || !pin) {
      return c.json({ error: 'MISSING_FIELDS', message: 'All fields are required' }, 400);
    }

    let user = await getUserByPhone(c.env.DB, phone_number);
    if (user) {
      return c.json({ error: 'USER_EXISTS', message: 'User with this phone number already exists' }, 400);
    }

    const momoUserId = phone_number; // using phone number as momo id for now
    user = await registerUser(c.env.DB, momoUserId, phone_number, full_name, sa_id, pin);

    return c.json({ 
      user, 
      session_token: `mock-session-${Date.now()}`,
      message: 'Successfully registered'
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}

export async function login(c) {
  try {
    const body = await c.req.json();
    const { phone_number, pin } = body;

    if (!phone_number || !pin) {
      return c.json({ error: 'MISSING_CREDENTIALS', message: 'Phone number and PIN are required' }, 400);
    }

    let user = await getUserByPhone(c.env.DB, phone_number);
    if (!user || user.pin !== pin) {
      return c.json({ error: 'INVALID_CREDENTIALS', message: 'Invalid phone number or PIN' }, 401);
    }

    return c.json({ 
      user, 
      session_token: `mock-session-${Date.now()}`,
      message: 'Successfully logged in'
    }, 200);
  } catch (err) {
    return errorResponse(c, err);
  }
}
"""

content = content + new_funcs

with open('backend/src/controllers/userController.js', 'w') as f:
    f.write(content)
