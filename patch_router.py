import re

with open('backend/src/router.js', 'r') as f:
    content = f.read()

content = content.replace(
    "import { momoSSOLogin, syncMomoHistory, getUserSummary , deleteUser } from './controllers/userController.js';", 
    "import { momoSSOLogin, syncMomoHistory, getUserSummary , deleteUser, login, register } from './controllers/userController.js';"
)

content = content.replace(
    "router.post('/v1/auth/momo-sso',               momoSSOLogin);",
    "router.post('/v1/auth/momo-sso',               momoSSOLogin);\nrouter.post('/v1/auth/login',                  login);\nrouter.post('/v1/auth/register',               register);"
)

with open('backend/src/router.js', 'w') as f:
    f.write(content)
