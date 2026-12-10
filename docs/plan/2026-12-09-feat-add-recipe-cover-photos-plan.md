---
title: "feat: add recipe cover photos"
type: feat
date: 2026-12-09
---

## feat: add recipe cover photos - Standard

> Source: `docs/brainstorm/2026-12-09-recipe-cover-photos-brainstorm-doc.md`. Its key
> decisions are the requirement, except where the table below records a change the user
> approved. This plan settles the brainstorm's open questions and the gaps a user-flow
> analysis found. It was reviewed for simplicity, VGV conventions and scope (no split). It is
> built in three phases, and each phase is one commit that leaves everything green at 100%
> coverage.

## Overview

A recipe can carry one optional cover photo, taken with the camera or picked from the
gallery. The photo replaces the "No photo yet" placeholder on the list tile (48) and on
recipe details (120), center-filled and clipped to the placeholder's rounded shape. The user
adds, changes or removes it from a control at the top of the recipe editor. The change saves
with the recipe, and Cancel discards it.

## Problem Statement / Motivation

Every recipe looks the same in the list today: a grey placeholder next to the name. A photo
makes a recipe recognisable at a glance. Nothing exists yet: `Recipe` has no image field, no
widget shows a file, and the iOS and Android configs carry no camera or photo entries.

## Proposed Solution

### Open questions from the brainstorm, settled here

| Question | Answer |
|---|---|
| Orphan files after a crash between the two writes | **A `docs/known-issues.md` entry, no sweep** (user decision). The entry also covers files left by a schema reseed, a corrupt-blob recovery and a failed delete. |
| "Recently deleted" libraries | **Every file delete goes through one private helper**, `RecipesRepository._discardImages`. That slice changes the helper to move files into its holding store. Deletion stays immediate until then. |
| `image_picker` platform setup | **iOS:** add `NSCameraUsageDescription` (the app is killed without it) and `NSPhotoLibraryUsageDescription` (PHPicker no longer prompts, but the README says App Store policy needs the entry). Deployment target 15.0 already meets `image_picker_ios`, which supports the SPM setup the project uses. **Android:** no manifest entry. The plugin merges its own photo-picker backport service, and `ACTION_IMAGE_CAPTURE` needs no `CAMERA` permission. Declaring `CAMERA` would make the plugin request it, so the plan does not. `minSdk` 24 matches. |
| Where the image directory lives | **`getApplicationSupportDirectory()/recipe_images/`**, *changed from the brainstorm's documents default with the user's approval.* Photos are excluded from Android cloud backup, because Auto Backup skips the **whole** backup, recipes included, above 25 MB (about 80 photos). iOS keeps backing them up through iCloud, which has no small cap. A known-issues entry records the difference. |
| Editor control | **A 120 preview above the name field**, with "Add photo" when there is none, or "Change photo" and "Remove photo" when there is one. Add and Change open a `showFSheet` with two `FItem`s, "Take photo" and "Choose from library", matching the existing sheets. |

### Decisions made in this plan

- **`imageFileName` is a plain filename, `<uuid><ext>`, unique per save.** `FileImage` caches
  by path and never notices a changed file, so a fresh name on every replace rules out stale
  thumbnails without eviction code.
- **`Recipe` gains `withImageFileName(String?)`, not a `copyWith`.** The brainstorm assumed a
  `copyWith` exists; none does, and the repository is the only caller that needs one.
- **The image store is its own pure Dart package** (the brainstorm's chosen approach) and
  takes its `Directory` through the constructor. `path_provider` stays in the app's
  `main_*.dart`, which already resolve plugins and inject them (`SharedPreferences`,
  `rootBundle`). `recipes_repository` stays pure Dart, and store tests use real temp
  directories. **`recipes_repository` does not re-export the store**, just as it hides
  `RecipesApi`; `main_*.dart` imports `recipe_image_store` directly.
- **The repository finds the previous file name from the snapshot** (`watch().first`, which
  the seeded `BehaviorSubject` answers at once) before it writes. That one read serves save,
  recipe delete and library delete, so `RecipesApi` stays unchanged.
- **Save order:** copy the picked file in, save the recipe JSON, then discard the old file.
  When the JSON write throws, the repository discards the file it just copied and rethrows.
  A failed copy surfaces as `RecipesPersistenceException`, so `RecipesBloc`'s failure handling
  and the editor's `FailureBanner` cover it unchanged. A failed discard is swallowed: an
  orphan is harmless and recorded in known issues.
- **Keep, replace and remove travel as two values:**
  `RecipesRecipeSaved(recipe, {String? imageSourcePath})`. `recipe.imageFileName` says what
  to keep (the existing name, or null after Remove). **A non-null `imageSourcePath` always
  wins** and replaces whatever name the recipe carries. Both the event and `saveRecipe`
  document this rule.
- **The image directory reaches widgets through `RecipesState`.** `RecipesBloc` seeds
  `RecipesState.imageDirectory` from `RecipesRepository.imageDirectory`, and
  `state.imagePath(fileName)` builds the absolute path from a stored file name, or returns
  null when either part is blank. It takes a name, not a `Recipe`, so the editor can resolve
  the kept name it holds. Widgets never touch the repository or the store. The field defaults to `''` and
  joins `props`, so existing `const RecipesState(...)` fixtures still compile.
- **Picking lives in `RecipeCoverCubit`**, created in `RecipeEditorPage.route` from
  `context.read<ImagePicker>()` and the recipe's current file name. The editor holds no
  plugin code and no `PlatformException` mapping, and blocTest covers both.
  - `RecipeCoverState { keptFileName, pickedPath, status: idle | picking, failure: none |
    accessDenied | other }`, with `bool get hasPhoto`. The cubit never knows the image
    directory; `RecipeCoverField` previews `pickedPath ?? recipesState.imagePath(keptFileName)`.
  - `pick(ImageSource)` emits `picking`, calls `pickImage(source:, maxWidth: 1600,
    maxHeight: 1600, imageQuality: 85)`, and then emits the picked path with no failure.
    `null` (cancel, or the simulator's missing camera) returns to idle and changes nothing.
    `camera_access_denied` or `photo_access_denied` emits `accessDenied`; any other
    `PlatformException` emits `other`.
  - `remove()` clears the kept name, the picked path and the failure.
- **`ImagePicker` is injected.** `App` takes `required ImagePicker imagePicker` and provides it
  with `RepositoryProvider.value`; each `main_*.dart` passes `ImagePicker()`. Tests mock it
  with mocktail, and `pumpApp` gains an optional `imagePicker`.
- **No overlap between a pick and a save.** While the cubit is `picking`, Save and the photo
  buttons are disabled and the preview shows a progress indicator. While a save runs, the
  photo buttons are disabled too. A photo can no longer vanish after the user believes they
  added it.
- **Errors show inline** under the control, reusing `FailureBanner`:
  - `accessDenied`: "Allow access in Settings to add a photo."
  - `other`: "Couldn't get that photo. Try again."

  Save stays enabled. The next successful pick or Remove clears the error.
- **A failed save keeps the pick.** The cubit outlives the failure, so tapping Save again
  copies the same file in afresh.
- **Display:** a new `RecipeImage({String? path, required String semanticLabel, double size,
  bool excludeFromSemantics = false})`.
  - A null path renders `RecipePlaceholderImage(size)`.
  - Otherwise `ClipRRect(theme.style.borderRadius.md)` around `Image.file(width: size,
    height: size, fit: BoxFit.cover, cacheWidth: (size * devicePixelRatio).round(),
    errorBuilder: placeholder)`. `cacheWidth` keeps list rows from decoding 1600 px images.
  - `errorBuilder` returns the placeholder with its own "No photo yet" label.
- **Screen-reader text:**
  - The tile passes `excludeFromSemantics: true`, so a tile with a photo reads "Negroni",
    never "Photo of Negroni, Negroni". The placeholder tile keeps today's "No photo yet".
  - Details reads "Photo of Negroni".
  - The editor preview reads a static "Cover photo", so an unnamed new recipe never reads
    "Photo of " with nothing after it.
- **The editor's dirty check includes the photo.** `_snapshot()` adds the cubit's kept name
  and picked path, so a photo change prompts the discard dialog on back.
- **Remove asks for no confirmation.** Cancel already undoes it.
- **The tile stays one tap target.** `RecipeImage` is a plain `Image` with no gesture or focus
  node, so the `list-items` rule holds. A tile test pins it.

### Architecture

```mermaid
flowchart LR
  subgraph packages
    RA[recipes_api<br/>Recipe.imageFileName]
    LS[local_storage_recipes_api] --> RA
    IS[recipe_image_store<br/>save / delete, Directory injected]
    RR[recipes_repository<br/>coordinates writes] --> RA
    RR --> IS
  end
  MAIN[main_*.dart<br/>path_provider, ImagePicker] --> RR
  MAIN --> APP[App<br/>RepositoryProvider: ImagePicker]
  RB[RecipesBloc<br/>state.imageDirectory] --> RR
  ED[RecipeEditorPage] --> CC[RecipeCoverCubit] -- pickImage --> APP
  ED -- "RecipesRecipeSaved(recipe, imageSourcePath)" --> RB
  TILE[RecipeTile] --> RI[RecipeImage]
  DET[RecipeDetailsPage] --> RI
  ED --> RI
```

### Data model

```mermaid
erDiagram
  Recipe ||--o| CoverFile : "imageFileName (relative, nullable)"
  Recipe {
    string id
    string libraryId
    string name
    string imageFileName "nullable, new"
  }
  CoverFile {
    string fileName "uuid + ext, under recipe_images/"
  }
```

### Repository and store contracts

```dart
// packages/recipe_image_store
class RecipeImageStore {
  RecipeImageStore({required Directory directory});
  Directory get directory;
  /// Copies the file at [sourcePath] in under a fresh `<uuid><ext>` name and
  /// returns that name. Creates the directory on first use. Throws a
  /// FileSystemException when the copy fails.
  Future<String> save(String sourcePath);
  /// Deletes [fileName]; a missing file is a no-op.
  Future<void> delete(String fileName);
}

// packages/recipes_repository (constructor stops being const)
RecipesRepository({required RecipesApi recipesApi, required RecipeImageStore imageStore});
String get imageDirectory;
Future<void> saveRecipe(Recipe recipe, {String? imageSourcePath}); // source path wins over recipe.imageFileName
Future<void> deleteRecipe(String id);                              // then discards its file
Future<void> deleteLibrary(String id, {required String successorId}); // then discards its recipes' files
Future<void> _discardImages(Iterable<String> fileNames);           // swallows FileSystemException
```

### Tasks

#### Phase 1: Image store and repository

- [ ] **`recipes_api`**: add `final String? imageFileName` to `Recipe`: constructor, `props`,
  `withImageFileName`. Regenerate `recipe.g.dart` with `build_runner`. Do **not** bump
  `kSchemaVersion`: the generated `fromJson` reads a missing key as null, and a bump reseeds
  every user's data.
- [ ] **`local_storage_recipes_api`**: pass `imageFileName` through `_stripped` (run by
  `deleteIngredient`) and `_conformed` (run by `saveLibrary`), which rebuild recipes field by
  field.
- [ ] **`packages/recipe_image_store`** (new, pure Dart): mirror the `pubspec.yaml`,
  `analysis_options.yaml` and `README.md` of `packages/quiz_stats_repository`. Dependencies:
  `path`, `uuid`. Implement the contract above.
- [ ] **`recipes_repository`**: depend on `recipe_image_store` by path, implement the
  contract above, and leave the barrel's exports unchanged. Doc comments state the write
  order, the precedence rule and that a failed discard leaves an orphan.
- [ ] **Wiring**: add `path_provider` and the `recipe_image_store` path dependency to the root
  `pubspec.yaml`. In `lib/main_{development,staging,production}.dart`, build
  `RecipeImageStore(directory: Directory('${(await getApplicationSupportDirectory()).path}/recipe_images'))`
  and pass it to `RecipesRepository`.
- [ ] **Android backup**: add `android/app/src/main/res/xml/backup_rules.xml`
  (`fullBackupContent`, API 30 and below) and `data_extraction_rules.xml` (API 31+, under
  `<cloud-backup>` only), each excluding `domain="file" path="recipe_images/"`. Reference both
  from `<application>` in `AndroidManifest.xml`.
- [ ] **CI**: add a `build-recipe-image-store` job on `dart_package.yml@v1` to
  `.github/workflows/main.yaml`.
- [ ] Tests:
  - **`recipe_test.dart`**: a JSON round-trip with and without `imageFileName`; a stored blob
    with no key decodes as null (the upgrade path); `withImageFileName` sets and clears it.
  - **`local_storage_recipes_api_test.dart`**: a recipe's `imageFileName` survives
    `deleteIngredient` of an entry it references (`_stripped`) and `saveLibrary` with a field
    retyped (`_conformed`).
  - **`recipe_image_store_test.dart`**, on `Directory.systemTemp.createTempSync()`:
    - `save` creates the directory, copies the bytes, keeps the extension, and returns
      distinct names for the same source.
    - `save` of a missing source throws `FileSystemException`.
    - `delete` removes the file; deleting a missing file completes.
  - **`recipes_repository_test.dart`** (mock `RecipesApi` and `RecipeImageStore`):
    - `imageDirectory` returns the store's path.
    - A save with a source path saves the recipe under the stored name: store first, then API.
    - A source path wins over a stale `imageFileName` on the recipe.
    - Replacing a photo discards the old name after the API write; removing one discards it;
      an untouched save discards nothing.
    - An API failure after a copy discards the new file and rethrows the original exception.
    - A copy failure throws `RecipesPersistenceException` and never calls the API.
    - Deleting a recipe discards its file. Deleting a library discards the files of its own
      recipes only, after the API write.
    - A failed discard is swallowed.

#### Phase 2: Show the photo

- [ ] **`RecipesState`**: add `final String imageDirectory` (default `''`, in `props`, kept by
  `copyWith`) and `String? imagePath(String? fileName)`. `RecipesBloc` seeds it from
  `RecipesRepository.imageDirectory` in its initial state.
- [ ] Stub `imageDirectory` on the mocked repository in `test/app/view/app_test.dart`,
  `test/recipes/view/recipes_page_test.dart` and `test/recipes/bloc/recipes_bloc_test.dart`;
  mocktail returns null for an unstubbed `String` getter and the bloc would throw.
- [ ] **`lib/recipes/widgets/recipe_image.dart`**: `RecipeImage` as specified, exported from
  the widgets barrel.
- [ ] **`RecipeTile`**: gains `String? imagePath`; its prefix becomes
  `RecipeImage(excludeFromSemantics: true)`. `_RecipeListTile` passes
  `state.imagePath(recipe.imageFileName)`.
- [ ] **`RecipeDetailsPage`**: the 120 image becomes `RecipeImage(size: 120)` from the live
  recipe it already watches, labelled `recipePhotoLabel(name)`.
- [ ] **`RecipePlaceholderImage`**: drop the doc comment's "until image picking ships".
- [ ] Add `recipePhotoLabel` ("Photo of {recipe}") to `app_en.arb`, with its `@` block.
- [ ] Tests:
  - **`recipes_state_test.dart`**: `imagePath` returns null without a file name or without a
    directory, and joins the two otherwise.
  - **`recipes_bloc_test.dart`**: the initial state carries the repository's directory.
  - **`recipe_image_test.dart`**, writing a real 1×1 PNG to a temp dir (file I/O inside
    `tester.runAsync`):
    - A null path shows the placeholder.
    - A valid file shows a clipped `Image` with `BoxFit.cover` and the given label.
    - With `excludeFromSemantics`, the photo contributes no label.
    - A missing file and a corrupt file fall back to the placeholder labelled "No photo yet".
  - **`recipe_tile_test.dart`**: with an image path, the tile shows `RecipeImage`; tapping the
    prefix opens the recipe, and Tab reaches the tile once (`list-items`).
  - **`recipe_details_page_test.dart`**: details shows the photo, labelled "Photo of
    Negroni", when the recipe has one.

#### Phase 3: Edit the photo

- [ ] Add `image_picker` to the root `pubspec.yaml`.
- [ ] **iOS**: add `NSCameraUsageDescription` ("Membar uses the camera to take a cover photo
  for a recipe.") and `NSPhotoLibraryUsageDescription` ("Membar lets you pick a cover photo
  for a recipe from your library.") to `ios/Runner/Info.plist`.
- [ ] **`App`**: take `required ImagePicker imagePicker` and provide it; each `main_*.dart`
  passes `ImagePicker()`. `pumpApp` gains an optional `imagePicker`.
- [ ] **`RecipesRecipeSaved`** gains `String? imageSourcePath` (in `props`, with the
  precedence rule in its doc), and `_onRecipeSaved` passes it to `saveRecipe`.
- [ ] **`lib/recipes/cubit/recipe_cover_cubit.dart`** (+ state): `RecipeCoverCubit` as
  specified. `RecipeEditorPage.route` provides it next to `RecipesBloc`.
- [ ] **`lib/recipes/widgets/photo_source_sheet.dart`**: `showPhotoSourceSheet(context)`
  returns `ImageSource?` through `showFSheet` with an `FItemGroup` of "Take photo" and
  "Choose from library".
- [ ] **`lib/recipes/widgets/recipe_cover_field.dart`**: reads `RecipeCoverCubit` and the
  `RecipesBloc` state. It shows `RecipeImage(size: 120)` of `pickedPath ??
  imagePath(keptFileName)` (or a progress indicator
  while picking), Add or Change and Remove as `FButton`s (disabled while picking or saving),
  and the failure as a `FailureBanner`. Add and Change open the source sheet, then call
  `pick`.
- [ ] **`RecipeEditorPage`**:
  - Places `RecipeCoverField` between the save `FailureBanner` and the name field.
  - Disables Save while the cubit is `picking`.
  - `_buildRecipe` passes `imageFileName: cover.keptFileName`; `_save` sends
    `RecipesRecipeSaved(recipe, imageSourcePath: cover.pickedPath)`.
  - `_snapshot()` includes the kept name and the picked path.
- [ ] Strings, each with an `@` description block: `recipeEditorPhotoAdd`,
  `recipeEditorPhotoChange`, `recipeEditorPhotoRemove`, `recipeEditorPhotoPreviewLabel`
  ("Cover photo"), `recipePhotoSourceTitle`, `recipePhotoSourceCamera`,
  `recipePhotoSourceGallery`, `recipeEditorPhotoAccessDenied`, `recipeEditorPhotoFailure`.
- [ ] **`docs/known-issues.md`**, four entries:
  - **"Photo files can outlive their recipes"**: a crash between the copy and the JSON write,
    a schema reseed, a corrupt-blob recovery or a failed delete leaves files no recipe names.
    Closing it: a startup sweep against the first snapshot.
  - **"Photos are not in Android cloud backup"**: excluded to keep the backup under 25 MB, so
    an Android restore shows placeholders; iOS backs them up. Closing it: one policy for both
    platforms, such as a size-capped export.
  - **"Cover photos are center-cropped, not framed"**: closing it means a square-crop step
    such as `image_cropper`.
  - **"A camera capture is lost if Android kills the app"**: `retrieveLostData` is not
    handled, because the editor state dies with the app. Closing it means restoring the
    editor too.
- [ ] Tests:
  - **`recipe_cover_cubit_test.dart`** (blocTest, mock `ImagePicker`,
    `registerFallbackValue(ImageSource.camera)`):
    - The initial state carries the kept name.
    - `pick` emits `picking` and then the picked path, calling `pickImage` with `maxWidth:
      1600, maxHeight: 1600, imageQuality: 85` and the chosen source.
    - A `null` result returns to idle with the state unchanged.
    - `camera_access_denied` and `photo_access_denied` emit `accessDenied`;
      `no_available_camera` emits `other`.
    - A successful pick after a failure clears it; `remove` clears the name, the path and the
      failure.
  - **`recipes_bloc_test.dart`**: the saved event forwards `imageSourcePath`.
  - **`photo_source_sheet_test.dart`**: each item pops its source; dismissing returns null.
  - **`recipe_cover_field_test.dart`** (mock cubit): Add without a photo; Change and Remove
    with one; the progress indicator and disabled buttons while picking; disabled buttons
    while saving; each failure's text.
  - **`recipe_editor_page_test.dart`** (mock `ImagePicker` through `pumpApp`):
    - Add → Take photo → the picked file shows in the preview, and Save sends its path.
    - Save is disabled while a delayed `pickImage` future is pending.
    - Editing a recipe with a photo shows it; Remove then Save sends `imageFileName: null`;
      an untouched save keeps the name and sends no path.
    - After a failed save, the pick survives, and Save sends the same path again.
    - A picked photo makes back show the discard dialog.
  - **`app_test.dart`**: `App` builds with the injected picker.

## Technical Considerations

- **Layering.** `lib/` reaches photo files only through `RecipesState` and the repository. A
  grep keeps `recipe_image_store` and `path_provider` out of `lib/recipes` and `lib/app`, and
  the repository barrel exports nothing from the store.
- **A save without `imageFileName` deletes the photo.** The repository reads a null name on
  an existing recipe as Remove, so every path that saves a recipe must carry the field. Today
  the editor is the only caller of `RecipesRecipeSaved`, and `Recipe` is constructed in four
  places: the editor, `_stripped`, `_conformed` (both covered by tests in Phase 1) and the
  starter import (new recipes only). A future save path must copy the field through
  `withImageFileName` or the constructor.
- **Storage cost.** About 200–400 KB per photo. The recipes JSON grows by one short string
  per recipe, so `shared_preferences` writes stay small.
- **Picker scratch files.** `image_picker` leaves its resized copy in the app's cache or tmp
  folder; the OS purges those, so the plan leaves them alone.
- **EXIF orientation.** Both platforms keep rotation as an EXIF tag rather than rotating
  pixels. The device check confirms a portrait shot displays upright.
- **Privacy.** Photos stay in the app sandbox, and only iOS backup copies them off the
  device. Android declares no `CAMERA` or storage permission.
- **New third-party dependencies:** `image_picker` and `path_provider` (app), `path` and `uuid`
  (store; `uuid` is already used by `recipes_api`). All are BSD-3 or MIT; the license-check
  workflow runs on the root pubspec change.

## Implementation Phases

### Phase 1: Image store and repository

- **Status:** Done
- **Scope:** `Recipe.imageFileName`, the `recipe_image_store` package, the repository's
  write order and discards, the `main_*.dart` wiring, the Android backup rules and the CI job.
  Nothing in the UI uses it yet.
- **Files touched:** `packages/recipes_api/lib/src/models/recipe{,.g}.dart`, `packages/local_storage_recipes_api/lib/src/local_storage_recipes_api.dart`, `packages/recipe_image_store/**`, `packages/recipes_repository/**`, `pubspec.yaml`, `lib/main_*.dart`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/*`, `.github/workflows/main.yaml`, matching tests
- **Acceptance criteria:** The four touched packages pass analysis and tests at 100%; the app
  still passes at 100%.
- **Validation:** `(cd packages/recipes_api && dart run build_runner build --delete-conflicting-outputs && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/local_storage_recipes_api && flutter analyze && very_good test --coverage --min-coverage 100) && (cd packages/recipe_image_store && dart pub get && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/recipes_repository && dart pub get && dart analyze && very_good test --coverage --min-coverage 100) && flutter pub get && flutter analyze && very_good test --coverage --min-coverage 100`

### Phase 2: Show the photo

- **Status:** Done
- **Scope:** `RecipesState.imageDirectory`, the `RecipeImage` widget, and the photo on the list
  tile and on details, with the placeholder fallback.
- **Files touched:** `lib/recipes/bloc/recipes_{bloc,state}.dart`, `lib/recipes/widgets/{recipe_image,recipe_tile,recipe_placeholder_image,widgets}.dart`, `lib/recipes/view/{recipes_view,recipe_details_page}.dart`, `lib/l10n/arb/app_en.arb`, `test/app/view/app_test.dart`, `test/recipes/**`
- **Acceptance criteria:** A recipe with a readable file shows it; a missing or corrupt file
  shows the placeholder. Coverage is 100%.
- **Validation:** `flutter gen-l10n && flutter analyze && (echo N | flutter pub run bloc_tools:bloc lint .) && very_good test --coverage --min-coverage 100`

### Phase 3: Edit the photo

- **Status:** Done
- **Scope:** `image_picker`, the iOS usage strings, the injected picker, `RecipeCoverCubit`,
  the editor's cover control and source sheet, the saved event's source path, and the
  known-issues entries.
- **Files touched:** `pubspec.yaml`, `ios/Runner/Info.plist`, `lib/main_*.dart`, `lib/app/view/app.dart`, `lib/recipes/bloc/recipes_{bloc,event}.dart`, `lib/recipes/cubit/recipe_cover_{cubit,state}.dart`, `lib/recipes/view/recipe_editor_page.dart`, `lib/recipes/widgets/{recipe_cover_field,photo_source_sheet,widgets}.dart`, `lib/l10n/arb/app_en.arb`, `test/helpers/pump_app.dart`, `test/app/**`, `test/recipes/**`, `docs/known-issues.md`
- **Acceptance criteria:** Add, Change, Remove, Cancel, the pick-in-progress lock and both
  error paths behave as specified in tests, and the device check passes.
- **Validation:** the full VERIFICATION COMMAND, then the manual device check in Success
  Criteria.

## Success Criteria

```success-criteria
GOAL: A recipe can carry one optional cover photo, taken with the camera or picked from the gallery in the recipe editor, stored as a downscaled file in the app's support directory and shown center-filled on the list tile and recipe details, with the placeholder as the fallback for no photo or an unreadable file.

SUCCESS CRITERIA:
- Localized strings generate and the app analyzes cleanly | verify: flutter pub get && flutter gen-l10n && flutter analyze
- Code is formatted | verify: dart format --output=none --set-exit-if-changed .
- Bloc lints pass | verify: echo N | flutter pub run bloc_tools:bloc lint .
- App tests pass at 100% coverage, covering every case in the phases' test lists | verify: very_good test --coverage --min-coverage 100
- The data packages pass at 100% coverage | verify: (cd packages/recipes_api && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/local_storage_recipes_api && flutter analyze && very_good test --coverage --min-coverage 100) && (cd packages/recipe_image_store && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/recipes_repository && dart analyze && very_good test --coverage --min-coverage 100)
- The schema version is unchanged, so no user data is reseeded | verify: grep -q "kSchemaVersion = 5;" packages/local_storage_recipes_api/lib/src/local_storage_recipes_api.dart
- The app reaches photo files only through the repository and RecipesState | verify: ! grep -rqE "package:recipe_image_store|package:path_provider" lib/recipes lib/app && ! grep -q "recipe_image_store" packages/recipes_repository/lib/recipes_repository.dart
- iOS declares both usage strings | verify: grep -q NSCameraUsageDescription ios/Runner/Info.plist && grep -q NSPhotoLibraryUsageDescription ios/Runner/Info.plist
- Android excludes photos from cloud backup and declares no camera permission | verify: grep -q 'path="recipe_images/"' android/app/src/main/res/xml/data_extraction_rules.xml && grep -q 'path="recipe_images/"' android/app/src/main/res/xml/backup_rules.xml && ! grep -q "android.permission.CAMERA" android/app/src/main/AndroidManifest.xml
- The feature works end to end on devices | verify: manual 1) on an iPhone and an Android phone, run `flutter run --flavor development --target lib/main_development.dart` 2) edit a recipe, tap Add photo → Take photo, allow camera access, shoot a portrait photo, and confirm the preview is upright 3) save and confirm the list tile and details show the photo, center-filled with rounded corners 4) edit again, Change photo → Choose from library, pick a landscape photo, then go back and Discard; confirm the old photo still shows 5) edit, Remove photo, save; confirm the placeholder returns 6) on iOS, deny camera access in Settings, tap Take photo, and confirm the inline "Allow access in Settings" message; confirm Save still works 7) kill and relaunch; confirm photos persist 8) delete a recipe with a photo and a library with photos; confirm with Xcode's container download or `adb shell run-as cz.witwash.membar.dev ls files/recipe_images` that their files are gone 9) with VoiceOver or TalkBack, confirm a tile with a photo reads "Negroni" with no "Photo of", details reads "Photo of Negroni", the editor preview reads "Cover photo", and the buttons read Add photo, Change photo and Remove photo

NON-GOALS:
- Cropping or framing a photo
- More than one photo per recipe, or photos for steps
- Photos for starter or catalog recipes
- An orphan-file sweep
- Excluding photos from iOS backup
- Recovering a capture after Android kills the app
- Editing the photo outside the recipe editor
- A button that opens the system Settings

VERIFICATION COMMAND: flutter pub get && flutter gen-l10n && flutter analyze && dart format --output=none --set-exit-if-changed . && (echo N | flutter pub run bloc_tools:bloc lint .) && very_good test --coverage --min-coverage 100 && (cd packages/recipes_api && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/local_storage_recipes_api && flutter analyze && very_good test --coverage --min-coverage 100) && (cd packages/recipe_image_store && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/recipes_repository && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/cover_photo_picker && flutter analyze && very_good test --coverage --min-coverage 100) && grep -q "kSchemaVersion = 5;" packages/local_storage_recipes_api/lib/src/local_storage_recipes_api.dart && ! grep -rqE "package:recipe_image_store|package:path_provider" lib/recipes lib/app && ! grep -q "recipe_image_store" packages/recipes_repository/lib/recipes_repository.dart && grep -q NSCameraUsageDescription ios/Runner/Info.plist && grep -q NSPhotoLibraryUsageDescription ios/Runner/Info.plist && grep -q 'path="recipe_images/"' android/app/src/main/res/xml/data_extraction_rules.xml && grep -q 'path="recipe_images/"' android/app/src/main/res/xml/backup_rules.xml && ! grep -q "android.permission.CAMERA" android/app/src/main/AndroidManifest.xml
```

## Success Metrics

- Recipes with photos are found in the list by eye, without reading names.
- Each stored photo is under 500 KB.
- No crash or broken-image icon after deleting files by hand or restoring a backup.

## Dependencies & Risks

- **Android cloud backup cap.** Mitigated by excluding `recipe_images/`; known issues records
  the trade-off.
- **EXIF orientation.** Flutter's decoder is expected to honour it; the device check confirms
  it. If not, rotate at pick time before the copy.
- **HEIC on Android 8 and below.** `image_picker` cannot resize it there; the pick may fail
  and shows the generic error.
- **A delete and a save of the same recipe racing.** `RecipesBloc` serializes each event
  type, but two types can interleave; the worst outcome is an orphan file, which known issues
  covers.

## References & Research

- Placeholder: `lib/recipes/widgets/recipe_placeholder_image.dart:10`; tile
  `lib/recipes/widgets/recipe_tile.dart:31`; details
  `lib/recipes/view/recipe_details_page.dart:106`
- Editor: `lib/recipes/view/recipe_editor_page.dart` (`route` :29, `_save` :310,
  `_buildRecipe` :376, `_snapshot` :422, form column :192, save-disable select :159)
- Save path: `lib/recipes/bloc/recipes_bloc.dart:81`; repository
  `packages/recipes_repository/lib/src/recipes_repository.dart:30`; barrel rule
  `packages/recipes_repository/lib/recipes_repository.dart:9`
- Field-by-field rebuilds: `packages/local_storage_recipes_api/lib/src/local_storage_recipes_api.dart:371` (`_stripped`, called from `deleteIngredient` :171), `:426` (`_conformed`, from `saveLibrary` :227); reseed `:490`
- Sheet pattern: `lib/libraries/widgets/library_delete_sheet.dart:20`; `FItemGroup` usage
  `lib/recipes/widgets/library_switcher.dart:40`
- Plugin injection precedent: `lib/main_development.dart`, `packages/starter_recipes/lib/src/starter_recipes_loader.dart:12`
- List-item rule: `.claude/skills/list-items/SKILL.md`
- `image_picker` 1.2.4 / `image_picker_ios` 0.8.13+16 / `image_picker_android` 0.8.13+25:
  https://pub.dev/packages/image_picker
- Android photo picker: https://developer.android.com/training/data-storage/shared/photo-picker
- Android Auto Backup (25 MB cap, rules): https://developer.android.com/identity/data/autobackup
- iOS file system and backup: https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html
- `FileImage` caching by path: https://api.flutter.dev/flutter/painting/FileImage-class.html
- Prior plan format: `docs/plan/2026-11-16-feat-add-quiz-stats-and-tailored-decks-plan.md`
