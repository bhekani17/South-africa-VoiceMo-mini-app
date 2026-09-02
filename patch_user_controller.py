import re

with open('backend/src/controllers/userController.js', 'r') as f:
    content = f.read()

content = content.replace(
    "import { createUser, getUserByMomoId, getUserById, registerUser, getUserByPhone } from '../models/userModel.js';",
    "import { createUser, getUserByMomoId, getUserById, registerUser, getUserByPhone } from '../models/userModel.js';\nimport { checkAccountHolderActive } from '../services/momoApiClient.js';"
)

register_check = """
    let user = await getUserByPhone(c.env.DB, phone_number);
    if (user) {
      return c.json({ error: 'USER_EXISTS', message: 'User with this phone number already exists' }, 400);
    }

    // Verify with MoMo API
    const isMomoActive = await checkAccountHolderActive(c.env, phone_number);
    if (!isMomoActive) {
      return c.json({ error: 'INVALID_MOMO_ACCOUNT', message: 'Phone number is not an active MTN MoMo account' }, 400);
    }
"""

login_check = """
    let user = await getUserByPhone(c.env.DB, phone_number);
    if (!user || user.pin !== pin) {
      return c.json({ error: 'INVALID_CREDENTIALS', message: 'Invalid phone number or PIN' }, 401);
    }

    // Verify with MoMo API on login to ensure account wasn't suspended
    const isMomoActive = await checkAccountHolderActive(c.env, phone_number);
    if (!isMomoActive) {
      return c.json({ error: 'MOMO_ACCOUNT_SUSPENDED', message: 'Your MTN MoMo account is suspended or inactive' }, 403);
    }
"""

content = re.sub(
    r"    let user = await getUserByPhone\(c\.env\.DB, phone_number\);\n    if \(user\) \{\n      return c\.json\(\{ error: 'USER_EXISTS', message: 'User with this phone number already exists' \}, 400\);\n    \}",
    register_check,
    content,
    count=1
)

content = re.sub(
    r"    let user = await getUserByPhone\(c\.env\.DB, phone_number\);\n    if \(!user \|\| user\.pin !== pin\) \{\n      return c\.json\(\{ error: 'INVALID_CREDENTIALS', message: 'Invalid phone number or PIN' \}, 401\);\n    \}",
    login_check,
    content,
    count=1
)


with open('backend/src/controllers/userController.js', 'w') as f:
    f.write(content)
