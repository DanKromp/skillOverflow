# Changelog

All notable changes to SkillOverflow are documented here.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
Versions follow [Semantic Versioning](https://semver.org/): `MAJOR.MINOR.PATCH`

- **MAJOR** — breaking change (renamed folder, removed category, changed skill name)
- **MINOR** — new skill added or significant content update
- **PATCH** — correction, small update, or documentation fix

---

## [Unreleased]

<!-- Add further changes here when contributing. The maintainer moves this to a versioned section on release. -->

---

## [1.1.0] — 2026-08-28

### Updated — 12 skills aligned to CAP 10.1 / CAP Java 5.1 (August 2026)

All changes based on official SAP documentation: [cap.cloud.sap/docs/releases](https://cap.cloud.sap/docs/releases)

#### `cap/cap-plugins` (v1.0.0 → v1.1.0)
- Fixed `@cap-js/ai` description — removed incorrect "MCP protocol exposure" claim
- Added `@cap-js/change-tracking` v2 warning — database triggers, 50× perf gain, breaking schema migration required
- Added `@cap-js/mcp` plugin — MCP protocol adapter that exposes CAP services to AI agents
- Added `@cap-js/print` — print service integration with SAP Print Service
- Added `@cap-js/sdm` — SAP Document Management Service for attachment storage
- Added `@cap-js/event-broker` — SAP Cloud Application Event Hub consumer

#### `cap/cap-mcp-server` (v1.0.0 → v1.1.0)
- Added comparison table: `@sap/cds-mcp` (dev tool) vs. `@cap-js/mcp` (protocol adapter)

#### `cap/cap-llm-plugin` (v1.0.0 → v1.1.0)
- Fixed primary reference URL (`/docs/guides/ai/` returns 404 in CDS 10)
- Added `@cap-js/ai` built-in plugin section (field recommendations, AI Core Calesi integration)
- Added note: `Vector` type now supported on H2, SQLite, and PostgreSQL for local development

#### `cap/observability-telemetry` (v1.0.0 → v1.1.0)
- Added `@cap-js/telemetry` v2 note — OpenTelemetry SDK 2.0, adds undici HTTP instrumentation

#### `cap/cap-java` (v1.0.0 → v1.1.0)
- Added OpenRewrite recipe for automated Java 4 → 5 migration
- Added Built-in OData processing section (Apache Olingo removed in CAP Java 5)
- Added Harmonized Search section (HANA search syntax default, fuzzy search on by default)
- Added `generateClasses` CDS Maven Plugin parameter (up to 10× faster typed data access)

#### `cap/cds10-migration` (v1.0.0 → v1.1.0)
- Added Node.js v26 row to version table (already tested/usable in dev)
- Fixed Spring Boot requirement: 4.1 is now **minimum**, not just "recommended"
- Added OpenRewrite recipe for automated Java migration
- Added "Going Native" section — `axios`, `better-sqlite3`, `generic-pool` replaced by built-in equivalents as defaults

#### `cap/testing` (v1.0.0 → v1.1.0)
- Added note: new CAP projects are ESM-based by default (`"type": "module"`) in CDS 10+

#### `cap/status-transitions` (v1.0.0 → v1.1.0)
- Fixed broken reference URL: `guides/state-based-workflows` → `guides/services/status-flows`
- Added CAP Java Maven dependency (`cds-feature-flow`)
- Added current limitations (actions disabled in draft state; CRUD/DRAFT can't be restricted)

#### `cap/fiori-draft` (v1.0.0 → v1.1.0)
- Added `cds.fiori.draft_new_action: true` config option (plain `POST` creates active entities; `draftNew` action for draft creation)

#### `cap/cds-modeling` (v1.0.0 → v1.1.0)
- Added `@assert` declarative constraints section (GA since CAP April 2026 / cds 9.9)

#### `cap/remote-services` (v1.0.0 → v1.1.0)
- Added `cds export` GA section — publish lossless CDS API packages instead of EDMX

#### `hana/hana-cloud-native` (v1.0.0 → v1.1.0)
- Added `VECTOR_EMBEDDING` native SQL function with usage example

---

## [1.0.0] — 2026-06-30

Initial release. Company-wide AI agent skills library for SAP development — markdown
instruction files that AI coding agents (Claude Code, GitHub Copilot, OpenCode) load
automatically when working on relevant tasks.

### Skills — 41 across 8 categories

- **cap/** — `cds-modeling`, `service-handlers`, `security-auth`, `btp-deployment`, `ci-cd`,
  `fiori-draft`, `cap-llm-plugin`, `code-review`, `error-handling`, `testing`, `messaging`,
  `multitenancy`, `remote-services`, `performance`, `localization`, `cap-plugins`,
  `cap-mcp-server`, `observability-telemetry`, `cds9-migration`, `cds10-migration`,
  `status-transitions`, `cap-java`
- **fiori/** — `fiori-elements-floorplans`, `fiori-annotations`, `fiori-flexible-programming`,
  `fiori-navigation`, `fiori-tools`
- **btp/** — `btp-service-bindings`, `btp-destinations`, `btp-workzone`
- **ui5/** — `ui5-data-binding`, `ui5-custom-controls`, `ui5-i18n`, `ui5-testing`
- **abap/** — `abap-rap` (managed/unmanaged BOs, BDEF, draft, validations, determinations, actions)
- **integration/** — `integration-suite` (Cloud Integration iFlows, adapters, content modifier,
  message mapping, Groovy scripts, externalized parameters, security material, exception
  subprocess, MPL monitoring)
- **hana/** — `hana-cloud-native` (HDI containers, `.hdbtable`, calculation views, SQLScript
  procedures, `.hdbrole`/`.hdbgrants`, `.hdbsynonym`, Vector Engine, and how native artifacts
  relate to CAP)
- **meta/** — `skill-creator`, `skill-contributor`, `skill-reviewer`, `skill-deprecator`

### Specialized agents

- `cds-modeling/agents/cds-modeler.md` — CDS model design and review
- `security-auth/agents/security-reviewer.md` — full authorization audit
- `service-handlers/agents/handler-reviewer.md` — handler code review

### Slash commands

- `commands/cap-review.md` — `/cap-review`
- `commands/cap-security.md` — `/cap-security`
- `commands/cap-model.md` — `/cap-model`

### Installation

- `setup.sh` — global install into `~/` (Claude → `~/.claude/skills/`, Copilot → `~/.copilot/skills/`,
  OpenCode → `~/.config/opencode/skills/`, agents → `~/.agents/skills/`). Customer and project repos stay clean.
- Interactive tool selection with flags: `--claude`, `--copilot`, `--opencode`, `--agents`,
  `--all`, `--update`, `--uninstall`
- Category (folder) selection: interactive picker (shown after the tool picker) plus the
  `--categories=<list>` flag (e.g. `--categories=cap,fiori,ui5,btp`) to install only the skill
  folders you need — narrowing prunes deselected folders and `--update` preserves your choice
- Informational commands: `--status` (install health + broken-symlink check + staleness nudge),
  `--list` (catalog of all skills by category), `--version`, `--help`
- Per-tool instruction files installed and kept up to date via marker-delimited blocks
  (`<!-- SkillOverflow start/end -->`) that never overwrite a developer's own instructions
- Auto-detects WSL and updates global VS Code user settings

### Instruction files

- `instructions/CLAUDE.md`, `instructions/copilot-instructions.md`, `instructions/AGENTS.md`
  — loaded every session so skills are always consulted

### Repository quality & governance

- `LICENSE` — MIT License, Copyright 2026 Daniel Krompaß
- `SECURITY.md` — vulnerability reporting policy, supported versions, zero-dependencies note
- `.github/CODEOWNERS`, `.github/PULL_REQUEST_TEMPLATE.md`
- `.github/workflows/validate-skills.yml` — validates SKILL.md presence, frontmatter, SAP doc references
- `.githooks/pre-commit` — runs the smoke test and checks for backup files and credentials
- `docs/skill-map.md`, `commands/README.md`
- `tests/smoke-test.sh`, `tests/SkillOverflow-evals.json` (41 evals),
  `tests/skill-test-checklist.html`
- `tests/setup-test.sh` — installer integration test (install / update / status / uninstall /
  category selection), also run in CI alongside README badge-count verification
- All 41 skills carry `version:`, `keywords:`, and `related:` frontmatter
- `README.md`, `CONTRIBUTING.md`
