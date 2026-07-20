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

## [1.0.0] — 2026-06-30

Initial release. A library of AI agent skills for SAP development — markdown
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
- `tests/smoke-test.sh`, `tests/skillOverflow-evals.json` (41 evals),
  `tests/skill-test-checklist.html`
- `tests/setup-test.sh` — installer integration test (install / update / status / uninstall /
  category selection), also run in CI alongside README badge-count verification
- All 41 skills carry `version:`, `keywords:`, and `related:` frontmatter
- `README.md`, `CONTRIBUTING.md`
