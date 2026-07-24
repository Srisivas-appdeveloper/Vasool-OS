# Vasool OS Backend Foundation

FastAPI foundation for Vasool OS, an offline-first recurring-collection
platform. This service is not lending software. Customer, Collection, payment
schedule, and reporting business models are intentionally absent until their
domain and database designs are approved.

## Toolchain

- Python 3.13+
- FastAPI and Pydantic v2
- async SQLAlchemy 2 and PostgreSQL
- Alembic migrations
- Redis for refresh-token rotation and rate-limit state
- PyJWT and bcrypt
- Pytest, Ruff, Mypy, and coverage
- Docker, Docker Compose, and Nginx

## Architecture

```text
backend/
├── app/
│   ├── api/            HTTP composition and versioned routers
│   ├── config/         Typed environment configuration
│   ├── core/           Runtime, logging, errors, exception handlers
│   ├── database/       Async engine, sessions, metadata, model mixins
│   ├── dependencies/   FastAPI dependency injection
│   ├── middleware/     Request IDs, logging, rate limits, security headers
│   ├── models/         Approved SQLAlchemy models (currently empty)
│   ├── repositories/   Repository abstractions
│   ├── schemas/        Pydantic request/response contracts
│   ├── security/       JWT, password hashing, RBAC
│   ├── services/       Application services and Redis token state
│   ├── utils/          Framework-independent helpers
│   └── workers/        Background-job contracts
├── migrations/         Alembic environment and reviewed revisions
├── nginx/              Reverse-proxy configuration
└── tests/              Unit and API tests
```

Dependencies point inward: API code invokes application services, services use
security and repository contracts, and infrastructure implements those
contracts. HTTP handlers contain no persistence or token logic.

## Local Setup

From `backend/`:

```bash
cp .env.example .env
make bootstrap
make check
```

Set a unique `JWT_SECRET_KEY` and database credentials before starting the
service. Never commit `.env`.

Run the API directly:

```bash
make run
```

Run the complete local stack from the repository root:

```bash
cp .env.example .env
# Replace POSTGRES_PASSWORD and JWT_SECRET_KEY.
docker compose up --build
```

Nginx exposes the API on `http://localhost:8080` by default. Production HTTPS
must terminate at the deployment load balancer or at a separate Nginx TLS
server block using managed certificates. Do not place private keys in this
repository.

## Runtime Configuration

Pydantic Settings reads environment variables and an optional `.env` file.
Production startup fails when:

- the local-only JWT secret is still configured;
- debug mode is enabled;
- trusted hosts are missing or contain a wildcard.

PostgreSQL passwords containing URL-reserved characters must be percent-encoded
inside `DATABASE_URL`.

## API

- `GET /health/live` — process liveness
- `GET /health/ready` — PostgreSQL and Redis readiness
- `POST /api/v1/auth/login` — local/test bootstrap login when explicitly enabled
- `POST /api/v1/auth/refresh` — one-time, device-bound refresh-token rotation
- `POST /api/v1/auth/logout` — device-bound refresh-token revocation
- `/docs`, `/redoc`, `/openapi.json` — enabled outside locked-down production

Customer, Collection, dashboard, report, settings, and user router boundaries
exist but expose no premature business endpoints.

Every response carries `X-Request-ID`. Errors use a stable envelope and request
validation never echoes submitted values, preventing passwords or tokens from
appearing in error bodies.

## Authentication and Security

Access and refresh tokens are distinct JWT types with issuer, audience,
subject, expiry, issued-at time, unique JTI, role claims, optional business
scope, and optional device scope.

Refresh JTIs are hashed before becoming Redis keys. Rotation atomically
consumes the previous credential, preventing replay. Logout revokes the current
refresh credential.

The local/test bootstrap login is disabled by default, requires a bcrypt hash,
and is rejected by configuration outside local/test environments. It exists
only to exercise the mobile-to-backend authentication contract until approved
user persistence is implemented. Production login will replace that credential
source without changing the mobile response contract.

RBAC uses `require_roles(...)`, while tenant/business isolation must also be
enforced by every future repository query. Roles never replace tenant checks.

The service also configures:

- bcrypt password hashing;
- strict CORS and trusted-host policies;
- application and Nginx rate-limit layers;
- no-store, anti-framing, MIME-sniffing, referrer, permissions, and CSP headers;
- structured request and mutation audit logs;
- sanitized global exception handling.

Rate limiting fails open if Redis is temporarily unavailable so collection
operations remain available; readiness becomes degraded and perimeter Nginx
limits remain active.

## Database and Migrations

The baseline Alembic revision intentionally creates no tables:

```bash
make migrate
make revision message="add approved model"
```

Before generating a migration:

1. approve the domain and database design;
2. create an ADR for material persistence decisions;
3. import the model from `app/models/__init__.py`;
4. review generated upgrade and downgrade SQL;
5. test the migration against a disposable PostgreSQL database.

Never use `Base.metadata.create_all()` in application startup.

## Quality Gates

```bash
make lint
make typecheck
make test
make check
```

CI runs Ruff formatting/lint checks, strict Mypy, coverage-enforced Pytest,
Alembic offline SQL generation, and a Docker build.
