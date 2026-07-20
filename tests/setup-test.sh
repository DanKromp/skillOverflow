#!/usr/bin/env bash
# setup-test.sh — integration test for setup.sh against a throwaway HOME.
#
# Verifies the installer's most critical, hardest-to-reverse behaviour:
#   - fresh install creates the right number of valid symlinks for every tool
#   - --update preserves a developer's own instructions and never duplicates
#     the managed block (the data-loss bug this guards against)
#   - --status runs cleanly
#   - --uninstall removes our symlinks and managed block but keeps user content
#
# Run locally:  bash tests/setup-test.sh
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="$(mktemp -d)"
trap 'rm -rf "$TEST_HOME"' EXIT

pass=0; fail=0
check() {
  if eval "$2"; then echo "  ✓ $1"; pass=$((pass+1))
  else echo "  ✗ $1"; fail=$((fail+1)); fi
}

echo "Running setup.sh integration test in: $TEST_HOME"
echo ""

EXPECTED=$(find "$REPO_DIR/skills" -name SKILL.md | wc -l | tr -d ' ')
echo "Expected skill count: $EXPECTED"
echo ""

# 1. Fresh install for all tools ----------------------------------------------
echo "1. Fresh install (--all)"
HOME="$TEST_HOME" bash "$REPO_DIR/setup.sh" --all >/dev/null 2>&1
for d in .claude/skills .copilot/skills .config/opencode/skills .agents/skills; do
  n=$(find "$TEST_HOME/$d" -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' ')
  check "$d has $EXPECTED symlinks" "[ \"$n\" -eq \"$EXPECTED\" ]"
  broken=0
  for l in "$TEST_HOME/$d"/*; do
    [ -L "$l" ] || continue
    test -d "$(readlink "$l")" 2>/dev/null || broken=$((broken+1))
  done
  check "$d has no broken symlinks" "[ \"$broken\" -eq 0 ]"
done

# 2. Inject the developer's own instructions ABOVE our managed block ----------
echo ""
echo "2. Update preserves user content + no duplication"
INSTR="$TEST_HOME/.claude/CLAUDE.md"
printf '%s\n\n' "# MY OWN RULES" "Keep this line." | cat - "$INSTR" > "$INSTR.new"
mv "$INSTR.new" "$INSTR"

HOME="$TEST_HOME" bash "$REPO_DIR/setup.sh" --update >/dev/null 2>&1
HOME="$TEST_HOME" bash "$REPO_DIR/setup.sh" --update >/dev/null 2>&1
check "user content preserved across 2 updates" "grep -q 'Keep this line.' '$INSTR'"
blocks=$(grep -c 'SkillOverflow start' "$INSTR")
check "exactly one managed block after 2 updates" "[ \"$blocks\" -eq 1 ]"

# 3. Status runs cleanly ------------------------------------------------------
echo ""
echo "3. Status command"
check "--status exits 0" "HOME='$TEST_HOME' bash '$REPO_DIR/setup.sh' --status >/dev/null 2>&1"

# 4. Uninstall cleans up but keeps the developer's content --------------------
echo ""
echo "4. Uninstall"
HOME="$TEST_HOME" bash "$REPO_DIR/setup.sh" --uninstall >/dev/null 2>&1
remaining=$(find "$TEST_HOME/.claude/skills" "$TEST_HOME/.copilot/skills" \
  "$TEST_HOME/.config/opencode/skills" "$TEST_HOME/.agents/skills" \
  -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' ')
check "all symlinks removed after uninstall" "[ \"$remaining\" -eq 0 ]"
check "user content survives uninstall" "grep -q 'Keep this line.' '$INSTR'"
check "managed block removed on uninstall" "! grep -q 'SkillOverflow start' '$INSTR'"

# 5. Category selection --------------------------------------------------------
echo ""
echo "5. Category selection"
CAP_N=$(grep -l "^  category: *cap *$" "$REPO_DIR"/skills/*/SKILL.md | wc -l | tr -d ' ')
UI5_N=$(grep -l "^  category: *ui5 *$" "$REPO_DIR"/skills/*/SKILL.md | wc -l | tr -d ' ')
CAT_HOME="$(mktemp -d)"
trap 'rm -rf "$TEST_HOME" "$CAT_HOME"' EXIT

HOME="$CAT_HOME" bash "$REPO_DIR/setup.sh" --claude --categories=cap,ui5 >/dev/null 2>&1
n=$(find "$CAT_HOME/.claude/skills" -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' ')
check "cap,ui5 install links only those folders ($((CAP_N+UI5_N)))" "[ \"$n\" -eq \"$((CAP_N+UI5_N))\" ]"
check "cap folder installed" "[ -L '$CAT_HOME/.claude/skills/cds-modeling' ]"
check "ui5 folder installed" "[ -L '$CAT_HOME/.claude/skills/ui5-i18n' ]"
check "unselected folder not installed" "[ ! -e '$CAT_HOME/.claude/skills/integration-suite' ]"

# Narrowing to cap prunes ui5
HOME="$CAT_HOME" bash "$REPO_DIR/setup.sh" --claude --categories=cap >/dev/null 2>&1
n=$(find "$CAT_HOME/.claude/skills" -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' ')
check "narrowing to cap prunes ui5 ($CAP_N)" "[ \"$n\" -eq \"$CAP_N\" ]"
check "ui5 symlink pruned" "[ ! -e '$CAT_HOME/.claude/skills/ui5-i18n' ]"

# Update preserves the cap-only scope
HOME="$CAT_HOME" bash "$REPO_DIR/setup.sh" --update >/dev/null 2>&1
n=$(find "$CAT_HOME/.claude/skills" -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' ')
check "update preserves cap-only scope ($CAP_N)" "[ \"$n\" -eq \"$CAP_N\" ]"

echo ""
echo "============================================"
echo "setup-test: $pass passed | $fail failed"
echo "============================================"
[ "$fail" -eq 0 ]
