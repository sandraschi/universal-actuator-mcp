# universal-actuator-mcp Agent Context

Fleet MCP server. See `justfile` for available recipes.

## Quick Ref

```powershell
uv run pytest tests/ -q
```

## HTTP Daemon + Stdio Proxy

- Daemon port: **11239** (`GET /health` → `{"status":"ok"}`); frontend :11240 (Vite proxy).
- Entry: `server:main` — stdio for Claude Desktop, SSE/HTTP when `MCP_TRANSPORT=sse`.
- State: LanceDB RAG + `backend/state/milestones.json` (no NSSM service; stdio-proxy
  migration per SOTA §2.3 is deferred — see CHANGELOG).
- Probe env: `UA_SSE_PORT` / `MCP_PORT` override the port; `FLEET_NODE_URL` sets the
  node registry behind `GET /api/fleet/servers`.
- Never run two daemons: `start.ps1` (fleet engine) owns zombie-clearing; don't
  hand-start uvicorn alongside it.


## Fleet rules: line endings and branches

- Line endings are LF only (UTF-8, no BOM); only `.bat` and `.cmd` keep CRLF. The repo's
  `.gitattributes` (`* text=auto eol=lf`) and `.editorconfig` enforce this; do not remove or
  loosen them. If a tool wrote CRLF, convert your own files back to LF before committing, and
  never commit a whole-file line-ending diff.
- One trunk: work on the default branch. Do not leave `agent/*`, feature or WIP branches behind.
  If a risky change needs isolation, use a short-lived branch or worktree, rebase it onto the
  trunk, merge it and delete it before you finish.
- Before pushing, `git fetch` and rebase onto the remote trunk. Never force-push the trunk.
- Full rules: `mcp-central-docs/templates/agent_kit/AGENTS.md` and
  `mcp-central-docs/standards/GIT_AND_GITHUB.md`.
