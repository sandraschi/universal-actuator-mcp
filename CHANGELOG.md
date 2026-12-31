# Changelog — Universal Actuator MCP Hub

All notable changes to this project are documented here.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
Versioning follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Changed
- The installed app's backend port is now 11300 (was 11248, which belongs to yahboom-mcp-native).
  Registered as `universal-actuator-mcp-native`. The Tauri CSP and the installer smoke test config
  named other ports (11239/11240 and 10700) and now use 11300. Installed copies keep 11248 until a
  new installer is built.

### Fixed

- Logs page, live view: each row appears once, newest on top; bursts larger than a page arrive in full. Polling `/api/logs` with `after_id` no longer skips entries written in the same second.

## [2.2.1] — 2026-10-13

### Changed
- Ports moved to top of chain via `fleet-gate/migrate_port.py`: backend 10929 -> **11239**,
  frontend 10982 -> **11240** (now adjacent; old neighbors 10928/10930 belong to lewm/
  songgeneration). Registry, starts README, fleet manifest, vite proxy, Tauri CSPs,
  justfile recipes, docs and badges updated. Old ports freed.

## [2.2.0] — 2026-10-13

### Added (deferred batch from assfix 2026-10-13)
- MCP Apps: `show_fleet_status_card`, `show_rag_stats_card` (`@mcp.tool(app=True)`,
  ToolResult + text fallback, `UA_PREFAB_APPS=0` opt-out).
- `annotations=` on all 16 tools; `output_schema=` dialogic envelopes on all 14 dict tools.
- Dialogic returns: every tool returns `{success, message, data}` (failures add `dialogic`
  remediation); `_error_response()` helper with `logger.exception()`.
- Prompts: `federated_search_brief`, `milestone_review`, `telemetry_triage`.
- Resources: `hub://status`; `SkillsDirectoryProvider` rooted at `skills/`
  (`SKILL.md` moved from repo root, history preserved via `git mv`).
- REST: `GET /api/milestones`, `GET /api/llm/discover|providers|onboarding`.
- Stdio probe: `main()` proxies to the HTTP daemon via `FastMCPProxy` (55s fwd timeout
  against the proxy-wedge class) instead of double-initialising LanceDB.
- Webapp: Inbox (`/inbox`, milestones + activity) and Skills (`/skills`, skill browser) pages;
  Chat skill-first (`/api/skills` preprompt + badge, `/api/llm/chat` proxy with skill receipt);
  LLM page wired (discover/providers, dropdowns persisted, test button);
  backend-status hook (Tauri event + HTTP poll) with topbar dot; `@tauri-apps/api` installed.
- Font/contrast sweep: no `text-xs` outside code, no slate-400/500/600 body text.
- Tests: 44 pass (9 new for cards/resources/routes/probe/classification), coverage 64%.

### Deferred (kept open)
- Ports 10929/10982 non-adjacent: 10928/10930 are taken by lewm/songgeneration — no free
  adjacent port, move would break 3 repos.

## [2.1.1] — 2026-10-13

### Fixed (assfix audit, SOTA rescore pending)

**Security/packaging**
- `mcpb/manifest.json`: `${PWD}` replaced with `${__dirname}` (bundle now starts on real installs);
  tool list synced to the 10 headline tools.
- Ruff: removed `S110`/`S112` from `ignore` (silent-swallow footgun), added `T20` print ban with
  per-file ignores for scripts/tests; fixed the one real `S110` (`ActivityLog.query` now logs).
- `POST /api/shutdown` now responds 200 and exits ~500 ms later (fleet shutdown contract).

**Tool surface**
- All 13 `server.py` tools + 2 media-router tools migrated to `Annotated[..., Field(...)]` params
  with `## Return Format` + `## Examples` docstrings (no `Args:` blocks).
- Fixed stale `mcp.server.fastmcp` import in `routers/media.py`; fixed Pydantic v1 `.dict()` in
  `fleet_aggregator.py`.

**REST**
- New: `GET /api/capabilities`, `GET /api/skills`, `POST /api/llm/chat` + `/stream` (backend proxy),
  `GET /api/v1/diagnostics`, `GET /api/fleet/servers` (same-origin node proxy).
- `webapp` Tools page now uses `/api/fleet/servers` (was hardcoded `localhost:10854`).

**Webapp**
- Migrated npm → bun (`bun.lock` committed); `biome.json` migrated to 2.5.5 with `dist` excluded
  and Tailwind directives enabled; `biome:ci` green (fixed unused imports, `any` types, index keys,
  button types, modal a11y).
- Fixed stale ports (`:10745` chat badge + error text, Tauri CSP `:10700`).
- Dashboard onboarding cue (`data-testid="onboarding-cue"`).

**Repo hygiene**
- `.gitignore`: `.venv/`, `.env`, `*.mcpb`, `reports/` (+ `!docs/assess-reports/`).
- New: `.gitattributes` (LF), `.github/workflows/ci.yml`, `.claude-plugin/`, `.windsurfrules`,
  `.github/copilot-instructions.md`, `.opencode/skills/`, `.agents/skills/`,
  `scripts/pre-commit-biome.ps1`, `docs/` (CONFIGURATION/DEVELOPMENT/TOOLS/TROUBLESHOOTING/ONBOARDING).
- `justfile`: `serve`/`fmt` aliases + `ci` gate recipe.
- Removed dead root `main.py` scaffold stub (entry is `server:main`).

### Deferred (open, scored)

- Inbox + Skills webapp pages (catch-them-all gap).
- Prefab `@mcp.tool(app=True)` cards, tool `annotations=`, `output_schema=`, `@mcp.resource`/`@mcp.prompt`.
- Zustand LLM store; `@tauri-apps/api` install + `backend-status` listener wiring.
- Ports 10929/10982 non-adjacent (registry-level decision, do not change locally).
- `register_media_router()` unwired (declared in docstring; `search_federated` is the live path).

## [2.1.0] — 2026-04-11

### Added
- Standardized `universal_actuator` portmanteau tool per SOTA v14.1.
- Standardized `universal_status` health monitoring.
- Root `/` REST endpoint for availability verification.
- `/telemetry` REST endpoint for real-time fleet analytics.

### Changed
- Migrated to **FastMCP 3.2.3** (SOTA reductionist standard).
- Hardened REST routes to resolve 404 synchronization errors.
- Refactored `FleetManager` for reductionist alignment.
- Updated `justfile` with operational industrial recipes.

## [2.0.0] — 2026-03-30

### 🧠 Modern AI & Vector RAG (March 2026 SOTA)

#### Backend (Advanced AI Integration)
- **LanceDB Vector RAG**: Implemented a local vector database using LanceDB for semantic search across federated media metadata (Calibre, Plex, Immich).
- **[SEP-1577] Agentic Workflow**: Added `agentic_workflow_tool` leveraging `ctx.sample()` for autonomous "Plan → Execute → Audit" mission orchestration.
- **RAG Ingestion**: Developed `ingest_fleet_to_rag` tool for bulk-embedding metadata using `sentence-transformers` (all-MiniLM-L6-v2) with deterministic hash fallbacks.
- **Proactive Diagnostics**: Enhanced `glom_on` discovery with wide-range port scanning (10700-10900) and configuration file analysis.

#### Frontend (Real-time Federation)
- **Tele-Status 2.0**: Upgraded the `/status` page to prioritize real-time health telemetry across the 15-node grid, featuring dynamic glassmorphism indicators and Lucide icon sets.
- **Library RAG Integration**: Wired the `/library` search to favor the semantic RAG index when the "Semantic" toggle is active.

#### DevOps
- **SOTA 3.1 Compliance**: Verified 100% adherence to **FastMCP 3.1** standards and **WEBAPP_PORTS.md** registry.
- **Version Normalization**: Aligned the core backend as `v2.0.0` to reflect architectural maturity.

---

## [1.3.0] — 2026-03-29

### 🚀 Fleet Expansion & SOTA 2026 Refactor

#### Backend (FastMCP 3.1 Migration)
- **Migrated to FastMCP 3.1**: Updated core server logic to align with the March 2026 SOTA standard.
- **Routing Modernization**: Refactored the internal ASGI application from `mcp.app` to **`mcp.http_app`** to resolve attribute regressions and ensure stable REST communication.
- **Startup Automation**: Synchronized `start.ps1` to target the new `.http_app` attribute, resolving the `AttributeError` during fleet boot.

#### Frontend (Vite + React 19 Conversion)
- **Framework Realignment**: Successfully transitioned the dashboard from Next.js to **Vite + React 19** for superior build speed and SOTA compliance.
- **Status Dashboard**: Added a high-fidelity **System Status** page (`/status`) with real-time health telemetry across the 15-node federation, featuring glassmorphism cards and Lucide icons.
- **UI Repair**: Fixed a critical JSX corruption in the **Media Library** (`/library`), restoring the federated search and filter header.
- **Navigation Sync**: Refactored the **Sidebar** and **App Router** to include the new Status page and corrected default imports for standard components.

#### DevOps & Docs
- **README Deep-Refresh**: Synchronized the root documentation with the actual framework stack (Vite/React) and updated architecture diagrams.
- **SOTA Audit**: Verified 100% compliance with **WEBAPP_PORTS.md** (reserved range 10700-10800+).

---

## [1.1.0] — 2026-03-02

### 🌐 Frontend — New Pages & Live Data

#### Added
- **`/library` page** (`frontend/src/app/library/page.tsx`): Federated media browser wired to `GET /library`. Supports full-text search + domain filter tabs (`All / Media / Books / Photos`). Responsive card grid with source badges.
- **`/chat` page** (`frontend/src/app/chat/page.tsx`): Command dispatch terminal with live response stream from `POST /chat`.
- **Library** and **Chat** navigation links added to the sidebar (`Sidebar.tsx`).

#### Changed
- **Dashboard** (`/`): Upgraded from static mock data to live data:
  - Polls `GET /telemetry` every 5 seconds for real CPU/memory/uptime.
  - Fetches `GET /milestones` on mount and displays last 5 milestones as a timeline.
  - Online/Connecting status indicator with formatted uptime display.
- **Fleet page** (`/fleet`): Fixed data shape mismatch — backend returns `discovered_servers[].name`, frontend was reading `servers[].id`. Corrected mapping to use `discovered_servers` array and `name`, `url`, `active` fields.

#### Fixed
- Progress bar components: removed incorrect CSS-variable inline-style pattern; replaced with direct `style={{ width: '...' }}` (standard React dynamic-width pattern).
- Removed stale `eslint-disable-next-line react/forbid-component-props` comments that were wrongly referencing the rule name.

---

### 🔧 Backend — New REST Endpoints

#### Added
- **`GET /milestones`** (`@mcp.app.get("/milestones")`): REST HTTP endpoint exposing milestone history so the dashboard can poll it. Previously `get_milestones_history` was only available as an MCP tool.

---

## [1.0.0] — 2026-02-28

### 🚀 Initial Release

#### Backend (`backend/server.py`)
- FastMCP 2.14.5 server with SSE transport on port **10857**.
- MCP Tools:
  - `search_federated(query, domain)` — fan-out search to Calibre + Plex subservers.
  - `glom_on()` — auto-discover all active MCP servers in port range 10700–10900.
  - `universal_milestone(title, description, type)` — persistent milestone logging to `backend/state/milestones.json`.
  - `get_milestones_history()` — retrieve full milestone log.
  - `get_fleet_telemetry()` — real-time psutil metrics + node count.
  - `federated_search(query)` — cross-node structured search.
- REST Endpoints:
  - `GET /glom_on` — fleet discovery.
  - `GET /telemetry` — CPU, memory, uptime, milestone count.
  - `GET /library` — federated media search (Calibre + Plex fan-out, demo fallback).
  - `POST /chat` — command dispatch with fleet search.
  - `POST /launch` — detached-process launch via registered `start.ps1` scripts.
- App launch registry (`APP_LAUNCH_REGISTRY`) cross-referenced with `apps-catalog.ts`.

#### Frontend (`frontend/`)
- Next.js 16 + Tailwind CSS dashboard on port **10720**.
- Pages: `/` (Dashboard), `/fleet`, `/tools`.
- Glassmorphism design system with `glass-card`, `btn-primary`, CSS custom properties.
- Sidebar navigation with real-time status indicator.
- Dynamic font (Geist) via `next/font`.

#### DevOps
- `frontend/start.ps1` + `frontend/start.bat` for one-click launch.
- Next.js 16.1.6 (Turbopack) — clean production build verified.
- `glama.json` manifest for Glama.ai marketplace registration.
- `.pre-commit-config.yaml` for Ruff linting gate.

---

**Legend:**
- **Added** — new features
- **Changed** — changes to existing functionality
- **Fixed** — bug fixes
- **Removed** — removed features
- **Security** — security patches
