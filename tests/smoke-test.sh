#!/usr/bin/env bash
# smoke-test.sh — verifies SkillOverflow skills are present, valid, and linked

set -euo pipefail
PROJECT="${1:-.}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILLS_SRC="$REPO_ROOT/skills"
PASS=0; FAIL=0; WARN=0
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'
ok()   { echo -e "  ${GREEN}✓${NC} $1"; ((PASS++)) || true; }
fail() { echo -e "  ${RED}✗${NC} $1"; ((FAIL++)) || true; }
warn() { echo -e "  ${YELLOW}⚠${NC} $1"; ((WARN++)) || true; }

# Extract a skill's metadata.category field (e.g. "cap", "fiori").
skill_category() {
  awk '/^  category:[ \t]*/ { sub(/^  category:[ \t]*/, ""); print; exit }' "$1"
}

# Every skill lives flat under skills/<slug>/ and declares its category via
# the metadata.category field in SKILL.md.
EXPECTED_SKILLS=()
for d in "$SKILLS_SRC"/*/; do
  [ -d "$d" ] || continue
  [ -f "$d/SKILL.md" ] || continue
  EXPECTED_SKILLS+=("$(basename "$d")")
done

echo ""
echo "=== SkillOverflow smoke test ==="
echo "Skills  : $SKILLS_SRC"
echo "Project : $(cd "$PROJECT" && pwd)"
echo ""

echo "1. Category coverage (metadata.category tag present in ≥1 skill)"
for cat in cap fiori btp ui5 meta abap integration hana; do
  found=0
  for skill in "${EXPECTED_SKILLS[@]}"; do
    [ "$(skill_category "$SKILLS_SRC/$skill/SKILL.md")" = "$cat" ] && { found=1; break; }
  done
  if [ "$found" -eq 1 ]; then ok "category '$cat' has at least one skill"
  else fail "category '$cat' has no skills"; fi
done

echo ""
echo "2. SKILL.md present in every skill"
for skill in "${EXPECTED_SKILLS[@]}"; do
  f="$SKILLS_SRC/$skill/SKILL.md"
  if [ -f "$f" ]; then ok "$skill"
  else fail "$skill/SKILL.md MISSING"; fi
done

echo ""
echo "3. Frontmatter (name, description, metadata)"
for skill in "${EXPECTED_SKILLS[@]}"; do
  f="$SKILLS_SRC/$skill/SKILL.md"
  [ -f "$f" ] || continue
  n=$(grep -c "^name:" "$f" 2>/dev/null || echo 0)
  d=$(grep -c "^description:" "$f" 2>/dev/null || echo 0)
  m=$(grep -c "^metadata:" "$f" 2>/dev/null || echo 0)
  if [ "$n" -gt 0 ] && [ "$d" -gt 0 ] && [ "$m" -gt 0 ]; then
    ok "$skill"
  elif [ "$n" -gt 0 ] && [ "$d" -gt 0 ]; then
    warn "$skill — missing metadata block (add metadata.version/keywords/related)"
  else
    fail "$skill — missing name or description"
  fi
done

echo ""
echo "4. Agent discovery directories in ~/ (when installed)"
EXPECTED_COUNT=${#EXPECTED_SKILLS[@]}
for agent_dir in "$HOME/.claude/skills" "$HOME/.copilot/skills" "$HOME/.config/opencode/skills" "$HOME/.agents/skills"; do
  full="$agent_dir"
  if [ -d "$full" ]; then
    count=$(ls "$full" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$count" -ge "$EXPECTED_COUNT" ]; then ok "$full ($count skills)"
    else warn "$full only $count/$EXPECTED_COUNT skills — run: bash ~/skillOverflow/setup.sh --update"; fi
  else
    warn "$full not found — run: bash ~/skillOverflow/setup.sh to install globally"
  fi
done

echo ""
echo "5. SAP documentation references"
for skill in "${EXPECTED_SKILLS[@]}"; do
  f="$SKILLS_SRC/$skill/SKILL.md"
  [ -f "$f" ] || continue
  if grep -qE "cap\.cloud\.sap|ui5\.sap\.com|help\.sap\.com|sap\.github\.io" "$f" 2>/dev/null; then ok "$skill"
  else warn "$skill — no official SAP doc reference"; fi
done

echo ""
echo "6. Anti-pattern guidance"
for skill in "${EXPECTED_SKILLS[@]}"; do
  f="$SKILLS_SRC/$skill/SKILL.md"
  [ -f "$f" ] || continue
  if grep -qiE "avoid|❌|mistake|Bad|anti-pattern|do not|never" "$f" 2>/dev/null; then ok "$skill"
  else warn "$skill — no anti-pattern section"; fi
done

echo ""
echo "7. Instruction files in ~/  (guarantee skills are always consulted)"
declare -A CHECK_INSTRS=(
  [claude]="$HOME/.claude/CLAUDE.md"
  [copilot]="$HOME/.copilot/copilot-instructions.md"
  [opencode]="$HOME/.config/opencode/AGENTS.md"
  [agents]="$HOME/.agents/AGENTS.md"
)
for tool in claude copilot opencode agents; do
  instr="${CHECK_INSTRS[$tool]}"
  agent_dir_key=""
  case $tool in
    claude)   agent_dir_key="$HOME/.claude/skills" ;;
    copilot)  agent_dir_key="$HOME/.copilot/skills" ;;
    opencode) agent_dir_key="$HOME/.config/opencode/skills" ;;
    agents)   agent_dir_key="$HOME/.agents/skills" ;;
  esac
  # Only check if the tool is actually installed
  if [ -d "$agent_dir_key" ] && [ "$(ls "$agent_dir_key" 2>/dev/null | wc -l)" -gt 0 ]; then
    if [ -f "$instr" ] && grep -q "SkillOverflow" "$instr" 2>/dev/null; then
      ok "$tool → $instr"
    else
      warn "$tool → $instr not found — run: bash ~/skillOverflow/setup.sh --update"
    fi
  fi
done

echo ""
echo "==================================="
total=$(find "$SKILLS_SRC" -name "SKILL.md" | wc -l | tr -d " ")
echo "Total skills: $total"
echo -e "Results: ${GREEN}$PASS passed${NC} | ${RED}$FAIL failed${NC} | ${YELLOW}$WARN warnings${NC}"
echo ""
if [ "$FAIL" -gt 0 ]; then echo "Fix failures above, then re-run."; exit 1
else echo "All critical checks passed!"; fi
