## What does this PR do?

<!-- One sentence: what skill is added/updated/removed and why -->

**Type:** <!-- New skill / Update existing skill / Deprecation / Fix / Docs -->
**Skill:** `skills/<skill-name>`
**Category (metadata.category):** <!-- cap / fiori / btp / ui5 / meta -->

---

## Why is this needed?

<!-- What agent behaviour triggered this? What was wrong or missing?
     Example: "The agent kept using @sap/cds-mtx instead of @sap/cds-mtxs"
     Example: "CAP April 2026 added Vitest support — testing skill needed updating" -->

## SAP documentation referenced

<!-- Link to the official SAP doc that grounds this skill.
     Accepted sources: cap.cloud.sap/docs, ui5.sap.com, help.sap.com, sap.github.io -->

- [ ] Primary reference added at top of SKILL.md: `<!-- URL here -->`

---

## Testing

- [ ] Smoke test passes: `bash ~/skillOverflow/tests/smoke-test.sh ~/skillOverflow`
- [ ] Tested with eval prompt **with** the skill active
- [ ] Tested with eval prompt **without** the skill active (baseline comparison)
- [ ] Output is meaningfully better with the skill than without

**Eval prompt used:**
```
<!-- paste the prompt you tested with -->
```

**Without skill:** <!-- brief description of what the agent produced -->

**With skill:** <!-- brief description of what improved -->

---

## Checklist

- [ ] Skill lives flat under `skills/<skill-name>/` with correct `metadata.category` (`cap`, `fiori`, `btp`, `ui5`, `abap`, `integration`, `hana`, `meta`)
- [ ] Skill name is kebab-case
- [ ] SKILL.md has `name` and `description` in frontmatter
- [ ] Description tested against 3 realistic prompts — specific, not too broad
- [ ] Official SAP doc reference at top of skill body
- [ ] All code examples are correct and copy-pasteable (not pseudocode)
- [ ] "Common mistakes to avoid" section with ❌/✅ pairs present
- [ ] Skill is under ~500 lines
- [ ] At least 1 unbiased eval added to `tests/skillOverflow-evals.json`
- [ ] Matching entry added to `tests/skill-test-checklist.html`
- [ ] `README.md` skills table updated
- [ ] `CHANGELOG.md` updated under the next version

---

## Session learnings (if applicable)

<!-- If this PR was triggered by a real working session, describe what the agent got wrong -->

**Project context:** <!-- brief, no client names -->
**Model used:** <!-- e.g. claude-sonnet-4, gpt-4o -->
**What the agent got wrong:**
**What the skill now prevents:**
