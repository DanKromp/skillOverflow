#!/usr/bin/env bash
# check-links.sh — verify that SAP documentation links in skills are still alive.
#
# Extracts every SAP-related URL referenced in skills/**/SKILL.md (and reference
# files), then requests each one. Only hard 404/410 responses fail the build —
# many SAP help pages answer bots with 403 or are JS-gated, so those are reported
# as warnings, not errors, to avoid false positives.
#
# Usage:
#   bash tests/check-links.sh            # scan the whole repo
#   bash tests/check-links.sh /path/repo # scan a specific checkout
set -uo pipefail

REPO_DIR="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$REPO_DIR" || { echo "Cannot cd to $REPO_DIR" >&2; exit 2; }

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
ok()   { echo -e "  ${GREEN}✓${NC} $1"; }
warn() { echo -e "  ${YELLOW}⚠${NC} $1"; }
bad()  { echo -e "  ${RED}✗${NC} $1"; }

# Collect unique SAP-related URLs from skill content. Restrict to documentation
# hosts and drop illustrative endpoints (e.g. sandbox.api.sap.com) that appear
# inside example code/config and are not meant to resolve.
mapfile -t urls < <(
  grep -rohE 'https?://[A-Za-z0-9./_#?=&%~:+-]+' skills 2>/dev/null \
    | sed -E "s/[).,;:\"'>]+$//" \
    | grep -iE 'sap\.com|sap\.cloud|sap\.github\.io' \
    | grep -viE 'sandbox\.api\.sap\.com' \
    | sort -u
)

if [ "${#urls[@]}" -eq 0 ]; then
  echo "No SAP documentation URLs found in skills/. Nothing to check."
  exit 0
fi

echo "Checking ${#urls[@]} unique SAP documentation URLs…"
echo ""

dead=(); flaky=()
for url in "${urls[@]}"; do
  code=$(curl -sSL -o /dev/null -w '%{http_code}' \
    -A 'Mozilla/5.0 (compatible; SkillOverflow-link-check/1.0)' \
    --max-time 25 --retry 2 --retry-delay 3 "$url" 2>/dev/null || echo 000)
  case "$code" in
    2*|3*)   ok "$code  $url" ;;
    404|410) bad "$code  $url"; dead+=("$code  $url") ;;
    *)       warn "$code  $url (not a hard failure)"; flaky+=("$code  $url") ;;
  esac
done

echo ""
echo "============================================"
echo "link-check: ${#urls[@]} checked | ${#dead[@]} dead | ${#flaky[@]} unverified"
echo "============================================"

if [ "${#flaky[@]}" -gt 0 ]; then
  echo ""
  echo "Unverified (403/5xx/timeout — check manually, not failing the build):"
  printf '  - %s\n' "${flaky[@]}"
  # Emit GitHub Actions warnings when running in CI.
  if [ -n "${GITHUB_ACTIONS:-}" ]; then
    for u in "${flaky[@]}"; do echo "::warning::Unverified link: $u"; done
  fi
fi

if [ "${#dead[@]}" -gt 0 ]; then
  echo ""
  echo "DEAD links (404/410) — update or remove the reference:"
  printf '  - %s\n' "${dead[@]}"
  if [ -n "${GITHUB_ACTIONS:-}" ]; then
    for u in "${dead[@]}"; do echo "::error::Dead documentation link: $u"; done
  fi
  exit 1
fi

echo ""
echo "All documentation links resolve."
