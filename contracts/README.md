# Axulith Contracts

`contracts/` is the language-neutral source of truth for Axulith transport contracts.

It contains versioned raw `.proto` files that may be consumed by TypeScript, Go, Rust, Java, Python, or any other language with protobuf/gRPC tooling.

## Rules

- Edit contract definitions here first.
- Treat service-local `contracts/` folders as vendored build artifacts for standalone service builds.
- Regenerate TypeScript artifacts after contract changes.
- Package and publish raw `.proto` files for non-TypeScript consumers.

## Current Packages

- `auth.v1`
- `users.v1`
- `commerce.v1`
- `orders.v1`
- `payments.v1`

## Distribution

`contracts/` is the source of truth. Service-local `contracts/` folders are vendored copies for standalone builds and should be synchronized from root contracts.
