#!/usr/bin/env bash
# The per-phase gate: the lui_ds purity check, analysis, formatting, bloc lint
# and tests at 100% coverage for the app and the design-system packages.
set -euo pipefail

cd "$(dirname "$0")/.."

step() { printf '\n==> %s\n' "$*"; }

lui_ds_purity() {
  local imports='package:flutter/(material|cupertino)\.dart|package:(forui|material_ui)/'
  local brightness='\bBrightness\b|platformBrightness'
  local components=packages/lui_ds/lib/src/components

  if grep -rqE "$imports" packages/lui_ds/lib; then
    echo "lui_ds imports Material, Cupertino or forui:" >&2
    grep -rnE "$imports" packages/lui_ds/lib >&2
    return 1
  fi
  # Components read color roles, never the brightness they were picked for.
  if [ -d "$components" ] && grep -rqE "$brightness" "$components"; then
    echo "A lui_ds component reads Brightness:" >&2
    grep -rnE "$brightness" "$components" >&2
    return 1
  fi
}

step "lui_ds purity"
lui_ds_purity

step "flutter analyze"
flutter analyze

step "dart format"
dart format --set-exit-if-changed lib test packages

step "bloc lint"
# bloc_tools asks whether to update itself; answer no.
echo N | flutter pub run bloc_tools:bloc lint .

step "app tests"
very_good test --coverage --min-coverage 100 --exclude-coverage "**/*.g.dart"

for package in lui_ds local_storage_settings_api settings_repository; do
  dir="packages/$package"
  [ -d "$dir" ] || continue
  step "$package"
  (cd "$dir" && flutter analyze && very_good test --coverage --min-coverage 100)
done

step "verify passed"
