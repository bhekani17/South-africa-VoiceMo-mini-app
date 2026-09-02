import re

with open('backend/src/router.js', 'r') as f:
    content = f.read()

content = content.replace("import { Hono } from 'hono';", "import { Hono } from 'hono';\nimport { cors } from 'hono/cors';")

content = content.replace("const router = new Hono();", "const router = new Hono();\n\nrouter.use('*', cors({\n  origin: '*',\n  allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],\n  allowHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],\n}));")

with open('backend/src/router.js', 'w') as f:
    f.write(content)
