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

# lui_ds's analysis exclude for widgetbook/** also hides the gallery from the
# root analyze, so it is analyzed here on its own. Its test opens every use
# case in the real Widgetbook shell; there is no coverage gate.
step "lui_ds gallery"
(cd packages/lui_ds/widgetbook &&
  flutter pub get &&
  flutter pub run build_runner build &&
  flutter analyze &&
  very_good test)

step "verify passed"
