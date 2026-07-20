# Testing SkillOverflow

Three tools for verifying skills work correctly.

---

## 1. smoke-test.sh — structural check (30 seconds)

Verifies every skill file exists, has valid frontmatter, is properly linked into agent
discovery directories, and references official SAP documentation. Run this before opening a PR.

```bash
# From your SkillOverflow folder
cd ~/skillOverflow
bash tests/smoke-test.sh ~/skillOverflow
```

The smoke test also verifies instruction files exist in `~/` for each installed tool.

All critical checks must pass. Warnings are OK but worth fixing.

---

## 2. skill-test-checklist.html — manual quality testing

Open in any browser — no server needed (or use Live Server extension in VS Code).

For each of the 40 skills it gives you:
- A realistic test prompt to paste into Copilot Agent or Claude Code
- A checklist of assertions to tick off in the output
- A pass rate tracker saved in your browser

**How to use:**
1. Open `skill-test-checklist.html` in your browser
2. Click a skill to expand it
3. Copy the prompt → paste into your agent (make sure Agent mode is active)
4. Check each assertion against the output
5. Results are saved automatically

**When to run:**
- When you add or change a skill — run that skill's prompts
- When CAP or UI5 upgrades — run the full suite to catch regressions
- When a new model ships — re-run everything, remove what the model now knows natively

---

## 3. skillOverflow-evals.json — structured test cases

Machine-readable test cases for all 40 skills. Each entry has:
- `prompt` — unbiased test prompt (written as a developer would naturally ask)
- `assertions` — what the output must contain

**Critical rule**: eval prompts must NOT mirror the skill wording — see `CONTRIBUTING.md`.

Use this file to build automated grading, feed it to a grading agent, or as a reference when writing new skills.

---

## Adding tests for a new skill

When you create a new skill, add a test case to `skillOverflow-evals.json` and a matching
entry in `skill-test-checklist.html`. The `skill-contributor` meta skill automates this — or follow the manual steps below.

```json
{
  "id": 37,
  "skill": "your-new-skill",
  "name": "descriptive test name",
  "prompt": "A realistic prompt a developer would naturally type — NOT mirroring skill wording",
  "assertions": [
    "Specific, observable thing the output must do",
    "Another concrete assertion"
  ]
}
```

Don't forget to also:
- Update `README.md` skills table
- Update `CHANGELOG.md` under `[Unreleased]`
- The PR template (`.github/PULL_REQUEST_TEMPLATE.md`) will remind you of all checklist items when you open the PR on GitHub

## Session learnings → new evals

When a real working session reveals a mistake the agent made → fix the skill → add a regression
eval that would have caught it. Every eval should trace back to a real mistake in a real project.

## Re-running after model updates

When a new model ships, open `skill-test-checklist.html` and re-run the full suite.
If a skill now passes 100% without changes, the model learned those patterns natively —
simplify or remove that skill. Skills should get **smaller** as models improve.
