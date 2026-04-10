# Axulith

Axulith is a multi-service backend platform. Each microservice is an independent application with its own `Dockerfile`, persistence boundary, contracts, and delivery lifecycle. Workspace-wide architectural rules live in [`AGENTS.md`](./AGENTS.md).

## Current architecture

The platform is organized around a `gateway` as the client entrypoint and a set of decoupled domain services. Synchronous service-to-service communication uses gRPC with versioned contracts stored in `contracts/`. Asynchronous integration is backed by NATS JetStream. Shared local infrastructure is orchestrated from `docker-compose.yml`.

```mermaid
flowchart LR
  Client[Client] -->|GraphQL + REST auth| GW[gateway]

  GW -->|gRPC auth.v1| Auth[auth-service]
  GW -->|gRPC users.v1| Users[user-service]
  GW -->|gRPC commerce.v1| Commerce[commerce-service]

  Auth -->|Own DB| AuthDB[(auth_service)]
  Users -->|Own DB| UsersDB[(user_service)]
  Commerce -->|Own DB| CommerceDB[(commerce_service)]
  Orders -->|Own DB| OrdersDB[(order_service)]
  Payments -->|Own DB| PaymentsDB[(payment_service)]

  Orders[order-service] <--> NATS[(NATS JetStream)]
  Payments[payment-service] <--> NATS
  Auth <--> NATS
  Users <--> NATS
  Commerce <--> NATS
  GW <--> NATS

  PG[(Shared PostgreSQL<br/>with separate databases)] --- AuthDB
  PG --- UsersDB
  PG --- CommerceDB
  PG --- OrdersDB
  PG --- PaymentsDB

  Redis[(Redis)]:::optional

  classDef optional fill:#f5f5f5,stroke:#999,color:#333
```

### Gateway integration status

- `gateway` exposes GraphQL and authentication REST routes.
- It currently consumes `auth-service`, `user-service`, and `commerce-service` over gRPC.
- `order-service` and `payment-service` are already part of the workspace topology, have contracts, and run in local orchestration, but they are not direct gateway dependencies in the current `docker-compose` setup yet.

## Platform principles

- The gateway is a thin entry layer, not the owner of business logic.
- Each service owns its domain and its persistence boundary.
- Cross-service database coupling is not allowed.
- Contracts live in `contracts/` and are explicitly versioned.
- Cross-domain consistency is achieved through contracts, gRPC, and events, not cross-imports or cross-service joins.

## Repository map

| Path | Responsibility |
|------|----------------|
| `gateway/` | Public GraphQL API, auth REST routes, and gRPC clients. |
| `auth-service/` | Identities, credentials, sessions, token issuance, and token validation. |
| `user-service/` | User profiles and user domain data. |
| `commerce-service/` | Catalog and commerce capabilities currently exposed through gRPC. |
| `order-service/` | Order domain. |
| `payment-service/` | Payment domain. |
| `contracts/` | Source of truth for versioned `.proto` contracts. |
| `infrastructure/` | Local infrastructure initialization and supporting assets. |
| `.agents/` | Agent skills and tooling; not part of runtime. |

## Services and infrastructure

| Component | Role |
|-----------|------|
| `gateway` | Main client entrypoint; GraphQL, auth HTTP, and edge orchestration. |
| `auth-service` | Authentication, base authorization, sessions, and access-token validation. |
| `user-service` | Owner of the user domain. |
| `commerce-service` | Owner of the commerce domain and catalog currently consumed by the gateway. |
| `order-service` | Owner of the order lifecycle. |
| `payment-service` | Owner of the payment lifecycle. |
| `postgres` | Shared local PostgreSQL instance with separate databases per service. |
| `nats` | Event bus and asynchronous messaging layer. |
| `redis` | Auxiliary infrastructure available for cache, locks, or rate limiting. |

## Versioned contracts

The current protobuf packages in the workspace are:

- `auth.v1`
- `users.v1`
- `commerce.v1`
- `orders.v1`
- `payments.v1`

All cross-service contract changes should start in `contracts/`. Generated artifacts inside services are derived outputs and must not be edited manually.

See [`contracts/README.md`](./contracts/README.md) for more details.

## Authentication

System access enters through the `gateway`, which supports two token families:

| Token | Typical use | Validation |
|------|-------------|------------|
| Axulith JWT | Local email/password login | The gateway delegates validation to `auth-service` over gRPC |
| OIDC access token | SSO with an external identity provider | The gateway validates through JWKS |

Main gateway REST routes:

| Method | Route | Purpose |
|--------|-------|---------|
| `POST` | `/auth/register` | Register a new identity and bootstrap the initial user record |
| `POST` | `/auth/login` | Sign in and obtain tokens |
| `POST` | `/auth/logout` | Revoke the local session and clear cookies when enabled |

## Environment configuration

From the repository root:

```bash
cp .env.example .env
```

The root `.env` feeds Docker Compose variables such as published ports, PostgreSQL settings, and shared infrastructure URLs. Each service also defines its own `.env.example` and `.env.docker`.

### Gateway external network

The `gateway` also attaches to the external Docker network `shared-app-network`. If it does not exist, create it once:

```bash
docker network create shared-app-network
```

## Requirements

- Docker
- Docker Compose v2

For host-only development, each service may require additional tooling such as `Node.js`, `pnpm`, `protoc`, or Prisma CLI depending on its local stack.

## Running the stack

Run all commands from the repository root.

### Local development with hot reload

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```

Or using the root script:

```bash
pnpm run build:dev
```

This mode starts infrastructure and services with bind-mounted volumes and `start:dev`.

### Production-like local run

```bash
docker compose up --build
```

Or:

```bash
pnpm run build:prod
```

### Stopping the stack

- `Ctrl+C` when running in the foreground
- `docker compose down` to stop containers
- `docker compose down -v` to remove persistent volumes when you intentionally want a clean reset

## Database migrations

Each Prisma-based service has a one-shot migration container:

```bash
docker compose --profile tools up auth-service-migrate user-service-migrate commerce-service-migrate order-service-migrate payment-service-migrate
```

You can also run them individually:

```bash
docker compose --profile tools up auth-service-migrate
docker compose --profile tools up user-service-migrate
docker compose --profile tools up commerce-service-migrate
docker compose --profile tools up order-service-migrate
docker compose --profile tools up payment-service-migrate
```

Note: the root script `pnpm run build:migration` currently runs only `user-service-migrate`.

## Default ports and endpoints

| Service | URL / address |
|---------|----------------|
| Gateway GraphQL | `http://localhost:3000/graphql` |
| Gateway auth REST | `http://localhost:3000/auth/login`, `/auth/register`, `/auth/logout` |
| Gateway health | `http://localhost:3000/health` |
| Auth health | `http://localhost:3001/health` |
| User health | `http://localhost:3002/health` |
| Commerce health | `http://localhost:3003/health` |
| Order health | `http://localhost:3004/health` |
| Payment health | `http://localhost:3005/health` |
| Auth gRPC | `auth-service:50051` |
| User gRPC | `user-service:50052` |
| Commerce gRPC | `commerce-service:50053` |
| Order gRPC | `order-service:50054` |
| Payment gRPC | `payment-service:50055` |
| PostgreSQL | `localhost:5432` |
| NATS client | `localhost:4222` |
| NATS monitor | `http://localhost:8222` |
| Redis | `localhost:6379` |

Inside Compose, services resolve each other through internal DNS names: `gateway`, `auth-service`, `user-service`, `commerce-service`, `order-service`, `payment-service`, `postgres`, and `nats`.

## Useful root scripts

| Script | Description |
|--------|-------------|
| `pnpm run build:dev` | Starts the development stack with `docker-compose.dev.yml`. |
| `pnpm run build:prod` | Starts the base stack with built images. |
| `pnpm run build:migration` | Runs only the `user-service` migration. |
| `pnpm run subs:status` | Checks workspace submodule status. |
| `pnpm run subs:pull` | Updates submodules. |
| `pnpm run subs:push` | Publishes submodule changes. |
| `pnpm run subs:sync` | Synchronizes references back to the parent repository. |

## Quick start

```bash
cp .env.example .env
docker network create shared-app-network
docker compose --profile tools up auth-service-migrate user-service-migrate commerce-service-migrate order-service-migrate payment-service-migrate
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```

After the stack is up, verify:

- `http://localhost:3000/health`
- `http://localhost:3000/graphql`
- `http://localhost:8222` for the NATS monitor

## Related documentation

- Global architecture rules: [`AGENTS.md`](./AGENTS.md)
- Versioned contracts: [`contracts/README.md`](./contracts/README.md)
