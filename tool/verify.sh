#!/usr/bin/env bash
# The local gate: the lui_ds purity check, analysis, formatting, bloc lint
# and tests at 100% coverage for the app and the design-system packages.
set -euo pipefail

cd "$(dirname "$0")/.."

step() { printf '\n==> %s\n' "$*"; }

step "lui_ds purity"
tool/lui_ds_purity.sh

step "flutter analyze"
flutter analyze

step "dart format"
dart format --set-exit-if-changed lib test packages

step "bloc lint"
# bloc_tools asks whether to update itself; answer no.
echo N | flutter pub run bloc_tools:bloc lint .

step "app tests"
very_good test --coverage --min-coverage 100 --exclude-coverage "**/*.g.dart"

# Add each design-system or settings package here when it lands.
for package in lui_ds; do
  step "$package"
  (cd "packages/$package" && flutter analyze && very_good test --coverage --min-coverage 100)
done

step "verify passed"
