# ERPqob India Edition — Freebuff deployment

This branch configures the user-facing product for India: India-only country selection, INR currency, metric units, Indian lakh/crore number grouping, India timezone and the India construction onboarding pack.

## Frontend on Freebuff

Build the Vite frontend as a static site:

- Repository: `https://github.com/sekarkishore0-web/ERPqob`
- Branch: `india-edition-freebuff`
- Root/build directory: `frontend`
- Install command: `npm ci`
- Build command: `npm run build`
- Output directory: `frontend/dist` (relative to repository root; `dist` if the build root is `frontend`)
- Build environment variable: `VITE_API_BASE_URL=https://YOUR-API-HOST/api`

The API URL must be the public HTTPS origin of the running FastAPI backend, including the `/api` prefix. If the backend is served on the same origin behind a reverse proxy, leave this variable unset and the frontend will use `/api`.

## Backend and database requirement

ERPqob is not a static-only application. The unified Docker image runs FastAPI and serves the frontend together on port `8080`; its startup entrypoint requires PostgreSQL through `DATABASE_URL`. It also uses persistent storage at `/data` for application data such as generated secrets and vector data.

If the Freebuff project offers a persistent Docker/container service and managed PostgreSQL, deploy the repository's `deploy/docker/Dockerfile.unified` with:

- Container port: `8080`
- Health check: `/api/health`
- Required secret: `DATABASE_URL` (PostgreSQL connection string)
- Required secret: `JWT_SECRET` (generate a strong unique value)
- Persistent volume mounted at: `/data`
- Production setting: `APP_ENV=production`
- Frontend serving: `SERVE_FRONTEND=true`

If Freebuff only offers static/edge hosting and does not run persistent Python containers or PostgreSQL, deploy the frontend on Freebuff and host the FastAPI container plus PostgreSQL on a compatible service. Set `VITE_API_BASE_URL` to that backend URL and configure the backend's `ALLOWED_ORIGINS` to include the exact Freebuff frontend origin. Do not replace PostgreSQL with D1: this application uses PostgreSQL-specific backend persistence and the existing ORM/schema is not a drop-in D1 deployment.

## Production checks

1. Confirm the frontend build succeeds.
2. Confirm `GET /api/health` returns healthy from the deployed backend.
3. Confirm login, project creation, BOQ, cost catalogues, finance, file uploads and background jobs work against the production database.
4. Confirm the browser's API requests target the configured API origin and pass CORS.
5. Confirm INR is used in newly created projects, invoices, BOQ and cost catalogues.
6. Confirm the deployed app has persistent database and `/data` storage.

Do not mark the application fully deployed until both the frontend and backend/database checks pass.
