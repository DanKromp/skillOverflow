#!/usr/bin/env bash
# setup.sh — install SkillOverflow skills globally into your user home
#
# Usage:
#   bash setup.sh                    → interactive tool selection
#   bash setup.sh --all              → install for all tools
#   bash setup.sh --claude           → Claude Code only
#   bash setup.sh --copilot          → GitHub Copilot only
#   bash setup.sh --opencode         → OpenCode only
#   bash setup.sh --claude --copilot → multiple tools
#   bash setup.sh --categories=cap,fiori,ui5 → only skills tagged with these categories
#   bash setup.sh --update           → update existing installation
#   bash setup.sh --uninstall        → remove all SkillOverflow symlinks
#   bash setup.sh --status           → show what is installed and whether it is healthy
#   bash setup.sh --list             → list all available skills by category
#   bash setup.sh --version          → print the SkillOverflow version
#   bash setup.sh --help             → show usage

set -euo pipefail

# Require bash 4+ — this script uses associative arrays (declare -A).
# macOS ships bash 3.2 by default, so fail early with a clear message.
if [ "${BASH_VERSINFO:-0}" -lt 4 ]; then
  echo "Error: SkillOverflow setup requires bash 4 or newer (detected ${BASH_VERSION:-unknown})." >&2
  echo "  macOS ships bash 3.2 — install a newer bash and re-run:" >&2
  echo "    brew install bash && bash setup.sh" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$SCRIPT_DIR/skills"
HOME_DIR="$HOME"
VERSION="1.0.0"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

ok()    { echo -e "  ${GREEN}✓${NC} $1"; }
warn()  { echo -e "  ${YELLOW}⚠${NC} $1"; }
info()  { echo -e "  ${CYAN}→${NC} $1"; }
header(){ echo -e "\n${BOLD}$1${NC}"; }

# True if a symlink target belongs to SkillOverflow. Matches against the actual
# skills source path (robust regardless of the clone directory's name or case —
# e.g. a repo checked out as "SkillOverflow" in CI). Falls back to a
# case-insensitive name match for links created by older installs elsewhere.
is_our_link() {
  local target="$1"
  [[ "$target" == *"$SKILLS_SRC"* ]] && return 0
  printf '%s' "$target" | grep -qi "SkillOverflow" && return 0
  return 1
}

# ── Tool definitions ──────────────────────────────────────────────────────────
declare -A TOOL_DIRS=(
  [claude]="$HOME_DIR/.claude/skills"
  [copilot]="$HOME_DIR/.copilot/skills"
  [opencode]="$HOME_DIR/.config/opencode/skills"
  [agents]="$HOME_DIR/.agents/skills"
)

declare -A TOOL_LABELS=(
  [claude]="Claude Code           → ~/.claude/skills/"
  [copilot]="GitHub Copilot        → ~/.copilot/skills/"
  [opencode]="OpenCode              → ~/.config/opencode/skills/"
  [agents]="Other agents-spec     → ~/.agents/skills/"
)

# ── Category definitions ──────────────────────────────────────────────────────
# Human-friendly descriptions for each skill category. Skills live flat under
# skills/<slug>/ (required by the AI Skills Library) and declare their category
# via the `metadata.category` field in SKILL.md — installing a category installs
# every skill tagged with it. Counts are computed from disk so this never drifts.
declare -A CATEGORY_DESC=(
  [cap]="CAP         — Cloud Application Programming Model"
  [fiori]="Fiori       — Fiori Elements & UI development"
  [btp]="BTP         — Business Technology Platform services"
  [ui5]="UI5         — SAPUI5 controls, binding, testing"
  [abap]="ABAP        — RESTful Application Programming Model"
  [integration]="Integration — SAP Integration Suite / Cloud Integration"
  [hana]="HANA        — HANA Cloud native / HDI development"
  [meta]="Meta        — skill authoring, review, deprecation"
)

# ── Instruction file definitions ─────────────────────────────────────────────
# These files are read automatically by each AI tool every session —
# they guarantee the agent knows skills exist and applies critical rules
# even when skill description matching fails.
declare -A INSTRUCTION_FILES=(
  [claude]="$HOME_DIR/.claude/CLAUDE.md"
  [copilot]="$HOME_DIR/.copilot/copilot-instructions.md"
  [opencode]="$HOME_DIR/.config/opencode/AGENTS.md"
  [agents]="$HOME_DIR/.agents/AGENTS.md"
)

declare -A INSTRUCTION_TEMPLATES=(
  [claude]="$SCRIPT_DIR/instructions/CLAUDE.md"
  [copilot]="$SCRIPT_DIR/instructions/copilot-instructions.md"
  [opencode]="$SCRIPT_DIR/instructions/AGENTS.md"
  [agents]="$SCRIPT_DIR/instructions/AGENTS.md"
)

# ── Legacy locations (from older SkillOverflow versions) ─────────────────────
# Earlier releases installed Copilot skills to ~/.github/skills and OpenCode
# skills to ~/.opencode/skills (+ instructions to ~/.opencode/AGENTS.md). None
# of those paths are actually read by the tools, so they must be cleaned up on
# every install/update/uninstall — otherwise upgrading users keep stale skills.
LEGACY_SKILL_DIRS=(
  "$HOME_DIR/.github/skills"
  "$HOME_DIR/.opencode/skills"
)
LEGACY_INSTRUCTION_FILES=(
  "$HOME_DIR/.opencode/AGENTS.md"
)

# Remove only SkillOverflow-owned artifacts from legacy locations. Never touches
# a user's own symlinks, files, or instruction content.
clean_legacy_locations() {
  local removed_any=false dir link target removed instr tmp

  # 1. Remove our symlinks from legacy skill dirs; drop the dir only if empty.
  for dir in "${LEGACY_SKILL_DIRS[@]}"; do
    [ -d "$dir" ] || continue
    removed=0
    for link in "$dir"/*; do
      [ -L "$link" ] || continue
      target="$(readlink "$link")"
      is_our_link "$target" || continue
      rm -f "$link"
      ((removed++)) || true
    done
    if [ "$removed" -gt 0 ]; then
      warn "Removed $removed stale symlinks from legacy path: $dir"
      removed_any=true
    fi
    rmdir "$dir" 2>/dev/null && info "Removed empty legacy dir: $dir" || true
  done

  # 2. Strip our managed block from legacy instruction files (keep user content).
  for instr in "${LEGACY_INSTRUCTION_FILES[@]}"; do
    [ -f "$instr" ] || continue
    grep -qF "<!-- SkillOverflow start -->" "$instr" || continue
    tmp="$(mktemp)"
    awk -v s="<!-- SkillOverflow start -->" -v e="<!-- SkillOverflow end -->" '
      $0==s {skip=1; next} $0==e {skip=0; next} !skip {print}
    ' "$instr" \
      | awk 'NF {p=NR} {a[NR]=$0} END {for (i=1;i<=p;i++) print a[i]}' > "$tmp"
    if [ -s "$tmp" ]; then
      mv "$tmp" "$instr"
      warn "Removed SkillOverflow block from legacy file: $instr"
    else
      rm -f "$tmp" "$instr"
      warn "Removed legacy instruction file: $instr"
    fi
    removed_any=true
  done

  $removed_any && ok "Legacy locations cleaned up" || true
}

# ── Informational commands (--help / --version / --list / --status) ──────────
usage() {
  cat <<EOF
SkillOverflow v${VERSION} — install SAP best-practice skills globally into your home folder.

Usage:
  bash setup.sh [options]

Tool selection (non-interactive):
  --all            Install for all tools (Claude, Copilot, OpenCode, agents)
  --claude         Claude Code only        (~/.claude/skills/)
  --copilot        GitHub Copilot only      (~/.copilot/skills/)
  --opencode       OpenCode only            (~/.config/opencode/skills/)
  --agents         Other agents-spec tools  (~/.agents/skills/)
                   Combine flags, e.g.  --claude --copilot

Category selection:
  --categories=<list>   Install only skills tagged with these categories (comma-separated),
                        e.g.  --categories=cap,fiori,ui5,btp
                        Valid: cap, fiori, btp, ui5, abap, integration, hana, meta
                        Omit to install all categories (interactive picker when run
                        without tool flags).

Maintenance:
  --update         Update an existing installation (re-uses detected tools)
  --uninstall      Remove all SkillOverflow symlinks and managed blocks
  --status         Show what is installed and whether symlinks are healthy
  --list           List all available skills by category
  --version, -v    Print the SkillOverflow version
  --help,    -h    Show this help

With no options, an interactive tool picker is shown.
EOF
}

# Extract the first line of a skill's frontmatter description.
skill_desc() {
  awk '
    /^description:/ {
      sub(/^description:[ \t]*>?[ \t]*/, "")
      if (length($0)) { print; exit }
      indesc=1; next
    }
    indesc && /^[ \t]+/ { sub(/^[ \t]+/, ""); print; exit }
    indesc && /^[^ \t]/ { exit }
  ' "$1"
}

# Extract a skill's metadata.category field (e.g. "cap", "fiori").
skill_category() {
  awk '/^  category:[ \t]*/ { sub(/^  category:[ \t]*/, ""); print; exit }' "$1"
}

list_skills() {
  echo -e "${BOLD}SkillOverflow v${VERSION} — available skills${NC}\n"
  discover_categories
  local total=0 cat skill_dir name desc skill_cat
  for cat in "${DISK_CATEGORIES[@]}"; do
    echo -e "${BOLD}${CYAN}${cat}/${NC}"
    for skill_dir in "$SKILLS_SRC"/*/; do
      [ -d "$skill_dir" ] || continue
      [ -f "$skill_dir/SKILL.md" ] || continue
      skill_cat=$(skill_category "$skill_dir/SKILL.md")
      [ "$skill_cat" = "$cat" ] || continue
      name=$(basename "$skill_dir")
      desc=$(skill_desc "$skill_dir/SKILL.md" | cut -c1-68)
      printf "  ${GREEN}%-28s${NC} %s\n" "$name" "$desc"
      ((total++)) || true
    done
    echo ""
  done
  echo -e "${BOLD}Total: ${total} skills${NC}"
}

print_status() {
  echo -e "\n${BOLD}SkillOverflow status${NC}  (v${VERSION})\n"
  echo -e "  Skills source : $SKILLS_SRC"
  # Passive staleness nudge — never blocks, never fetches.
  if git -C "$SCRIPT_DIR" rev-parse --git-dir >/dev/null 2>&1; then
    local behind
    behind=$(git -C "$SCRIPT_DIR" rev-list --count HEAD..@{u} 2>/dev/null || echo "")
    if [ -n "$behind" ] && [ "$behind" -gt 0 ] 2>/dev/null; then
      warn "$behind new upstream commit(s) — run: cd $SCRIPT_DIR && git pull && bash setup.sh --update"
    fi
  fi
  echo ""
  local any=false
  for tool in claude copilot opencode agents; do
    local dir="${TOOL_DIRS[$tool]}"
    local instr="${INSTRUCTION_FILES[$tool]}"
    if [ -d "$dir" ] && find "$dir" -maxdepth 1 -type l 2>/dev/null | grep -q .; then
      any=true
      local links broken=0
      links=$(find "$dir" -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' ')
      for link in "$dir"/*; do
        [ -L "$link" ] || continue
        test -d "$(readlink "$link")" 2>/dev/null || ((broken++)) || true
      done
      if [ "$broken" -eq 0 ]; then
        ok "$tool — $links skills linked, all valid → $dir"
      else
        warn "$tool — $links linked, $broken BROKEN → $dir  (run: bash setup.sh --update)"
      fi
      if [ -f "$instr" ] && grep -qF "<!-- SkillOverflow start -->" "$instr" 2>/dev/null; then
        info "instruction block present: $instr"
      else
        warn "instruction block missing: $instr"
      fi
    fi
  done
  $any || warn "No SkillOverflow installation detected. Run: bash setup.sh"
  echo ""
}

# ── Category helpers ──────────────────────────────────────────────────────────
# Discover the categories that actually exist on disk, derived from each
# skill's metadata.category field (sorted for stable display order).
discover_categories() {
  local skill_dir skill_cat
  declare -A _seen=()
  for skill_dir in "$SKILLS_SRC"/*/; do
    [ -d "$skill_dir" ] || continue
    [ -f "$skill_dir/SKILL.md" ] || continue
    skill_cat=$(skill_category "$skill_dir/SKILL.md")
    [ -n "$skill_cat" ] && _seen[$skill_cat]=1
  done
  DISK_CATEGORIES=()
  while IFS= read -r skill_cat; do
    [ -n "$skill_cat" ] && DISK_CATEGORIES+=("$skill_cat")
  done < <(printf '%s\n' "${!_seen[@]}" | sort)
}

# Interactive arrow-key picker for skill categories. Populates SELECTED_CATEGORIES.
pick_categories() {
  declare -A CATSEL
  local c cursor=0 key rest lines
  for c in "${DISK_CATEGORIES[@]}"; do CATSEL[$c]=true; done

  echo -e "${BOLD}Which skill categories do you want?${NC}"
  echo -e "  All selected by default — deselect any you don't need\n"

  _draw_cats() {
    local i=0 c checked desc
    for c in "${DISK_CATEGORIES[@]}"; do
      checked="[ ]"; [[ "${CATSEL[$c]:-false}" == "true" ]] && checked="[x]"
      desc="${CATEGORY_DESC[$c]:-$c}"
      if [ $i -eq $cursor ]; then
        echo -e "  ${CYAN}▶ $checked ${desc}${NC}"
      else
        echo -e "    $checked ${desc}"
      fi
      ((i++)) || true
    done
    echo ""
    echo -e "  ${CYAN}↑↓${NC} move  ${CYAN}space${NC} toggle  ${CYAN}enter${NC} confirm  ${CYAN}a${NC} all  ${CYAN}n${NC} none"
  }

  _draw_cats
  lines=$(( ${#DISK_CATEGORIES[@]} + 2 ))
  while true; do
    IFS= read -r -s -n1 key 2>/dev/null || true
    if [[ "$key" == $'\x1b' ]]; then
      read -r -s -n2 rest 2>/dev/null || true
      key="${key}${rest}"
    fi
    case "$key" in
      $'\x1b[A'|k) [ $cursor -gt 0 ] && ((cursor--)) || true ;;
      $'\x1b[B'|j) [ $cursor -lt $((${#DISK_CATEGORIES[@]}-1)) ] && ((cursor++)) || true ;;
      ' ') c="${DISK_CATEGORIES[$cursor]}"
           [[ "${CATSEL[$c]:-false}" == "true" ]] && CATSEL[$c]=false || CATSEL[$c]=true ;;
      a|A) for c in "${DISK_CATEGORIES[@]}"; do CATSEL[$c]=true; done ;;
      n|N) for c in "${DISK_CATEGORIES[@]}"; do CATSEL[$c]=false; done ;;
      ''|$'\n') break ;;
    esac
    tput cuu "$lines" 2>/dev/null || true
    _draw_cats
  done

  SELECTED_CATEGORIES=()
  for c in "${DISK_CATEGORIES[@]}"; do
    [[ "${CATSEL[$c]:-false}" == "true" ]] && SELECTED_CATEGORIES+=("$c")
  done
}

# ── Parse arguments ───────────────────────────────────────────────────────────
SELECTED_TOOLS=()
SELECTED_CATEGORIES=()
CATEGORIES_SET=false
DO_UPDATE=false
DO_UNINSTALL=false
INTERACTIVE=true

for arg in "$@"; do
  case "$arg" in
    --all)       SELECTED_TOOLS=(claude copilot opencode agents); INTERACTIVE=false ;;
    --claude)    SELECTED_TOOLS+=(claude);   INTERACTIVE=false ;;
    --copilot)   SELECTED_TOOLS+=(copilot);  INTERACTIVE=false ;;
    --opencode)  SELECTED_TOOLS+=(opencode); INTERACTIVE=false ;;
    --agents)    SELECTED_TOOLS+=(agents);   INTERACTIVE=false ;;
    --categories=*|--folders=*)
                 IFS=',' read -ra SELECTED_CATEGORIES <<< "${arg#*=}"
                 CATEGORIES_SET=true ;;
    --update)    DO_UPDATE=true;             INTERACTIVE=false ;;
    --uninstall) DO_UNINSTALL=true;          INTERACTIVE=false ;;
    --status)    print_status; exit 0 ;;
    --list)      list_skills; exit 0 ;;
    --version|-v) echo "SkillOverflow $VERSION"; exit 0 ;;
    --help|-h)   usage; exit 0 ;;
    *) echo -e "${RED}Unknown option: $arg${NC}"; echo "Run 'bash setup.sh --help' for usage."; exit 1 ;;
  esac
done

# ── Banner ────────────────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}╔══════════════════════════════════════════╗${NC}"
echo -e "${BOLD}║          SkillOverflow setup             ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════════╝${NC}"
echo ""
echo -e "  Skills source : $SKILLS_SRC"
echo -e "  Install target: $HOME_DIR  ${CYAN}(global — no project changes)${NC}"
echo ""

# ── Uninstall ─────────────────────────────────────────────────────────────────
if $DO_UNINSTALL; then
  header "Uninstalling SkillOverflow..."
  for tool in "${!TOOL_DIRS[@]}"; do
    dir="${TOOL_DIRS[$tool]}"
    if [ -d "$dir" ]; then
      removed=0
      for link in "$dir"/*/; do
        if [ -L "${link%/}" ]; then
          target=$(readlink "${link%/}")
          if is_our_link "$target"; then
            rm "${link%/}"
            ((removed++)) || true
          fi
        fi
      done
      [ $removed -gt 0 ] && ok "Removed $removed SkillOverflow symlinks from $dir"
    fi
    # Remove only our managed block — never touch the user's own instructions
    instr_file="${INSTRUCTION_FILES[$tool]}"
    if [ -f "$instr_file" ]; then
      if grep -qF "<!-- SkillOverflow start -->" "$instr_file"; then
        tmp="$(mktemp)"
        awk -v s="<!-- SkillOverflow start -->" -v e="<!-- SkillOverflow end -->" '
          $0==s {skip=1; next} $0==e {skip=0; next} !skip {print}
        ' "$instr_file" \
          | awk 'NF {p=NR} {a[NR]=$0} END {for (i=1;i<=p;i++) print a[i]}' > "$tmp"
        if [ -s "$tmp" ]; then
          mv "$tmp" "$instr_file"
          ok "Removed SkillOverflow block from: $instr_file"
        else
          rm -f "$tmp" "$instr_file"
          ok "Removed instruction file: $instr_file"
        fi
      elif [ "$(head -n1 "$instr_file" 2>/dev/null)" = "$(head -n1 "${INSTRUCTION_TEMPLATES[$tool]}" 2>/dev/null)" ]; then
        # Legacy file written entirely by SkillOverflow (pre-markers)
        rm -f "$instr_file"
        ok "Removed instruction file: $instr_file"
      fi
    fi
  done

  # Also purge leftovers from older SkillOverflow install locations.
  clean_legacy_locations

  echo ""
  echo -e "${GREEN}Uninstalled.${NC} Restart VS Code to complete."
  exit 0
fi

# ── Update mode — re-use existing tool selection ─────────────────────────────
if $DO_UPDATE; then
  header "Detecting existing installation..."
  for tool in "${!TOOL_DIRS[@]}"; do
    dir="${TOOL_DIRS[$tool]}"
    if [ -d "$dir" ] && ls "$dir" 2>/dev/null | grep -q .; then
      SELECTED_TOOLS+=("$tool")
      ok "Found existing: $dir"
    fi
  done
  if [ ${#SELECTED_TOOLS[@]} -eq 0 ]; then
    warn "No existing installation found. Run without --update to set up."
    exit 1
  fi
  # Preserve the category scope the user originally chose: derive it from the
  # symlinks already present, so --update never silently widens the install.
  if ! $CATEGORIES_SET; then
    declare -A _seen_cat=()
    for tool in "${SELECTED_TOOLS[@]}"; do
      dir="${TOOL_DIRS[$tool]}"
      for link in "$dir"/*; do
        [ -L "$link" ] || continue
        target="$(readlink "$link")"
        is_our_link "$target" || continue
        [ -f "$target/SKILL.md" ] || continue
        skill_cat=$(skill_category "$target/SKILL.md")
        [ -n "$skill_cat" ] && _seen_cat["$skill_cat"]=1
      done
    done
    if [ ${#_seen_cat[@]} -gt 0 ]; then
      SELECTED_CATEGORIES=("${!_seen_cat[@]}")
      CATEGORIES_SET=true
    fi
  fi
  INTERACTIVE=false
fi

# ── Interactive tool selection ────────────────────────────────────────────────
if $INTERACTIVE; then
  echo -e "${BOLD}Which AI tools do you use?${NC}"
  echo -e "  Use ${CYAN}space${NC} to toggle, ${CYAN}enter${NC} to confirm\n"

  TOOLS_ORDER=(claude copilot opencode agents)
  declare -A SELECTED
  SELECTED[claude]=false
  SELECTED[copilot]=false
  SELECTED[opencode]=false
  SELECTED[agents]=false
  CURSOR=0

  # Simple non-interactive fallback if terminal doesn't support it
  if [ ! -t 0 ]; then
    echo "  Non-interactive mode detected — installing for Claude Code and GitHub Copilot"
    SELECTED_TOOLS=(claude copilot)
    INTERACTIVE=false
  else
    # Check if we have a proper terminal for interactive selection
    if command -v tput &>/dev/null && tput cuu1 &>/dev/null 2>&1; then
      # Full interactive selection
      draw_menu() {
        local i=0
        for tool in "${TOOLS_ORDER[@]}"; do
          local label="${TOOL_LABELS[$tool]}"
          local checked="[ ]"
          [[ "${SELECTED[$tool]:-false}" == "true" ]] && checked="[x]"
          if [ $i -eq $CURSOR ]; then
            echo -e "  ${CYAN}▶ $checked $label${NC}"
          else
            echo -e "    $checked $label"
          fi
          ((i++)) || true
        done
        echo ""
        echo -e "  ${CYAN}↑↓${NC} move  ${CYAN}space${NC} toggle  ${CYAN}enter${NC} confirm  ${CYAN}a${NC} select all"
      }

      draw_menu
      LINES_DRAWN=$((${#TOOLS_ORDER[@]} + 2))

      while true; do
        IFS= read -r -s -n1 key 2>/dev/null || true
        # Handle arrow keys (escape sequences)
        if [[ "$key" == $'\x1b' ]]; then
          read -r -s -n2 rest 2>/dev/null || true
          key="${key}${rest}"
        fi

        case "$key" in
          $'\x1b[A'|k) # up
            [ $CURSOR -gt 0 ] && ((CURSOR--)) || true ;;
          $'\x1b[B'|j) # down
            [ $CURSOR -lt $((${#TOOLS_ORDER[@]}-1)) ] && ((CURSOR++)) || true ;;
          ' ') # toggle
            tool="${TOOLS_ORDER[$CURSOR]}"
            [[ "${SELECTED[$tool]:-false}" == "true" ]] && SELECTED[$tool]=false || SELECTED[$tool]=true ;;
          a|A) # select all
            for t in "${TOOLS_ORDER[@]}"; do SELECTED["$t"]=true; done ;;
          ''|$'\n') # enter — confirm
            break ;;
        esac

        # Redraw
        tput cuu "$LINES_DRAWN" 2>/dev/null || true
        draw_menu
      done

      # Collect selected tools
      for tool in "${TOOLS_ORDER[@]}"; do
        [[ "${SELECTED[$tool]:-false}" == "true" ]] && SELECTED_TOOLS+=("$tool")
      done
    else
      # Fallback: simple numbered menu
      echo "  1) Claude Code only"
      echo "  2) GitHub Copilot only"
      echo "  3) Claude + Copilot"
      echo "  4) All tools"
      echo ""
      read -r -p "  Your choice (1-4): " choice
      case "$choice" in
        1) SELECTED_TOOLS=(claude) ;;
        2) SELECTED_TOOLS=(copilot) ;;
        3) SELECTED_TOOLS=(claude copilot) ;;
        4) SELECTED_TOOLS=(claude copilot opencode agents) ;;
        *) SELECTED_TOOLS=(claude copilot) ;;
      esac
    fi
  fi
fi

# Validate at least one tool selected
if [ ${#SELECTED_TOOLS[@]} -eq 0 ]; then
  warn "No tools selected. Defaulting to Claude Code + GitHub Copilot."
  SELECTED_TOOLS=(claude copilot)
fi

# ── Category selection ────────────────────────────────────────────────────────
discover_categories
if ! $CATEGORIES_SET; then
  if $INTERACTIVE && [ -t 0 ] && command -v tput &>/dev/null && tput cuu1 &>/dev/null 2>&1; then
    echo ""
    pick_categories
  else
    SELECTED_CATEGORIES=("${DISK_CATEGORIES[@]}")
  fi
fi

# Drop unknown categories, warn once for each.
_valid_cats=()
for c in "${SELECTED_CATEGORIES[@]}"; do
  _known=false
  for d in "${DISK_CATEGORIES[@]}"; do [ "$d" = "$c" ] && _known=true && break; done
  if $_known; then _valid_cats+=("$c")
  else warn "Unknown category '$c' — skipping"; fi
done
SELECTED_CATEGORIES=("${_valid_cats[@]}")

# Never install nothing — fall back to all categories.
if [ ${#SELECTED_CATEGORIES[@]} -eq 0 ]; then
  warn "No categories selected. Installing all categories."
  SELECTED_CATEGORIES=("${DISK_CATEGORIES[@]}")
fi

# Membership test used when collecting skills.
_cat_selected() {
  local x
  for x in "${SELECTED_CATEGORIES[@]}"; do [ "$x" = "$1" ] && return 0; done
  return 1
}

# ── Collect all skills ────────────────────────────────────────────────────────
header "Installing skills..."
info "Categories: ${SELECTED_CATEGORIES[*]}"

skill_count=0
ALL_SKILLS=()
for skill_dir in "$SKILLS_SRC"/*/; do
  [ -d "$skill_dir" ] || continue
  [ -f "$skill_dir/SKILL.md" ] || continue
  _cat_selected "$(skill_category "$skill_dir/SKILL.md")" || continue
  ALL_SKILLS+=("$skill_dir")
  ((skill_count++)) || true
done

# ── Install symlinks into home dirs ──────────────────────────────────────────
for tool in "${SELECTED_TOOLS[@]}"; do
  target_dir="${TOOL_DIRS[$tool]}"
  mkdir -p "$target_dir"
  count=0

  # Prune managed symlinks whose category is no longer selected, so the
  # installed set always matches the chosen folders.
  for link in "$target_dir"/*; do
    [ -L "$link" ] || continue
    ltarget="$(readlink "$link")"
    is_our_link "$ltarget" || continue
    lskill_cat=""
    [ -f "$ltarget/SKILL.md" ] && lskill_cat=$(skill_category "$ltarget/SKILL.md")
    _cat_selected "$lskill_cat" || rm "$link"
  done

  for skill_dir in "${ALL_SKILLS[@]}"; do
    name=$(basename "$skill_dir")
    link="$target_dir/$name"

    # Safe remove — handle broken symlinks, real dirs, and existing links
    if [ -L "$link" ]; then
      rm "$link"
    elif [ -d "$link" ]; then
      warn "$target_dir/$name is a real directory, skipping"
      continue
    fi

    ln -s "$skill_dir" "$link"
    ((count++)) || true
  done

  ok "${TOOL_LABELS[$tool]%% *} → $target_dir  ($count skills)"
done

# Purge stale skills/instructions left by older SkillOverflow versions so an
# upgrade can never leave duplicates in unread locations.
clean_legacy_locations

# ── Instruction files — guarantee skills are always consulted ────────────────
header "Installing instruction files..."

# Managed-block markers — let us update our content in place without ever
# overwriting instructions the user added to the same file themselves.
SO_START="<!-- SkillOverflow start -->"
SO_END="<!-- SkillOverflow end -->"

for tool in "${SELECTED_TOOLS[@]}"; do
  instr_file="${INSTRUCTION_FILES[$tool]}"
  template="${INSTRUCTION_TEMPLATES[$tool]}"
  instr_dir="$(dirname "$instr_file")"

  if [ ! -f "$template" ]; then
    warn "Template not found: $template — skipping $tool instruction file"
    continue
  fi

  mkdir -p "$instr_dir"

  if [ ! -f "$instr_file" ]; then
    # New file — write our content wrapped in markers
    { echo "$SO_START"; cat "$template"; echo "$SO_END"; } > "$instr_file"
    ok "Created: $instr_file"
  elif grep -qF "$SO_START" "$instr_file"; then
    # Existing managed block — replace ONLY our block, keep the user's content
    tmp="$(mktemp)"
    awk -v s="$SO_START" -v e="$SO_END" '
      $0==s {skip=1; next} $0==e {skip=0; next} !skip {print}
    ' "$instr_file" \
      | awk 'NF {p=NR} {a[NR]=$0} END {for (i=1;i<=p;i++) print a[i]}' > "$tmp"
    mv "$tmp" "$instr_file"
    { echo ""; echo "$SO_START"; cat "$template"; echo "$SO_END"; } >> "$instr_file"
    ok "Updated SkillOverflow block: $instr_file"
  elif [ "$(head -n1 "$instr_file")" = "$(head -n1 "$template")" ]; then
    # Legacy file written entirely by SkillOverflow (pre-markers) — safe to rewrite
    { echo "$SO_START"; cat "$template"; echo "$SO_END"; } > "$instr_file"
    ok "Migrated to managed block: $instr_file"
  else
    # User's own file — append our managed block, never overwrite their content
    { echo ""; echo "$SO_START"; cat "$template"; echo "$SO_END"; } >> "$instr_file"
    ok "Appended SkillOverflow block: $instr_file"
  fi
done

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}Done!${NC} $skill_count skills installed globally."
echo ""
echo -e "  ${BOLD}Installed for:${NC}"
for tool in "${SELECTED_TOOLS[@]}"; do
  echo -e "    ${GREEN}✓${NC} ${TOOL_LABELS[$tool]}"
done
echo ""
echo -e "  ${BOLD}No project changes made.${NC} Customer repos are not affected."
echo ""
echo -e "  ${BOLD}Instruction files created:${NC}"
for tool in "${SELECTED_TOOLS[@]}"; do
  echo -e "    ${GREEN}✓${NC} ${INSTRUCTION_FILES[$tool]}"
done
echo ""

# ── Verification ─────────────────────────────────────────────────────────────
header "Verifying installation..."
echo ""

VERIFY_PASS=true

for tool in "${SELECTED_TOOLS[@]}"; do
  tool_dir="${TOOL_DIRS[$tool]}"
  skill_links=$(find "$tool_dir" -maxdepth 1 -type l 2>/dev/null | wc -l)
  broken_links=0
  
  if [ "$skill_links" -gt 0 ]; then
    # Verify symlinks point to valid targets
    for link in "$tool_dir"/*; do
      if [ -L "$link" ] && ! test -d "$(readlink "$link")" 2>/dev/null; then
        ((broken_links++))
      fi
    done
    
    if [ $broken_links -eq 0 ]; then
      ok "$tool: $skill_links skill symlinks active (all valid)"
    else
      warn "$tool: $broken_links symlinks are broken (pointing to deleted directories)"
      VERIFY_PASS=false
    fi
  else
    warn "$tool: No skill symlinks found (installation may have failed)"
    VERIFY_PASS=false
  fi
done

echo ""

# Check instruction files
all_instructions_ok=true
for tool in "${SELECTED_TOOLS[@]}"; do
  instr_file="${INSTRUCTION_FILES[$tool]}"
  if [ -f "$instr_file" ]; then
    ok "Instruction file: $(basename "$instr_file")"
  else
    warn "Instruction file missing: $instr_file"
    all_instructions_ok=false
    VERIFY_PASS=false
  fi
done

echo ""

if [ "$VERIFY_PASS" = true ]; then
  ok "✓ Installation verified successfully"
  echo ""
  echo -e "  ${BOLD}Next steps:${NC}"
  echo -e "    1. Restart VS Code (or reload the window)"
  echo -e "    2. Open a project with CAP, Fiori, or UI5 code"
  echo -e "    3. Start asking your agent for help — skills activate automatically"
  echo -e "    4. Try: /cap-model [your task]"
  echo -e "    5. See: https://github.com/DanKromp/skillOverflow/blob/main/docs/skill-map.md"
else
  warn "⚠ Some verification checks failed. Troubleshooting:"
  echo ""
  echo -e "  1. Check your home folder permissions: ${CYAN}ls -la ${TOOL_DIRS[claude]}${NC}"
  echo -e "  2. Reinstall: ${CYAN}bash ~/skillOverflow/setup.sh --update${NC}"
  echo -e "  3. Open an issue: ${CYAN}https://github.com/DanKromp/skillOverflow/issues${NC}"
fi

echo ""
echo -e "  ${BOLD}To update skills in future:${NC}"
echo -e "    cd ~/skillOverflow && git pull && bash setup.sh --update"
echo ""
