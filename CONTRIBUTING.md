# Contributing to SkillOverflow

## Who can contribute

Anyone. Skills improve when the developers who use them every day notice gaps and fix them. If the agent gives you a wrong pattern, open a PR — don't just live with it.

## The fastest way to create or update a skill

Use the `skill-contributor` meta skill — it automates every step for you. Ask your agent in any project where SkillOverflow is set up:

```
The agent keeps producing [bad pattern]. Help me create a skill to fix it permanently.
```

or

```
I want to add a new skill for [topic]. Walk me through it.
```

The skill-contributor handles: creating the SKILL.md, updating the README table, adding the eval, updating the checklist, running the smoke test, and drafting the PR description. The only manual work is the review.

Use `skill-creator` if you want to understand the *why* behind skills and the full lifecycle philosophy first. Read on for the manual process if you prefer to do it yourself.

---

## When to add a new skill

- The agent consistently produces a pattern you'd rather it not use
- A new SAP feature shipped and the agent doesn't know about it yet
- You have a project-specific convention that isn't covered yet

## When to update an existing skill

- A new version of CAP, UI5, or Fiori tools changes or deprecates a pattern
- A real working session revealed a mistake the agent kept making
- A code review keeps catching the same issue the agent produces
- You find a common mistake to add to the "avoid" section

**Always check first — update before creating:**

```bash
bash ~/skillOverflow/setup.sh --list
```

Updating an existing skill is almost always better than adding a new one. Fewer skills = less context overhead for the agent.

---

## Skill file structure

Skills live flat, one level deep, under `skills/<skill-slug>/` — this exact layout is
required by the SAP AI Skills Library (skills.cloud.sap) for discovery:

```
skills/
├── my-cap-skill/
│   └── SKILL.md       ← required
├── my-fiori-skill/
│   └── SKILL.md
├── my-btp-skill/
│   └── SKILL.md
└── my-meta-skill/
    └── SKILL.md
```

The category is declared in the `metadata.category` field of `SKILL.md` — not via folder
nesting:

```yaml
---
name: my-cap-skill
description: >
  Use when [specific trigger conditions]...
metadata:
  category: cap
  version: "1.0.0"
---
```

Use the right category:
- `cap` — SAP Cloud Application Programming Model
- `fiori` — SAP Fiori Elements, annotations, Fiori tools
- `btp` — SAP BTP services, Destinations, Build Work Zone
- `ui5` — SAPUI5 data binding, custom controls, i18n, testing
- `abap` — ABAP RESTful Application Programming Model (RAP)
- `integration` — SAP Integration Suite / Cloud Integration
- `hana` — SAP HANA Cloud native / HDI development
- `meta` — skills about authoring skills, tooling, workflow
- New category (e.g. `java`) — open a PR to discuss before adding

### Optional: Quick References

Skills may include a `references/` subfolder with quick-reference guides:

```
skills/my-cap-skill/
├── SKILL.md                    ← required
├── agents/
│   └── my-agent.md            ← optional, for specialized agents
└── references/                 ← optional, for quick-ref guides
    └── quick-reference.md     ← cheat sheet, copy-pasteable snippets
```

**When to add references:**
- The skill covers syntax or patterns developers copy-paste often
- A quick-reference cuts learning time significantly
- The reference is ~50-200 lines (longer content stays in SKILL.md)

**Examples:**
- `cds-modeling` — Entity/Association syntax, aspect patterns
- `security-auth` — @requires/@restrict quick patterns
- `btp-destinations` — OAuth configuration templates

**No references needed for:**
- Skills focused on high-level concepts (e.g., skill-creator, skill-reviewer)
- Skills where full content IS the reference (most meta skills)

### SKILL.md — two required parts

#### 1. YAML frontmatter

```yaml
---
name: my-skill-name
description: >
  Use when [specific trigger conditions]. Covers [what it teaches].
  Include the exact terms a developer would type: entity, UI.LineItem,
  @restrict, mta.yaml — whatever makes this skill match the right prompts.
---
```

The `description` is the most critical field. It's the only part the agent reads for every message. Make it specific — vague descriptions mean the skill never triggers. Too broad means it fires on unrelated tasks.

#### 2. Skill body

```markdown
# My Skill — SAP Best Practices

> **Primary reference**: https://[official SAP doc URL]

## Pattern name

[One sentence — why this matters in practice]

\`\`\`cds
// ✅ Correct — copy-pasteable, not pseudocode
entity Foo : cuid, managed { ... }
\`\`\`

## Common mistakes to avoid

- ❌ [Specific bad pattern] — [why it fails]
- ✅ [Correct replacement]
```

**Rules for the skill body:**
- Use real, copy-pasteable code examples
- Add an official SAP doc link at the top
- End with a "Common mistakes to avoid" section using ❌/✅
- Keep it under ~500 lines — focused beats comprehensive
- Be directive — write for an agent, not a human reader

---

## Writing evals

Every new or updated skill needs at least 1 eval added to `tests/skillOverflow-evals.json`.

**Critical rule: evals must NOT be biased toward the skill wording.**

If your eval prompt mirrors the skill instructions, it will always beat the no-skill baseline — even if the outputs are identical.

❌ Biased (mirrors skill wording):
```
Create an entity using the cuid aspect and managed aspect from @sap/cds/common
```

✅ Unbiased (how a developer would naturally type it):
```
Add a Suppliers entity with a name, country, and the ability to have many Contracts
```

Always run a baseline comparison — same prompt with and without the skill — before claiming it works.

---

## Capturing session learnings

At the end of any real working session, ask your agent:

```
Summarise this session: what patterns did you get right on the first try,
where did you have to correct yourself, what assumptions turned out wrong,
and what would you add to the skills to prevent those mistakes next time?
```

Encode the corrections into the relevant skill and open a PR. Include in the PR description:

```markdown
## Session learnings — [date]

**Project**: [brief description]
**Model**: [e.g. claude-sonnet-4, gpt-4o]

**What triggered this update:**
The agent consistently used X instead of Y when doing Z.

**What changed:**
Added "❌ X — because [reason]. Use Y instead." to the mistakes section.

**Eval added:**
Eval #[N] in tests/skillOverflow-evals.json
```

---

## PR process

> **GitHub will auto-fill the PR description** from `.github/PULL_REQUEST_TEMPLATE.md` — just open a PR and the checklist is already there. Fill it in before requesting review.

1. **Go to your skillOverflow folder**: `cd ~/skillOverflow`
2. **Branch** from `main`: `git checkout -b skill/your-skill-name`
3. **Create or edit** the skill under `skills/<skill-slug>/` and set `metadata.category` in its frontmatter
4. **Run the smoke test**: `bash ~/skillOverflow/tests/smoke-test.sh ~/skillOverflow`
5. **Test** with at least 1 prompt — run with and without the skill, compare output
6. **Add at least 1 eval** to `tests/skillOverflow-evals.json`
7. **Update `CHANGELOG.md`** — add your change under the next unreleased version
8. **Open a PR** — the template will guide you through the rest
9. **One approval** required before merge into `main`

## Review checklist (for reviewers)

> The full checklist is in `.github/PULL_REQUEST_TEMPLATE.md` and auto-fills on every PR.

- [ ] Skill lives flat under `skills/<skill-slug>/` with the correct `metadata.category` (`cap`, `fiori`, `btp`, `ui5`, `abap`, `integration`, `hana`, `meta`)
- [ ] `name` and `description` in frontmatter
- [ ] Description tested against 3 realistic prompts — specific enough, not too broad
- [ ] Official SAP doc reference at the top of the body
- [ ] Code examples are correct and copy-pasteable
- [ ] "Common mistakes to avoid" section with ❌/✅ pairs
- [ ] Under ~500 lines
- [ ] At least 1 unbiased eval added to `tests/skillOverflow-evals.json`
- [ ] Matching entry in `tests/skill-test-checklist.html`
- [ ] Baseline comparison done (with vs. without skill)
- [ ] Smoke test passes: `bash tests/smoke-test.sh .`
- [ ] `README.md` skills table updated
- [ ] `CHANGELOG.md` updated
- [ ] Session-learning PRs include the session summary

---

## Re-evaluating after model updates

When a new model version ships, re-run `tests/skill-test-checklist.html`. If the model now produces the correct output without a skill, that section can be simplified or removed. Skills should get **smaller** as models improve, not grow indefinitely.

---

## Deprecating a skill

Add a deprecation notice before deleting:

```markdown
> **Deprecated**: This pattern was removed in [version]. See `[replacement-skill]` instead.
```

Delete the skill folder once all users are confirmed on the new version.

---

## Adding a new category

If you want to add a new category (e.g. `java`, `security`) open a PR with:
- At least 1 skill tagged with `metadata.category: java` in its frontmatter
- The `README.md` skills table updated (summary row + per-category section)
- The smoke test updated with the new skill names
- A `CATEGORY_DESC` label added in `setup.sh` so the category picker shows a friendly name

---

## Installing SkillOverflow

Skills install **globally** — once per developer machine, not per project.
Project repos stay completely clean.

**Install:**

```bash
git clone https://github.com/DanKromp/skillOverflow.git ~/skillOverflow
bash ~/skillOverflow/setup.sh
```

**Update to latest skills and instruction files:**

```bash
cd ~/skillOverflow && git pull && bash setup.sh --update
```

**Available flags:**

| Flag | Effect |
|---|---|
| `--claude` | Install for Claude Code → `~/.claude/skills/` |
| `--copilot` | Install for GitHub Copilot → `~/.copilot/skills/` |
| `--opencode` | Install for OpenCode → `~/.config/opencode/skills/` |
| `--agents` | Install for agents-spec tools → `~/.agents/skills/` |
| `--all` | Install for all tools |
| `--update` | Re-install for already configured tools |
| `--uninstall` | Remove all SkillOverflow symlinks |

---

## Keeping the CHANGELOG up to date

Every PR that adds or changes a skill must update `CHANGELOG.md`. Add your entry under an `## [Unreleased]` section at the top. When a version is tagged, the maintainer moves it to a numbered release section.

```markdown
## [Unreleased]

### Added
- `skills/my-new-skill` — brief description of what it covers

### Changed
- `skills/fiori-annotations` — updated Criticality pattern for UI5 1.136
```
