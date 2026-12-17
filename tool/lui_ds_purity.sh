#!/usr/bin/env bash
# Fails when lui_ds imports Material, Cupertino or forui, or when one of its
# components reads Brightness: components read color roles, never the
# brightness the roles were picked for. tool/verify.sh and CI both run it.
set -uo pipefail

cd "$(dirname "$0")/.."

status=0

# Fails closed: a grep error (a missing path, a bad pattern) fails the check
# rather than reading as "no match".
reject() {
  local message=$1 pattern=$2 path=$3 found code
  found=$(grep -rnE "$pattern" "$path")
  code=$?
  if [ "$code" -eq 0 ]; then
    printf '%s:\n%s\n' "$message" "$found" >&2
    status=1
  elif [ "$code" -ne 1 ]; then
    echo "grep failed on $path" >&2
    status=1
  fi
}

reject "lui_ds imports Material, Cupertino or forui" \
  'package:flutter/(material|cupertino)\.dart|package:(forui|material_ui)/' \
  packages/lui_ds/lib

# Components arrive in later phases; until then there is nothing to check.
if [ -d packages/lui_ds/lib/src/components ]; then
  reject "A lui_ds component reads Brightness" \
    '\bBrightness\b|platformBrightness' \
    packages/lui_ds/lib/src/components
fi

exit "$status"
