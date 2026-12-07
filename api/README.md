# DGM API

Node.js/Express API for the DGM 3–6–9 Android client.

## Required environment

- `DATABASE_URL`: Neon PostgreSQL pooled connection string.
- `NEON_AUTH_BASE_URL`: Neon Auth branch base URL.
- `NEON_AUTH_JWKS_URL`: Neon Auth JWKS endpoint.
- `PORT`: supplied by Render.

Never commit these values. The API verifies Neon Auth JWTs against the branch JWKS and derives the profile from the verified token subject; clients cannot choose another user's profile ID.

## Routes

- `GET /health` — database readiness.
- `GET /api/v1/windows` — public DGM window definitions.
- `GET /api/v1/me` — authenticated profile.
- `GET /api/v1/entries` — authenticated user's journal entries.
- `POST /api/v1/entries` — create an authenticated user's daily entry.

## Local run

```bash
npm install
DATABASE_URL=... NEON_AUTH_BASE_URL=... NEON_AUTH_JWKS_URL=... npm start
```
