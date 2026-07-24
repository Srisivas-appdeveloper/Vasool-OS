# Vasool OS

Vasool OS is an offline-first collection management platform for independent financiers and recurring-collection businesses. It helps field teams manage Customers, expected payment Occurrences, Collections, pending work, history, reports, and analytics faster than a paper notebook.

Vasool OS is **not lending software**. It does not originate, underwrite, price, disburse, or enforce loans.

## Project Status

The approved [Product Vision](docs/01_PRODUCT_VISION.md) is the product source
of truth. The repository contains the Flutter foundation and a production-grade
FastAPI backend foundation. Customer, Collection, reporting, and other business
features remain deferred until their domain contracts are approved.

## Product Experience Direction

- Faster than a notebook with minimal typing
- Tamil-first, multilingual-ready user experience
- Cash, UPI, partial-payment, and missed-payment recording
- Offline operation with secure synchronization
- Clear owner reports without invasive collector surveillance
- Secure, premium mobile experience on practical field devices

## Repository Structure

```text
Vasool-OS/
├── mobile/                 Flutter mobile application
├── backend/                Python and FastAPI backend
├── docs/                   Product and engineering documentation
├── branding/               Approved brand source assets
├── .github/                GitHub Actions and repository templates
├── .env.example            Local non-secret environment template
├── docker-compose.yml      PostgreSQL, Redis, API, and Nginx stack
├── README.md               Repository orientation
└── LICENSE                 Proprietary license
```

There is intentionally no `website/` or `admin/` application. New deployable applications require an approved product decision and Architecture Decision Record (ADR).

## Technology Direction

### Mobile

- Flutter and Dart
- Riverpod
- Go Router
- Material 3
- Offline local persistence selected through an ADR
- Platform secure storage

### Backend

- Python
- FastAPI
- PostgreSQL
- SQLAlchemy
- Alembic
- JWT-based authentication

### Infrastructure

- Docker and Docker Compose
- GitHub Actions
- Nginx
- HTTPS

Runtime version ranges and quality gates are defined in each application
package. Dependency upgrades require review and must preserve committed API,
security, persistence, and offline contracts.

## Architecture Invariants

- Clean Architecture and SOLID principles
- Feature-first modules
- Repository pattern and dependency injection
- Offline-first reads and durable local writes
- No business logic in UI widgets or HTTP route handlers
- No global mutable state
- Server-enforced tenant isolation
- Explicit synchronization, retry, idempotency, and conflict rules
- Major decisions documented as ADRs before implementation

## Local Backend Stack

Docker is required for the complete local backend stack.

```bash
cp .env.example .env
```

Replace `POSTGRES_PASSWORD` and `JWT_SECRET_KEY` in `.env`, then run:

```bash
docker compose up --build
```

Nginx exposes the API at `http://localhost:8080`. PostgreSQL and Redis stay on
the internal backend network except for PostgreSQL's explicitly configured
development port. See [backend/README.md](backend/README.md) for direct Python
setup, migrations, API contracts, and security behavior.

The committed configuration contains no production credentials. `.env` is
ignored by Git.

## Documentation Workflow

Documentation is created and reviewed one document at a time. Later documents may refine an earlier decision, but they must identify conflicts explicitly and update every affected contract.

1. Product vision
2. Product requirements
3. System architecture
4. Database design
5. API specification
6. Security architecture
7. UI/UX guidelines
8. Flutter architecture
9. Backend architecture
10. Design system
11. AI implementation rules
12. Testing strategy
13. Deployment and roadmap

## Contribution Rules

- Read the approved documents before changing implementation or contracts.
- Do not rename protected domain concepts.
- Do not add production dependencies without approval.
- Do not commit credentials, personal data, or production exports.
- Include tests and migration impact for behavioral changes.
- Create an ADR before changing architecture, sync behavior, domain entities, tenancy, persistence, identifiers, or public contracts.

## License

Vasool OS is proprietary software. See [LICENSE](LICENSE).
