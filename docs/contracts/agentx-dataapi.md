# AgentX <-> DataAPI Contract

## Intent

Keep the integration explicit and replaceable.

`AgentX` is the orchestrator and client.
`DataAPI` is the service provider for data and utility operations.

## Current Connection Model

`AgentX` environment:

- `DATAAPI_BASE_URL`
- `DATAAPI_API_KEY`

`DataAPI` environment:

- `DATAAPI_API_KEY`

## Boundary

`AgentX` should use `DataAPI` for:

- file scanning
- storage-related utility actions
- ingestion jobs and adapters
- external data proxy endpoints
- export-oriented utility endpoints

`AgentX` should retain ownership of:

- user-facing chat flows
- RAG orchestration
- model routing
- analytics dashboards
- workspace and operator experiences

## Interface Rules

- version external endpoints deliberately
- keep auth header requirements stable
- prefer additive API changes over breaking rewrites
- document new cross-repo dependencies in this file
- avoid hidden coupling through database-level assumptions

## Local Development

- `AgentX`: `http://localhost:3080`
- `DataAPI`: `http://localhost:3003`

Shared local auth expectation:

- AgentX sends `x-api-key: <DATAAPI_API_KEY>` to DataAPI protected tool routes
