#!/usr/bin/env bash
set -Eeuo pipefail

TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="${1:-$TEST_DIR/../validate-target-package-requirements.sh}"
[[ -x "$CHECKER" ]] || { printf 'Target-package checker is missing: %s\n' "$CHECKER" >&2; exit 2; }

TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT

mapfile -t required_packages < <("$CHECKER" --list-required)
(( ${#required_packages[@]} > 0 )) || { echo 'Required package list is empty.' >&2; exit 2; }
for package in "${required_packages[@]}"; do
  printf '%s-1.0-1.fc45.x86_64\n' "$package"
done > "$TMP/complete-manifest.txt"
"$CHECKER" "$TMP/complete-manifest.txt" > "$TMP/complete-result.txt"
grep -Fxq 'Target package requirements: PASS' "$TMP/complete-result.txt"

sed '$d' "$TMP/complete-manifest.txt" > "$TMP/incomplete-manifest.txt"
if "$CHECKER" "$TMP/incomplete-manifest.txt" > "$TMP/incomplete-result.txt" 2>&1; then
  echo 'Target-package checker accepted an incomplete required-package inventory.' >&2
  exit 1
fi
grep -Fq 'ERROR: target ISO is missing required package(s):' "$TMP/incomplete-result.txt"

if "$CHECKER" "$TMP/missing-manifest.txt" > "$TMP/missing-result.txt" 2>&1; then
  echo 'Target-package checker accepted a missing inventory file.' >&2
  exit 1
fi
grep -Fq 'ERROR: target package manifest is missing or unreadable:' "$TMP/missing-result.txt"

printf '%s\n' 'Target package requirements regression tests: PASS (complete, incomplete and missing inventories)'
