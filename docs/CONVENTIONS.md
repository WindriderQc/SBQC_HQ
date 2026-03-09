# SBQC Conventions

## Repository Roles

- `SBQC`: architecture, orchestration, shared docs, cross-repo scripts
- `AgentX`: user-facing AI product and orchestration platform
- `DataAPI`: data collection, storage, scanning, export, and utility API

## What Belongs Where

Put code in a product repo when it:

- is deployed with that product
- uses that product's runtime internals
- is tested as part of that product

Put assets in `SBQC` when they are:

- cross-repo operational scripts
- architecture decisions
- integration contracts
- workspace setup docs

## Integration Rules

- `AgentX` may call `DataAPI` through explicit HTTP contracts
- `DataAPI` should not import or rely on `AgentX` internals
- shared behavior should be documented before being generalized
- shared packages should be extracted only after repeated proven reuse

## Future Small Projects

Default rule:

- new deployable service = new peer repo under `SBQC`
- reusable library with stable API = candidate shared package
- experimental prototype = start as peer repo, then promote or archive
