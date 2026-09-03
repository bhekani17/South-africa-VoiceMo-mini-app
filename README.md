# MoMo Credit API

Cloudflare Worker API for MTN MoMo account linking, credit scoring, lending,
repayments, transfers, support, and scheduled scoring jobs.

## Development

```bash
cd backend
npm install
npm test
npm run dev
```

Apply local D1 migrations with:

```bash
npm run db:migrate:local
```

API documentation is available at `/docs` and `/openapi.json` when the Worker
is running. Configure secrets through Wrangler or a local, untracked
`backend/.dev.vars` file. Never commit credentials.

See [backend/API_DOCS.md](backend/API_DOCS.md) for the endpoint reference.