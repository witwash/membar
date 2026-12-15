---
title: "chore: upgrade to Flutter 3.50.3 and very_good_analysis 11.1"
type: chore
date: 2026-12-15
---

## chore: upgrade to Flutter 3.50.3 and very_good_analysis 11.1 - Standard

> Source: `docs/brainstorm/2026-12-15-flutter-3-50-upgrade-brainstorm-doc.md`. Its key
> decisions stand, except where "Decisions made in this plan" records a change the user
> approved. This is **part 1 of 2** (one PR each). Part 2,
> `2026-12-15-chore-upgrade-flutter-3-50-part-2-plan.md`, converts the code to primary
> constructors and dot shorthands after this part merges. The plan was reviewed for
> simplicity, VGV conventions and scope (no further split). Every number below comes from
> running the bump on a scratch copy of the repo with Flutter 3.50.3 / Dart 3.14.3.

## Overview

Move the app and its 10 packages from Flutter 3.47.5 / Dart 3.13.4 to Flutter 3.50.3 /
Dart 3.14.3, and from very_good_analysis 10.3.0 to 11.1.0. Raise the Android build to AGP 9
with built-in Kotlin. Users see no change. The PR is mechanical: version numbers,
lint-forced fixes, the new formatter's trailing commas, and the Android Gradle files.

## Problem Statement / Motivation

The local toolchain is already 3.50.3, and CI still pins 3.47.x. very_good_analysis 11.1.0
requires Dart 3.14 and brings the primary-constructor lints that part 2 relies on. Flutter
3.50 refuses to build Android with AGP 8.12.0 and Gradle 9.0.0 (it needs AGP ≥ 9.1.1 and
Gradle ≥ 9.3.1), so the Android build fails until those files change.

## Proposed Solution

### Open questions from the brainstorm, settled here

| Question | Answer |
|---|---|
| json_serializable and primary constructors | **6.15.0+ supports them** and keeps `toJson` keys in declaration order. Part 2 raises it to `^6.15.2`, where the conversion needs it. |
| `Recipe`'s normalizing initializer list | **It converts.** Part 2's `dart fix` chain moves `name = name.trim()` into `final String name = name.trim();`. |
| A lint that enforces dot shorthand | **None exists.** `prefer_dot_shorthands` is undefined in 3.14.3. Review is the only guard. |
| Goldens on 3.50 | **One CI golden exists** (`test/recipes/widgets/goldens/ci/recipe_image.png`), and it uses none of 3.50's rendering changes (soft hyphens, bidi `WidgetSpan`, HSV lerp). Expect no diff. |
| Other blocked dependencies | **Only very_good_analysis moves** (user decision). Leave the lockfile alone otherwise: material_ui stays 1.5.0, talker 5.1.20 and forui 0.27.4. If `build_runner` fails on 3.14.3 with json_serializable 6.14.1, raise it to `^6.15.2` (with `build_runner: ^2.17.1`) here and say why in the commit. |
| `bloc_lint` / `bloc_tools` | **No bump.** 0.4.4 and dev.24 allow Dart ≥ 3.7. CI activates the latest `bloc_tools` globally anyway. |
| iOS settings | **None needed.** Flutter 3.50 adds no iOS migrator. Commit whatever the Phase 4 build rewrites. |

### Decisions made in this plan

- **Constraints use VGV's exact-patch caret form:** `sdk: ^3.14.3` in all 11 pubspecs, and
  `flutter: ^3.50.3` only in the 6 that already declare `flutter:` (root, `cover_photo_picker`,
  `local_storage_quiz_stats_api`, `local_storage_recipes_api`, `starter_recipes`,
  `starter_recipes_repository`). The 5 pure-Dart packages stay `sdk`-only, because their CI
  jobs run `dart pub get` without Flutter.
- **CI:** `flutter_version: "3.50.x"` in the 6 `flutter_package.yml` jobs and in
  `license_check.yaml`. Pin `dart_sdk: "3.14.3"` in the 5 `dart_package.yml` jobs. They
  float on `stable` today.
- **The SDK bump and the lint upgrade are separate commits** (VGV), the SDK first, because
  very_good_analysis 11.1.0 requires Dart 3.14.
- **Defer `unnecessary_type_name_in_constructor` to part 2** (user decision). Fixing it here
  renames 177 constructors to `new(...)`, and part 2 would rewrite the same lines into primary
  constructors. Every package includes very_good_analysis directly, so the entry goes into
  all 11 `analysis_options.yaml` files. Set it to `false`, not `info`, because the pure-Dart
  CI jobs run with `--fatal-infos`. In the root file, add the two lines under the existing
  `linter: rules:` beside `public_member_api_docs: false`. The 10 package files have no
  `linter:` block, so append the whole block:

  ```yaml
  linter:
    rules:
      # Deferred to the primary-constructor PR, which removes this entry.
      unnecessary_type_name_in_constructor: false
  ```

- **Fix the rest of the new lints now.**
  - `dart fix --apply --code=empty_container_bodies` covers 71 test mocks.
  - `async_return_with_no_await` has one site and no autofix: the `setValue` override in
    `packages/local_storage_recipes_api/test/src/local_storage_recipes_api_test.dart:50`.
    Make it `return await super.setValue(valueType, key, value);`. very_good_analysis 11
    dropped `unnecessary_await_in_return`, so this passes. In this test fake, awaiting
    changes nothing a test observes. Name the rule and the file in the PR description,
    because VGV marks this fix as a behavior risk.
- **The formatter diff gets its own commit.** very_good_analysis 11 switches
  `trailing_commas` from `preserve` to `automate`, and `dart format .` rewrites about 87 files.
  Reviewers can skip that commit.
- **Adopt AGP 9's built-in Kotlin now** (user decision). The resolved Android plugins
  (`image_picker_android`, `shared_preferences_android`) already use it, and
  `path_provider_android` 2.3.1 has no Android module. The edits are in Phase 4's tasks. Two
  of them need care:
  - **Set `android.builtInKotlin=true` explicitly.** Do not delete the line: Flutter's
    `DisableBuiltInKotlinMigration` appends `android.builtInKotlin=false` whenever
    `gradle.properties` does not mention the flag.
  - **Drop the explicit `kotlin-stdlib:2.2.10`** dependency, since built-in Kotlin supplies
    the stdlib. If the build fails without it, pin it to AGP's bundled Kotlin version.
- **`proguard-android.txt`:** keep it if AGP 9.3.1 accepts it. If R8 rejects it, switch to
  `proguard-android-optimize.txt` and run the signed-release check in Success Criteria.
- **l10n needs no commit.** `lib/l10n/gen/` is gitignored. On 3.50.2+ (flutter#191072 fixed),
  `flutter gen-l10n` emits `...GlobalMaterialLocalizations.delegates` from `material_ui`.
- **Commit the tool's own rewrites.** On `pub get`, the 3.47+ tool's `AnalysisOptionsMigration`
  may append `analyzer.exclude: build/**` to package `analysis_options.yaml` files. The first
  3.50 builds may touch `ios/` or `android/`. Commit both with the phase that produced them.
- **Golden diffs.** If a golden moves, check whether one of 3.50's rendering changes explains
  it. Regenerate it through the very_good_cli MCP `test` tool (`tags: golden`,
  `update_goldens: true`), commit it on its own, and name the cause in the PR. Never
  regenerate without looking at the diff.
- **Running tests.** Run them per package through the very_good_cli MCP `test` tool. The
  `very_good test` loops in Success Criteria are the CI-style gate.

### Tasks

**Phase 1: SDK and CI**

- [ ] Each of the 11 pubspecs: `sdk: ^3.14.3`; `flutter: ^3.50.3` where `flutter:` is
      declared.
- [ ] `.github/workflows/main.yaml`: `flutter_version: "3.50.x"` (6 jobs) and
      `dart_sdk: "3.14.3"` (5 jobs). `.github/workflows/license_check.yaml`:
      `flutter_version: "3.50.x"`.
- [ ] `flutter pub get` in the root and in every package. Commit the root `pubspec.lock`.
- [ ] Commit: `chore: bump Flutter to 3.50.3 and Dart to 3.14.3`.

**Phase 2: very_good_analysis 11.1.0**

- [ ] `very_good_analysis: ^11.1.0` in all 11 pubspecs, then `flutter pub get` everywhere.
- [ ] Add the deferral entry to all 11 `analysis_options.yaml` files, as Decisions shows.
- [ ] `dart fix --apply --code=empty_container_bodies` from the root, and the
      `async_return_with_no_await` hand fix.
- [ ] `dart run build_runner build --delete-conflicting-outputs` in `recipes_api`,
      `quiz_stats_api` and `starter_recipes`. Expect no `.g.dart` diff.
- [ ] Commit: `chore: upgrade very_good_analysis to 11.1.0`.

**Phase 3: Formatter**

- [ ] `dart format .` from the root. Commit only the formatter output:
      `style: apply very_good_analysis 11 trailing commas`.

**Phase 4: Android and iOS**

- [ ] `android/gradle/wrapper/gradle-wrapper.properties`: `gradle-9.0.0-all.zip` →
      `gradle-9.5.0-all.zip`.
- [ ] `android/settings.gradle.kts`: `com.android.application` `"8.12.0"` → `"9.3.1"`;
      delete the `org.jetbrains.kotlin.android` line.
- [ ] `android/app/build.gradle.kts`:
  - Delete `id("kotlin-android")` and the `kotlin-stdlib` dependency.
  - Add `import org.jetbrains.kotlin.gradle.dsl.JvmTarget` beside the existing imports.
  - Replace `kotlinOptions { … }` inside `android {}` with a top-level
    `kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_11 } }`.
- [ ] `android/gradle.properties`: set `android.builtInKotlin=true`, and replace the migrator
      comment above it with
      `# Built-in Kotlin. Flutter's migrator re-adds =false when this flag is missing.`
      Keep `android.newDsl=false`, the Flutter 3.50 default.
- [ ] Build the development debug APK, run R8 on the production release, and build iOS
      without codesigning (commands in Success Criteria). Commit any files the tool rewrites.
- [ ] Run the manual device check.
- [ ] Commit: `build: raise Android to AGP 9.3.1 with built-in Kotlin`.

## Technical Considerations

- **SDK levels hold.** `flutter.minSdkVersion` 24, `targetSdkVersion` 36, `compileSdkVersion`
  36 and `ndkVersion` 28.2.13676358 are identical in 3.47.5 and 3.50.3, so device reach and
  runtime behaviour do not move.
- **JDK 17+** is needed by Gradle 9 and AGP 9. Android Studio's bundled JBR satisfies it, and
  so must the machine that signs releases.
- **Release signing:** `android/key.properties` is absent locally, and signing reads the
  `ANDROID_KEYSTORE_*` variables. `:app:minifyProductionReleaseWithR8` runs R8 without
  signing.
- **CI judges the PR head.** The formatter check fails after Phases 1–2 and passes from
  Phase 3. Merge without squashing so the skippable formatter commit survives.

## Implementation Phases

### Phase 1: SDK and CI

- **Status:** Done
- **Scope:** Raise the SDK constraints and the CI toolchain. very_good_analysis stays 10.3.0.
- **Files touched:** `pubspec.yaml`, `pubspec.lock`, `packages/*/pubspec.yaml`, `.github/workflows/main.yaml`, `.github/workflows/license_check.yaml`
- **Acceptance criteria:** Analysis is clean in the root and in all 10 packages, bloc lint
  passes, and tests pass at 100% coverage on 3.50.3.
- **Validation:** `flutter pub get && flutter analyze && for p in packages/*; do (cd $p && dart analyze --fatal-infos --fatal-warnings) || exit 1; done && (echo N | flutter pub run bloc_tools:bloc lint .) && very_good test --coverage --min-coverage 100 && for p in packages/*; do (cd $p && very_good test --coverage --min-coverage 100) || exit 1; done`

### Phase 2: very_good_analysis 11.1.0

- **Status:** Done
- **Scope:** Upgrade the lint set, defer one rule to part 2, and fix the other new lints.
- **Files touched:** `pubspec.yaml`, `pubspec.lock`, `packages/*/pubspec.yaml`, `analysis_options.yaml`, `packages/*/analysis_options.yaml`, `test/**` and `packages/*/test/**` (empty mock bodies), `packages/local_storage_recipes_api/test/src/local_storage_recipes_api_test.dart`
- **Acceptance criteria:** The same gates as Phase 1 pass, and codegen leaves `.g.dart`
  unchanged. The formatter check is expected to fail until Phase 3.
- **Validation:** the Phase 1 command, then `for p in recipes_api quiz_stats_api starter_recipes; do (cd packages/$p && dart run build_runner build --delete-conflicting-outputs) || exit 1; done && git diff --exit-code main -- '*.g.dart'`

### Phase 3: Formatter

- **Status:** Done
- **Scope:** Apply very_good_analysis 11's automated trailing commas, in a commit of its own.
- **Files touched:** about 87 `.dart` files across `lib/`, `test/` and `packages/`
- **Acceptance criteria:** The formatter reports no changes, and the Phase 1 gates still pass.
- **Validation:** `dart format --output=none --set-exit-if-changed .` and the Phase 1 command

### Phase 4: Android and iOS

- **Status:** Done (device check passed on iPhone; Android, including the signed-release step 6, still to run)
- **Scope:** AGP 9.3.1, Gradle 9.5.0 and built-in Kotlin. Prove the Android and iOS builds on
  3.50.3.
- **Files touched:** `android/settings.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties`, `android/app/build.gradle.kts`, `android/gradle.properties`, and any `ios/` or `android/` files the tool rewrites
- **Acceptance criteria:** The debug APK builds, R8 completes on the production release, the
  iOS build succeeds, and the manual device check passes.
- **Validation:** the full VERIFICATION COMMAND, then the manual device check.

## Success Criteria

```success-criteria
GOAL: The app and all 10 packages build, analyze and test cleanly on Flutter 3.50.3 / Dart 3.14.3 with very_good_analysis 11.1.0, CI runs that toolchain, and Android builds with AGP 9.3.1 and built-in Kotlin, with no change users can see.

SUCCESS CRITERIA:
- Every pubspec requires Dart 3.14.3 and very_good_analysis 11.1.0 | verify: ! grep -L "sdk: ^3.14.3" pubspec.yaml packages/*/pubspec.yaml | grep . && ! grep -L "very_good_analysis: ^11.1.0" pubspec.yaml packages/*/pubspec.yaml | grep . && ! grep -rqF "flutter: ^3.47" pubspec.yaml packages/*/pubspec.yaml
- The 5 pure-Dart packages declare no Flutter constraint | verify: ! grep -q "^  flutter:" packages/recipes_api/pubspec.yaml packages/recipes_repository/pubspec.yaml packages/recipe_image_store/pubspec.yaml packages/quiz_stats_api/pubspec.yaml packages/quiz_stats_repository/pubspec.yaml
- CI runs 3.50.x and pins Dart 3.14.3 for pure-Dart jobs | verify: ! grep -rqF "3.47" .github/workflows && [ "$(grep -c 'dart_sdk: "3.14.3"' .github/workflows/main.yaml)" -eq 5 ] && grep -q 'flutter_version: "3.50.x"' .github/workflows/license_check.yaml
- The constructor-name lint is deferred in all 11 analysis options, and no other rule is disabled | verify: [ "$(grep -l 'unnecessary_type_name_in_constructor: false' analysis_options.yaml packages/*/analysis_options.yaml | wc -l)" -eq 11 ] && ! grep -hE '^\s+[a-z_]+: false' analysis_options.yaml packages/*/analysis_options.yaml | grep -vE 'public_member_api_docs|unnecessary_type_name_in_constructor' | grep .
- Localized code generates the material_ui delegates | verify: flutter gen-l10n && grep -q "GlobalMaterialLocalizations.delegates" lib/l10n/gen/app_localizations.dart
- The app and every package analyze cleanly | verify: flutter pub get && flutter analyze && for p in packages/*; do (cd $p && dart analyze --fatal-infos --fatal-warnings) || exit 1; done
- Code is formatted | verify: dart format --output=none --set-exit-if-changed .
- Codegen output is unchanged | verify: for p in recipes_api quiz_stats_api starter_recipes; do (cd packages/$p && dart run build_runner build --delete-conflicting-outputs) || exit 1; done && git diff --exit-code main -- '*.g.dart'
- Bloc lints pass | verify: echo N | flutter pub run bloc_tools:bloc lint .
- App and package tests pass at 100% coverage, goldens included | verify: very_good test --coverage --min-coverage 100 && for p in packages/*; do (cd $p && very_good test --coverage --min-coverage 100) || exit 1; done
- Android uses AGP 9.3.1, Gradle 9.5.0 and built-in Kotlin | verify: grep -q '"com.android.application") version "9.3.1"' android/settings.gradle.kts && grep -q "gradle-9.5.0-all.zip" android/gradle/wrapper/gradle-wrapper.properties && grep -q "^android.builtInKotlin=true" android/gradle.properties && grep -q "import org.jetbrains.kotlin.gradle.dsl.JvmTarget" android/app/build.gradle.kts && ! grep -qE "kotlin-android|kotlinOptions|kotlin-stdlib" android/app/build.gradle.kts && ! grep -q "org.jetbrains.kotlin.android" android/settings.gradle.kts
- The Android debug build and R8 release minify succeed | verify: flutter build apk --debug --flavor development -t lib/main_development.dart && (cd android && ./gradlew :app:minifyProductionReleaseWithR8)
- The iOS build succeeds | verify: flutter build ios --no-codesign --flavor development -t lib/main_development.dart
- The app behaves as before on devices | verify: manual 1) on an Android phone and an iPhone, run `flutter run --flavor development -t lib/main_development.dart` 2) confirm the recipe list loads with existing recipes intact 3) add a cover photo from the gallery, save, and confirm the tile shows it 4) run a quiz to the summary 5) open a dialog or sheet and confirm its buttons read in English with no MaterialLocalizations error 6) only if `proguard-android.txt` was replaced: with the `ANDROID_KEYSTORE_*` variables set, run `flutter build apk --release --flavor production -t lib/main_production.dart`, install it, and repeat steps 2–4

NON-GOALS:
- Converting to primary constructors or dot shorthands (part 2)
- Upgrading json_serializable, forui, material_ui, talker or any other dependency this does not need
- Adding package pubspecs or `pubspec.lock` to the license-check path filter
- Switching to Android's new DSL (`android.newDsl=true`)
- CI jobs that build Android or iOS

VERIFICATION COMMAND: ! grep -L "sdk: ^3.14.3" pubspec.yaml packages/*/pubspec.yaml | grep . && ! grep -L "very_good_analysis: ^11.1.0" pubspec.yaml packages/*/pubspec.yaml | grep . && ! grep -rqF "flutter: ^3.47" pubspec.yaml packages/*/pubspec.yaml && ! grep -q "^  flutter:" packages/recipes_api/pubspec.yaml packages/recipes_repository/pubspec.yaml packages/recipe_image_store/pubspec.yaml packages/quiz_stats_api/pubspec.yaml packages/quiz_stats_repository/pubspec.yaml && ! grep -rqF "3.47" .github/workflows && [ "$(grep -c 'dart_sdk: "3.14.3"' .github/workflows/main.yaml)" -eq 5 ] && grep -q 'flutter_version: "3.50.x"' .github/workflows/license_check.yaml && [ "$(grep -l 'unnecessary_type_name_in_constructor: false' analysis_options.yaml packages/*/analysis_options.yaml | wc -l)" -eq 11 ] && ! grep -hE '^\s+[a-z_]+: false' analysis_options.yaml packages/*/analysis_options.yaml | grep -vE 'public_member_api_docs|unnecessary_type_name_in_constructor' | grep . && flutter pub get && flutter gen-l10n && grep -q "GlobalMaterialLocalizations.delegates" lib/l10n/gen/app_localizations.dart && flutter analyze && for p in packages/*; do (cd $p && dart analyze --fatal-infos --fatal-warnings) || exit 1; done && dart format --output=none --set-exit-if-changed . && for p in recipes_api quiz_stats_api starter_recipes; do (cd packages/$p && dart run build_runner build --delete-conflicting-outputs) || exit 1; done && git diff --exit-code main -- '*.g.dart' && (echo N | flutter pub run bloc_tools:bloc lint .) && very_good test --coverage --min-coverage 100 && for p in packages/*; do (cd $p && very_good test --coverage --min-coverage 100) || exit 1; done && grep -q '"com.android.application") version "9.3.1"' android/settings.gradle.kts && grep -q "gradle-9.5.0-all.zip" android/gradle/wrapper/gradle-wrapper.properties && grep -q "^android.builtInKotlin=true" android/gradle.properties && grep -q "import org.jetbrains.kotlin.gradle.dsl.JvmTarget" android/app/build.gradle.kts && ! grep -qE "kotlin-android|kotlinOptions|kotlin-stdlib" android/app/build.gradle.kts && ! grep -q "org.jetbrains.kotlin.android" android/settings.gradle.kts && flutter build apk --debug --flavor development -t lib/main_development.dart && (cd android && ./gradlew :app:minifyProductionReleaseWithR8) && flutter build ios --no-codesign --flavor development -t lib/main_development.dart
```

## Success Metrics

- CI goes green on the first push with the 3.50.x and Dart 3.14.3 jobs.
- No regression reported after the PR merges.

## Dependencies & Risks

- **Built-in Kotlin and the stdlib.** If dropping the explicit stdlib breaks the build, pin
  it to AGP's bundled Kotlin version. The R8 run catches stdlib mismatches before release.
- **`proguard-android.txt` under AGP 9.** If R8 rejects it, switching to the optimizing
  file changes R8's output, and the signed-release step of the device check covers that.
- **json_serializable 6.14.1 on Dart 3.14.** If its analyzer cannot read the new language
  version, Phase 2's codegen step fails, and the bump moves here from part 2.

## References & Research

- Android version checks: Flutter SDK `packages/flutter_tools/gradle/src/main/kotlin/DependencyVersionChecker.kt` and `packages/flutter_tools/lib/src/android/gradle_utils.dart` (3.50.3); migrator `packages/flutter_tools/lib/src/android/migrations/disable_built_in_kotlin_migration.dart`
- https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions
- https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers
- https://developer.android.com/build/migrate-to-built-in-kotlin
- https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui (gen-l10n fix in 3.50.2, flutter/flutter#191072, PR #194500)
- very_good_analysis changelog: https://pub.dev/packages/very_good_analysis/changelog
- VGV skills: `dart-flutter-sdk-upgrade` (constraint and CI forms, separate SDK commit), `very-good-analysis-upgrade` (formatter commit, behavior-risk fixes)
- Current Android files: `android/settings.gradle.kts:20-23`, `android/app/build.gradle.kts:25-27` (`kotlinOptions`), `:96-98` (stdlib), `android/gradle.properties`
- Root lint config: `analysis_options.yaml:12-14` (existing `linter: rules:`)
