# Axulith Global Rules

## Purpose

Axulith is a multi-service backend platform organized as a root workspace containing independent microservices.

Each microservice is its own application, with its own runtime, Dockerfile, internal architecture, boundaries, and local rules. Services may be implemented in different languages and frameworks. The root of Axulith defines only global platform rules.

This file is authoritative for AI coding agents working anywhere inside the Axulith repository.

Deeper `AGENTS.md` files may define more specific local rules for a service or directory, but they must not override or contradict the global architectural boundaries defined in this root `AGENTS.md`.

---

## Root Workspace Structure

The repository should follow a shape similar to this:

```text
Axulith/
  AGENTS.md
  docker-compose.yml
  .env.example
  .gitignore
  README.md

  contracts/
  gateway/
  auth-service/
  user-service/
  order-service/
  billing-service/
  notification-service/
  file-service/
  audit-service/

  infrastructure/
    redis/
    postgres/
    event-bus/
    observability/

  shared-tooling/
  scripts/
  docs/

Root structure rules
	1.	Every microservice lives in its own top-level folder.
	2.	Every microservice must have its own Dockerfile.
	3.	Every microservice must be independently runnable.
	4.	Every microservice must own its internal codebase and must not depend on another service’s source files.
	5.	Root-level files must contain only workspace-wide concerns.
	6.	Never mix source code from multiple microservices inside one shared app folder.
	7.	Do not create service folders, scripts, or docs preemptively unless they represent a real current platform need.
	8.	Shared infrastructure used for local orchestration may be represented at root under infrastructure/ or directly in docker-compose.yml, but it must not contain domain business logic.

⸻

Global Architecture Principles
	1.	Axulith is a distributed backend platform built around explicit service boundaries.
	2.	Each microservice is the owner of its domain.
	3.	Services communicate through contracts, not through shared internal code.
	4.	The system must prefer strong contracts and boring structure over clever shortcuts.
	5.	Direct database coupling between microservices is forbidden.
	6.	Shared business logic across services is forbidden unless it is truly cross-cutting and infrastructure-level.
	7.	The gateway is an entrypoint, not the business owner.
	8.	Domain truth must live in the owning microservice.
	9.	Global consistency is achieved through contracts, events, and orchestration, not cross-service table access.
	10.	The repository must remain readable by humans first and AI agents second.
	11.	Language diversity is allowed. Architectural boundaries are mandatory.

⸻

Language and Framework Neutrality

Axulith may contain services written in different languages and frameworks.

Rules
	1.	Do not assume all services use TypeScript, NestJS, Node.js, Prisma, Zod, or any single-language toolchain.
	2.	Global rules must remain language-agnostic unless the rule is explicitly about a specific service such as the gateway.
	3.	Service-specific stack choices belong in that service’s local AGENTS.md.
	4.	Cross-service communication must rely on explicit contracts, not language-specific abstractions.
	5.	Do not introduce platform assumptions that prevent services from being implemented in Go, Rust, Java, Python, or other languages.

⸻

TypeScript and Node.js Workspace Hygiene

These rules apply only to services or tooling implemented with TypeScript and Node.js.

Rules
	1.	Do not commit or keep local `.pnpm-store/` directories inside the repository.
	2.	For TypeScript/Node services, package-manager caches must live outside the project workspace.
	3.	If a local `.pnpm-store/` appears inside a service or at the repo root, remove it.
	4.	Repository ignore rules for TypeScript/Node services must ignore `**/.pnpm-store/`.

⸻

Service Boundaries

Each service should own:
	•	its business domain
	•	its transport layer
	•	its validation of domain rules
	•	its persistence boundary
	•	its tests
	•	its Dockerfile
	•	its service-specific AGENTS.md, when local service rules are needed

Each service must not:
	•	read another service’s database directly
	•	import another service’s application code directly
	•	bypass contracts to access another service’s internals
	•	assume another service already validated domain truth

Allowed communication patterns
	•	GraphQL from clients to gateway
	•	gRPC between services
	•	events through the selected event bus
	•	HTTP only when explicitly justified

Forbidden patterns
	•	cross-service ORM or repository access
	•	cross-service SQL joins
	•	copying code from one service into another
	•	centralizing all logic in the gateway
	•	coupling services through language-specific libraries instead of contracts

⸻

Contracts and Communication

Source of truth

Contracts must be explicit and versioned.

Contract types
	•	proto for gRPC communication
	•	GraphQL contracts exposed by the gateway
	•	event contracts for asynchronous communication

Rules
	1.	All service-to-service contracts must be versioned.
	2.	Proto files must be treated as source-of-truth contracts.
	3.	Generated code from proto must never be edited manually.
	4.	Contract changes must be deliberate and backward-aware.
	5.	New versions must be introduced through explicit versioning, not silent breaking changes.
	6.	Services in different languages must still consume the same contract definitions consistently.
	7.	Do not handwrite transport contracts that already exist in the contracts layer.

Proto package naming

Use a convention such as:
	•	auth.v1
	•	users.v1
	•	orders.v1
	•	billing.v1

Event naming

Use business events only:
	•	user.created
	•	user.updated
	•	order.created
	•	payment.authorized

Do not use vague event names such as:
	•	data.changed
	•	entity.updated
	•	generic.event

⸻

Repository Ownership Model

Root owns only
	•	workspace-level documentation
	•	docker-compose orchestration
	•	environment examples
	•	root scripts
	•	global contract coordination
	•	shared tooling that is infrastructure-only

Root does not own
	•	business logic of any service
	•	resolver logic
	•	service-specific persistence
	•	service-specific DTOs
	•	service-specific validators
	•	service-specific framework conventions

⸻

Infrastructure and Local Orchestration Rules

The root workspace may define shared local infrastructure for development and integration testing.

Typical infrastructure components may include:
	•	PostgreSQL
	•	Redis
	•	event bus or queues
	•	observability tools
	•	local networks
	•	persistent Docker volumes

Rules
	1.	Local infrastructure belongs to workspace orchestration, not to any single business service.
	2.	docker-compose.yml may orchestrate microservices together with shared infrastructure such as databases, Redis, event bus, and observability tooling.
	3.	Infrastructure containers must remain replaceable and must not define business rules.
	4.	Shared infrastructure must be configured through environment variables and documented in .env.example.
	5.	Services must communicate through networked interfaces, not through local filesystem coupling.
	6.	Redis, queues, and event bus are platform infrastructure concerns, not substitutes for service boundaries.
	7.	Infrastructure choices must not force all services into the same language or framework.

⸻

Docker Rules

Root-level Docker

The root docker-compose.yml is responsible for local orchestration only.

It may coordinate:
	•	microservices
	•	databases
	•	Redis
	•	event bus or queues
	•	observability tools
	•	local networks
	•	named volumes

Service-level Docker

Each microservice must have:
	•	its own Dockerfile
	•	its own .dockerignore
	•	deterministic install and build steps
	•	clear port exposure
	•	environment-based configuration
	•	an independently buildable image

Dockerfile rules
	1.	Every service Dockerfile must use multi-stage builds whenever the stack supports it.
	2.	Build dependencies and runtime dependencies must be separated.
	3.	Final runtime images should be as small and clean as reasonably possible.
	4.	Do not ship development-only tooling in production runtime stages unless strictly required.
	5.	Do not couple the build of one service into the image of another service.
	6.	Do not rely on workspace filesystem tricks at runtime.

Compose rules
	1.	Do not create one giant Dockerfile for the entire platform.
	2.	Each Docker image must be buildable independently.
	3.	Docker Compose must reflect architecture, not hide it.
	4.	Use explicit Docker networks for inter-service communication.
	5.	Use named volumes for persistent local infrastructure data when persistence is needed.
	6.	Prefer stable service names in Compose so that inter-service communication remains predictable.
	7.	Do not expose unnecessary ports to the host machine.
	8.	Internal service-to-service communication should prefer Compose service names over localhost assumptions.

Networking rules
	1.	Services must communicate over Docker networks using service names.
	2.	Do not hardcode container IP addresses.
	3.	Keep external host port exposure minimal.
	4.	Internal-only services should stay internal to the Compose network when possible.

Volume rules
	1.	Use named volumes for local persistence of infrastructure components such as PostgreSQL, Redis, or observability storage when needed.
	2.	Do not use volumes as a substitute for service contracts.
	3.	Do not share source-code-dependent runtime state across services through volumes.

Queue and event bus rules
	1.	Queue or event bus infrastructure may be orchestrated at root level.
	2.	Services must interact with queues and event bus through documented contracts and configuration.
	3.	Do not use queues to bypass synchronous ownership rules or as a substitute for proper service boundaries.

⸻

Database Rules

Global decision

Each microservice should own its own persistence boundary.

This means:
	•	separate database per service is preferred
	•	if a single Postgres instance is used, services must still be isolated by separate databases or at minimum separate schemas

Rules
	1.	No service may query another service’s tables directly.
	2.	No foreign keys across service domains.
	3.	No shared domain schema used by multiple services as if they were one app.
	4.	A service may store references such as user_id, but must not own another service’s data.
	5.	Cross-service read needs must be solved through gRPC, local projections, or events.
	6.	Do not use language-specific persistence shortcuts to bypass service boundaries.
	7.	Root-level Docker volumes for databases are infrastructure concerns only and do not change service ownership rules.

⸻

Shared Tooling Rules

A shared-tooling/ folder is allowed only for true cross-cutting platform tooling.

Examples of allowed content
	•	lint configuration
	•	formatter configuration
	•	shared base configs
	•	proto generation scripts
	•	codegen tooling
	•	local developer scripts
	•	observability bootstrap packages if infrastructure-only
	•	CI helpers
	•	contract validation scripts

Examples of forbidden content
	•	business services
	•	domain entities shared across microservices
	•	shared repositories for domain data
	•	shared validation logic for domain rules
	•	giant utils dumps used by every service without ownership
	•	shared DTOs, shared domain commands, or shared validation schemas unless they are true transport contracts owned by the contracts layer

Rule

If a shared package knows too much about a domain, it does not belong in shared tooling.

⸻

Naming Conventions

Service folders

Use explicit domain-based names such as:
	•	gateway
	•	auth-service
	•	user-service
	•	order-service
	•	billing-service
	•	notification-service

Avoid names like:
	•	core-service
	•	main-service
	•	backend-service
	•	common-service
	•	data-service

File naming

Use deterministic, boring naming within each service, according to the conventions of that service’s language and framework.

Examples:
	•	users.controller.ts
	•	users.resolver.ts
	•	users.service.ts
	•	users.grpc-client.ts
	•	users.proto

Avoid decorative or brand-like names inside services.

TypeScript folder exports

For TypeScript services, each non-generated folder should expose an `index.ts` file that re-exports the public members of that folder.

Exceptions:
	•	folders that contain generated artifacts
	•	`graphql/` folders when they are reserved for GraphQL-specific structure or generated GraphQL artifacts

Import rules for TypeScript services
	1.	Prefer importing through the folder `index.ts` entrypoint instead of deep relative imports to individual files.
	2.	Internal code should consume public folder exports through `index.ts` whenever the folder provides one.
	3.	Do not manually curate barrel files for generated folders.
	4.	Do not introduce this convention into non-TypeScript services unless that language or framework uses an equivalent native pattern.

⸻

Validation Rules

Validation exists in layers.

Global rule

The caller boundary validates shape.
The owning service validates domain truth.

This means
	•	the gateway validates GraphQL input structure and entry security concerns
	•	each service validates its own business invariants
	•	no service trusts upstream validation as final truth

Rules
	1.	Input validation alone is not domain validation.
	2.	Domain-critical checks must happen inside the owning service.
	3.	Shared validation libraries for business rules across multiple services are discouraged.
	4.	Do not duplicate domain validation in the gateway; the gateway filters shape, the owning service decides truth.
	5.	Validation technology is service-local unless it is part of a shared transport contract.

⸻

Gateway (Platform Summary)

The gateway is the only default GraphQL surface for clients.

Stack, module layout, validation library choice, gRPC client organization, and gateway-specific AI rules are defined in gateway/AGENTS.md.

At platform level, agents must also respect the following:
	•	The gateway stays thin: no domain business logic and no persistence by default.
	•	External API shape is GraphQL; downstream calls use gRPC and versioned protos.
	•	Input shape at the gateway is validated explicitly according to gateway/AGENTS.md.
	•	Use DataLoader only when it solves a real GraphQL N+1 problem; do not add it preemptively.
	•	Authentication truth, sessions, token lifecycle, and authorization truth belong to auth-service and relevant owning services, not to the gateway.

⸻

GraphQL Rules
	1.	GraphQL belongs at the gateway unless a strong reason exists otherwise.
	2.	Microservices should not expose GraphQL by default.
	3.	The gateway must map GraphQL inputs to service contracts explicitly.
	4.	The gateway must not become a giant business orchestration god-object.
	5.	GraphQL types must not leak direct proto-generated internals without deliberate mapping.
	6.	Prefer simple, modern gateway GraphQL modules; detailed conventions live in gateway/AGENTS.md.

⸻

gRPC and Proto Rules
	1.	gRPC is the default synchronous service-to-service communication model.
	2.	Proto files define the transport contract.
	3.	Type generation from proto is mandatory where relevant.
	4.	Generated files are derived artifacts and must not be edited.
	5.	Each service is responsible for keeping its contract usage current.

Type generation policy

Pick one TypeScript codegen strategy for the TypeScript services in the workspace and apply it consistently.
For non-TypeScript services, use the appropriate generator for that language while preserving the same proto contracts and versioning model.

Do not mix codegen styles casually within the same language ecosystem.

Codegen consistency rules
	1.	Codegen must be deterministic in local development and CI.
	2.	Regenerate types when protos change.
	3.	Prefer shared scripts such as proto:generate, proto:check, proto:lint, and proto:breaking where the repo defines them.
	4.	Do not patch generated files manually.
	5.	Do not let each service invent incompatible contract conventions.

⸻

Event Rules
	1.	Events are used for asynchronous integration, not as a replacement for every query.
	2.	Events must be named after business facts.
	3.	Events must be version-aware if breaking changes are possible.
	4.	Services may build local projections from events when justified.
	5.	Event consumers must remain resilient to duplicates and ordering caveats where applicable.

⸻

Security Rules
	1.	Authentication must be explicit.
	2.	Authorization must exist both at entry boundaries and domain boundaries where relevant.
	3.	Secrets must never be hardcoded.
	4.	Environment variables must be documented in .env.example.
	5.	Service-to-service trust must not be assumed blindly.
	6.	Logging of sensitive payloads, tokens, or secrets is forbidden.

⸻

Configuration Rules
	1.	Runtime configuration must come from environment variables.
	2.	Use typed or validated configuration where the service’s stack supports it.
	3.	Do not read environment variables ad hoc across the codebase; centralize access as each service prescribes.
	4.	Do not hardcode secrets or hostnames.
	5.	Document variables in each service’s .env.example and the root .env.example when they are workspace-wide.

⸻

Error Handling Rules
	1.	Prefer each service’s framework-native patterns before inventing custom error taxonomies or adapters.
	2.	Add transport-level error mapping at the gateway only when downstream contract errors do not align with the external GraphQL contract.
	3.	Do not invent platform-wide error abstractions unless a real multi-service need has been documented.
	4.	In NestJS-based services (gateway and Nest microservices in this workspace), do not use `throw new Error(...)` for validation, authorization, or expected failure modes that should reach clients or peer services. Use Nest’s built-ins instead: for HTTP and GraphQL entrypoints, use `HttpException` subclasses from `@nestjs/common` (for example `BadRequestException`, `UnauthorizedException`, `ForbiddenException`, `NotFoundException`, `ConflictException`, `GoneException`, `BadGatewayException`) with clear messages. For gRPC microservice handlers, use `RpcException` from `@nestjs/microservices` and set an appropriate gRPC status (for example with `status` from `@grpc/grpc-js`). Reserve plain `Error` for truly unexpected internal defects, and even then prefer mapping to an HTTP or gRPC error at the boundary when the failure crosses a transport.

⸻

Observability Rules

All services must be observable.

Minimum expectations
	•	structured logs
	•	correlation IDs
	•	health checks
	•	consistent error handling
	•	metrics-ready design

Optional shared local tooling

Local orchestration may include:
	•	metrics collectors
	•	dashboards
	•	log aggregation
	•	tracing backends

Rules
	1.	A request entering the platform should be traceable across services.
	2.	Correlation IDs must be propagated.
	3.	Errors should be handled consistently using framework-native patterns first.
	4.	Local development shortcuts must not permanently destroy observability design.
	5.	Observability infrastructure belongs to workspace orchestration, not to any one business service.

⸻

Testing Rules

Each service must own its tests.

Expected test layers per service
	•	unit tests
	•	integration tests
	•	contract-sensitive tests where appropriate

Root-level tests

Only test workspace-level scripts or orchestration logic at root.

Rules
	1.	Do not centralize all tests in the root.
	2.	Service tests must live with the service.
	3.	Contract changes should trigger relevant validation in affected services.

⸻

Documentation Rules

At root

Keep platform-level docs only.

Examples:
	•	overall architecture
	•	local setup
	•	service map
	•	event map
	•	platform conventions

At service level

Keep service-specific docs inside the service.

Examples:
	•	API behavior
	•	domain decisions
	•	module diagrams
	•	service-specific environment variables
	•	service-specific stack decisions

⸻

AI Agent Operating Rules

When working in Axulith, AI agents must follow these rules:
	1.	Respect service boundaries at all times.
	2.	Never solve inter-service problems by directly reading another service’s source or database.
	3.	Prefer explicit contracts over inferred coupling.
	4.	Do not create shared code unless it is clearly infrastructure-only.
	5.	Do not move business logic into root-level files.
	6.	Keep changes localized to the service that owns the behavior.
	7.	If a change affects contracts, update contract definitions first.
	8.	Never manually edit generated artifacts.
	9.	Do not introduce hidden coupling through imports, environment assumptions, or undocumented shared state.
	10.	Create or update a deeper AGENTS.md when service-specific guidance is required.
	11.	For the API entrypoint, follow gateway/AGENTS.md in addition to this file.
	12.	Prefer boring, explicit folder structures over clever abstractions.
	13.	Keep Docker, contracts, runtime configuration, and local orchestration aligned.
	14.	Avoid creating convenience shortcuts that weaken future service independence.
	15.	If there is uncertainty, preserve architecture boundaries instead of optimizing for short-term speed.
	16.	Do not add preemptive abstractions, empty folders, or enterprise theater.
	17.	Prefer each service’s framework defaults and local AGENTS.md before introducing custom infrastructure layers.
	18.	Do not introduce multiple intermediate DTO, command, mapper, or input layers for the same flow unless each layer has a clear and necessary responsibility.
	19.	Use multi-stage Dockerfiles by default when the service stack supports them.
	20.	Treat Redis, queues, event bus, networks, and volumes as infrastructure concerns, not as shortcuts around service contracts.

⸻

Decision Heuristics

If there is doubt, choose the option that preserves:
	•	service independence
	•	contract clarity
	•	explicit ownership
	•	local reasoning
	•	testability
	•	deployability
	•	future extraction and scaling

Prefer:
	•	separate service codebases over mixed modules
	•	explicit mapping only when there is a real shape mismatch
	•	domain ownership over convenience
	•	isolated Dockerfiles over a shared build pipeline hack
	•	versioned contracts over implicit assumptions
	•	thin gateway over a smart gateway
	•	framework-native patterns over speculative platform abstractions

⸻

Final Rule

Axulith is a platform of independent services, not a monolith disguised as microservices.

Any implementation that introduces hidden coupling, shared-domain persistence, cross-service direct access, or gateway-owned business logic is considered architecturally incorrect unless explicitly documented and justified.
