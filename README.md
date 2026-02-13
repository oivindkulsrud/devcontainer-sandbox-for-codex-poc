# Project Docs

## Overview
This repository contains a small Express.js web app plus a devcontainer setup for local development.

## Runtime
- Node.js app entrypoint: `server.js`
- Default port: `8980` (overridable via `PORT`)

## HTTP Endpoints
- `GET /` returns `Hello, World!`
- `GET /hello-whale` returns a text whale ASCII art
- `GET /hello-codex` returns `Hello, Codex!`
- `GET /health` returns JSON `{ status: "ok", timestamp: <ISO-8601> }`

## Local Development
- Install dependencies: `npm install`
- Start: `npm start`
- Dev (auto-reload): `npm run dev`
- Tests: `npm test`

## Makefile Shortcuts
- `make install`
- `make start`
- `make dev`
- `make test` is not defined; use `npm test` directly
- `make env-check` for tool/version checks
- `make codex` runs OpenAI Codex with auto-approval and sandbox bypass (danger mode)

## Devcontainer
- Build image: `make devcontainer-build`
- Start: `make devcontainer-up`
- Shell in container: `make devcontainer-shell`
- Rebuild from scratch: `make devcontainer-refresh`
- Stop: `make devcontainer-down`
- Delete containers/images: `make devcontainer-delete`

## Testing
Tests are in `server.test.mjs` and use `vitest` + `supertest` to validate all endpoints.

## Codex API Key Injection and Danger Mode
- `make codex` reads `OPENAI_API_KEY` from your environment and passes it through to `codex` as `OPENAI_API_KEY` and `OPENAI_KEY`.
- It runs Codex with `--dangerously-bypass-approvals-and-sandbox`, which enables full auto-approval and disables the sandbox.
- `make devcontainer-up` attempts to propagate `OPENAI_API_KEY` into the devcontainer by appending exports to `~/.bashrc` and writing `~/.config/codex/config.json` inside the container when it can detect the container ID.
