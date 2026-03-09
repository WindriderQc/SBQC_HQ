# ADR 0001: Repository Strategy

## Status

Accepted

## Context

SBQC needs a single operating workspace for multiple related applications.
The first two core repositories are:

- `AgentX`
- `DataAPI`

Both projects are already independently structured and independently deployable.

## Decision

SBQC will use a multi-repo workspace model, not a merged monorepo application model.

The `SBQC` root will act as the headquarters layer for:

- architecture decisions
- shared operational documentation
- cross-repo scripts
- future integration standards

The application repositories remain standalone.

## Consequences

Positive:

- preserves clean deployability
- reduces accidental coupling
- allows gradual integration
- keeps git history and issue tracking product-specific
- makes it easier to add more peer services later

Negative:

- shared tooling must be coordinated explicitly
- cross-repo changes require disciplined versioning and testing
- local developer setup needs orchestration at the root

## Rules

- Shared logic is not copied blindly between repos
- Cross-repo integration should happen through explicit interfaces
- Only extract shared packages after repeated duplication is proven
- Product repos own their own runtime and release lifecycle
