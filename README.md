# SBQC HQ

This folder is the control plane for the SBQC development ecosystem.

It is not a product application. It is the place where we coordinate:

- repository layout
- shared standards
- local development workflows
- cross-repo integration
- architecture decisions

## Current Repositories

- `AgentX/`: primary AI application and orchestration layer
- `DataAPI/`: companion data services and ingestion platform

## Recommended Strategy

Do not merge `AgentX` and `DataAPI` into one application.

Keep them as separate repositories inside one shared workspace:

- `AgentX` remains the user-facing and orchestration-heavy app
- `DataAPI` remains the data and integration service
- `SBQC` becomes the headquarters repo/workspace that coordinates both

This gives you:

- independent release cycles
- cleaner ownership boundaries
- lower deployment risk
- easier testing
- room for more small projects without turning one app into a monolith

## Why Not One App

Both repositories already have their own:

- runtime entrypoints
- test suites
- deployment concerns
- documentation
- environment variables

Merging them now would create a larger coupled system without first defining stable contracts between them.

The right order is:

1. Keep repos separate
2. Define clean interfaces between them
3. Extract shared tooling only when duplication becomes obvious

## Target Topology

```text
SBQC/
|-- README.md
|-- SBQC.code-workspace
|-- docs/
|   `-- decisions/
|       `-- 0001-repo-strategy.md
|-- scripts/
|   `-- repo-status.ps1
|-- AgentX/
`-- DataAPI/
```

## Integration Direction

Preferred responsibility split:

- `AgentX`: chat UX, orchestration, RAG, workflows, operator dashboard
- `DataAPI`: scanning, exports, ingestion jobs, external data adapters, utility endpoints

`AgentX` can depend on `DataAPI` over HTTP or another explicit interface.
`DataAPI` should avoid depending on `AgentX` internals.

## Immediate Constraints

`DataAPI` currently has a Windows-hostile file path collision:

- `public/js/Tools.js`
- `public/js/tools.js`

That must be resolved before treating this workspace as reliably cross-platform.

## Next HQ Moves

- document repo boundaries and integration contracts
- standardize environment setup across repos
- add shared status/health scripts at the HQ level
- decide which small projects belong as peer repos versus libraries
- add a root task runner only if it reduces friction without hiding per-repo ownership

## HQ Commands

From the `SBQC` root:

```bash
npm run bootstrap:env
npm run install
npm run doctor
npm run status
npm test
npm run dev:up
npm run dev:status
npm run dev:down
npm run dev:up:nodemon
npm run dev:up:start
npm run dev:status:local
npm run dev:down:local
npm run pm2:up
npm run pm2:status
npm run pm2:down
```

`dev:*` defaults to PM2 for Linux parity.
`*:local` and `dev:up:nodemon` are fallback local-process workflows.

`dev:restart` is available for PM2 restart flow.
`dev:restart:nodemon` does local stop/start with nodemon profile.

PM2 app names:

- `sbqc-dataapi`
- `sbqc-agentx`

Runtime metadata and logs are written to:

- `.runtime/state/*.json`
- `.runtime/logs/*.log`
- `.runtime/pm2/*.log`

## Key Docs

- `docs/decisions/0001-repo-strategy.md`
- `docs/CONVENTIONS.md`
- `docs/contracts/agentx-dataapi.md`
