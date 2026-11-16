---
title: "feat: add quiz stats and tailored decks"
type: feat
date: 2026-11-16
---

## feat: add quiz stats and tailored decks - Standard

> Source: `docs/brainstorm/2026-11-16-quiz-stats-brainstorm-doc.md`. Its key decisions are the
> requirement, except where the table below records a change the user approved. This plan
> settles the brainstorm's open questions and the gaps that a user-flow analysis found. It was
> reviewed for simplicity, VGV conventions and scope. It is built in five phases, and each
> phase is one commit that leaves everything green at 100% coverage.

## Overview

The quiz starts remembering. Each recipe's **first answer in a quiz session** is saved as
soon as it is graded. It goes into a per-recipe summary record that holds:

- the last 5 answers
- the lifetime attempts and misses
- when the recipe was last quizzed, derived from the newest answer

A recipe is **problematic** when its last 5 answers contain a miss.

Tapping **Quiz** now opens a **deck picker** sheet. The user chooses one mode (All,
Problematic, Newest or Never quizzed), can narrow it to one optional tag, and sees a count for
each mode. Stats also appear in three other places:

- on recipe details
- as a badge on the list tile of a problematic recipe
- on a stats screen, opened from the picker

## Problem Statement / Motivation

Today a quiz is forgotten when it closes (see `docs/known-issues.md`, "A quiz session is
lost when the user leaves"). The user cannot see which recipes they keep getting wrong, and
cannot drill only those. That loop is the point of this feature. The stats exist mainly to
feed the choice of deck.

## Proposed Solution

### Open questions from the brainstorm, settled here

| Question | Answer |
|---|---|
| Ordering within a deck | **Always shuffled.** `QuizBloc` already shuffles every deck. Ranking matters only on the stats screen. |
| Ranking with little data | **By recent miss rate, then by recent miss count**, both descending. A recipe at 1/1 outranks one at 3/5. Among recipes with equal rates, the one with more evidence ranks first. |
| Empty decks | **The picker shows a count for each mode**, using the chosen tag. Start is disabled at 0. |
| Picker form | **A `showFSheet` bottom sheet** over the recipe list, like the library and ingredient sheets. |
| Stats for deleted recipes | **Filtered on read.** Every surface iterates the current recipes and looks up their stats, so orphans never show. Nothing deletes them, and known issues records this. |
| Stats screen scope | **The active library**, matching the decks. |
| Entry point to the stats screen | **A "View stats" link in the deck picker.** The recipe header keeps its three actions. |
| `createdAt` for bulk imports | **No longer needed.** *This changes the brainstorm, with the user's approval.* Newest uses the stored insertion order, so there is no `createdAt`, no `kSchemaVersion` bump and no reseed. |
| Swipe handler wiring | **`QuizBloc` takes `QuizStatsRepository`** from `RepositoryProvider`, as the known-issues entry anticipated. The old check "the quiz persists nothing" becomes "the quiz reaches no data package". |

### Decisions made in this plan

- **Newest is the last 10 recipes in stored order.**
  - `LocalStorageRecipesApi` already appends new recipes and imports, and replaces an edit in
    place. `deleteRecipe`, `_stripped`, `_conformed` and `deleteLibrary` all keep the order.
  - This plan makes that order a contract. `RecipesSnapshot.recipes` and `RecipesApi.watch`
    are documented as *in creation order*, and tests pin it.
  - A new `RecipesState.libraryRecipes` getter returns the active library's recipes in that
    order. `quizDeck`, the stats screen, `visibleRecipes`, `libraryTags` and `_RecipeList` all
    read it, so nothing can accidentally pass in the name-sorted `visibleRecipes`.
  - A bulk import keeps its import order for free. Because Newest needs no schema work, it
    moves from the Extras slice into the picker phase.
- **"First answer in a session" means "graded in the first pass".** A retry pass contains
  only recipes the first pass already graded. So `QuizBloc` records exactly when `passStart ==
  0`, and needs no per-recipe bookkeeping.
- **Recording never blocks the quiz.**
  - The grade is emitted first, then the save is awaited.
  - A `QuizStatsPersistenceException` is caught and passed to `addError`, where
    `TalkerBlocObserver` logs it. Any other error propagates, as in `RecipesBloc`.
  - There is no user-facing failure UI. A failed local write is rare, and the user could not
    act on it.
  - The stats api serializes writes, like the recipes api, so fast grading cannot drop a
    record.
- **`QuizStatsBloc` lives beside `RecipesBloc`.** `RecipesPage` creates both with
  `MultiBlocProvider`. The routes that need stats re-provide it, just as they re-provide
  `RecipesBloc`: `RecipeDetailsPage.route`, `showQuizDeckSheet` and `QuizStatsPage.route`.
  `App` adds only the repository.
- **`QuizStatsState` holds only `stats`** (`Map<String, RecipeStats>`, empty by default) and
  has `statsFor(id)`. The local api is seeded synchronously, so loading lasts a microtask.
  Every surface treats the initial empty map as "no stats yet", and there is no loading or
  failure gating.
- **Deck selection is a pure function.** `quizDeck({libraryRecipes, stats, mode, tag})` lives in
  a new `lib/quiz/models/` folder. The picker calls it once per mode to show the counts, and
  tests cover it without widgets. The mode and the tag are short-lived UI state, so they live
  in the sheet's `State`, not in a cubit. A cubit would have to copy state from two blocs.
- **Tag matching** works on a single tag from `RecipesState.libraryTags`. It ignores case, using
  the same folding as `visibleRecipes`. "Any tag" means the whole library.
- **The sheet hands off cleanly.** Start and View stats capture the navigator, pop the sheet,
  and then push. Returning from the quiz or from stats therefore lands on the list.
- **The picker always opens on All with no tag.** It is not seeded from the list's
  multi-tag filter, and it does not remember the last choice.
- **The leave dialog's description changes** from "Your progress in this pass will be lost." to
  "Your answers so far are saved. The rest of this pass is skipped."
- **Display formats:**
  - Recent answers run oldest to newest, left to right, with one semantics label.
  - The miss rate reads "N of last M missed", where M is at most 5.
  - The last-quizzed date uses the `DateTime` placeholder with `yMMMd`.
  - Accuracy uses a `double` placeholder with `"format": "percentPattern"`.
- **Stats-screen rows are not tappable, and there is no "Drill" button.** The picker is one
  back away.
- **The stats store has no schema version.** It uses one key. A missing or corrupt blob
  recovers as empty and is reported through `onRecoveryError`, which goes to logs only,
  following the recipes api.

### Architecture

```mermaid
flowchart LR
  subgraph packages
    QSA[quiz_stats_api<br/>CardOutcome, RecentAnswer,<br/>RecipeStats, QuizStatsApi]
    LS[local_storage_quiz_stats_api] --> QSA
    QSR[quiz_stats_repository] --> QSA
  end
  APP[App<br/>RepositoryProvider] --> QSR
  RP[RecipesPage<br/>RecipesBloc + QuizStatsBloc] --> RV[RecipesView<br/>Quiz button, tile badge]
  RV -- "showQuizDeckSheet(bloc, statsBloc)" --> DS[QuizDeckSheet<br/>mode, tag, counts]
  DS -- "QuizPage.route(bloc, recipes: deck)" --> QB[QuizBloc] -- "record(outcome), first pass only" --> QSR
  DS -- "QuizStatsPage.route(bloc, statsBloc)" --> SP[QuizStatsPage]
  RV -- "RecipeDetailsPage.route(bloc, statsBloc, …)" --> DP[RecipeDetailsPage<br/>RecipeStatsSection]
  QSB[QuizStatsBloc] -- watch --> QSR
```

### Data model

```mermaid
erDiagram
  RecipeStats ||--o{ RecentAnswer : "recent (≤5, oldest first)"
  RecipeStats }o--|| Recipe : "recipeId (no FK; orphans filtered on read)"
  CardOutcome }o--|| Recipe : "recipeId (input to record; not stored)"
  RecipeStats {
    string recipeId
    int attempts
    int misses
  }
  RecentAnswer {
    bool remembered
    DateTime answeredAt
  }
  CardOutcome {
    string recipeId
    bool remembered
    DateTime answeredAt
  }
```

`RecipeStats` and `RecentAnswer` are `@JsonSerializable()` and `Equatable`. `CardOutcome` is
`Equatable` only, because it is never stored.

```dart
// RecipeStats
static const kRecentWindow = 5;
RecipeStats recorded(CardOutcome outcome); // append, keep the last 5, attempts+1, misses+(missed ? 1 : 0)
int get recentMisses;
double get recentMissRate;   // 0 when recent is empty
bool get isProblematic;      // recentMisses > 0
DateTime? get lastQuizzedAt; // recent.lastOrNull?.answeredAt
static int compareByTrouble(RecipeStats a, RecipeStats b); // rate desc, then recentMisses desc

// QuizStatsApi
Stream<Map<String, RecipeStats>> watch(); // keyed by recipeId, unmodifiable
Future<void> record(CardOutcome outcome); // throws QuizStatsPersistenceException
Future<void> close();                     // tests only, like RecipesApi.close
```

### Layout

```
packages/quiz_stats_api/                # pure Dart; mirrors recipes_api (build.yaml, analysis_options excluding *.g.dart)
  lib/src/models/{card_outcome,recent_answer,recipe_stats}.dart
  lib/src/quiz_stats_api.dart           # QuizStatsApi, QuizStatsPersistenceException
packages/local_storage_quiz_stats_api/  # Flutter; shared_preferences, rxdart
packages/quiz_stats_repository/         # pure Dart; re-exports models + exception, never QuizStatsApi
lib/quiz_stats/
  quiz_stats.dart
  bloc/quiz_stats_bloc.dart (+ event, state)
  view/quiz_stats_page.dart             # route 'quiz-stats'
  widgets/recipe_stats_section.dart
lib/quiz/
  models/quiz_deck.dart                 # new folder: QuizDeckMode, kNewestDeckSize, quizDeck()
  widgets/quiz_deck_sheet.dart          # showQuizDeckSheet
```

### Tasks

#### Phase 1: Stats packages

- [ ] **`quiz_stats_api`**:
  - Mirror the `pubspec.yaml`, `build.yaml`, `analysis_options.yaml` and `README.md` of
    `packages/recipes_api`, without `uuid`.
  - Move `CardOutcome` here verbatim from `lib/quiz/bloc/card_outcome.dart`, and update its
    doc. The app copy is deleted in phase 2.
  - Add `RecentAnswer` and `RecipeStats` as specified, then run `build_runner`.
  - Add `QuizStatsApi` and `QuizStatsPersistenceException`, following `RecipesApi` and
    `RecipesPersistenceException`.
- [ ] **`local_storage_quiz_stats_api`**: `LocalStorageQuizStatsApi({required plugin,
  onRecoveryError = debugPrint})`.
  - Mirror the `pubspec.yaml` of `local_storage_recipes_api`. Reuse its patterns:
    `_serialized`, `_write`, `_decodeList` and `BehaviorSubject.seeded`.
  - Store the records under `@visibleForTesting static const kStatsKey = '__quiz_stats_key__'`
    as a JSON list.
  - `record` reads the current record, applies `recorded`, rewrites the key and emits.
- [ ] **`quiz_stats_repository`**: `QuizStatsRepository({required QuizStatsApi quizStatsApi})`
  exposes `watch`, `record` and `close`.
  - The barrel re-exports `CardOutcome`, `RecentAnswer`, `RecipeStats` and
    `QuizStatsPersistenceException`.
  - The barrel carries the same comment as the `recipes_repository` barrel, explaining why
    `QuizStatsApi` is not exported.
- [ ] Add CI jobs to `.github/workflows/main.yaml`:
  - `build-quiz-stats-api` and `build-quiz-stats-repository`, using `dart_package.yml`.
  - `build-local-storage-quiz-stats-api`, using `flutter_package.yml` on `3.47.x`.
- [ ] Tests:
  - **Models:**
    - A JSON round-trip for `RecentAnswer` and for `RecipeStats`.
    - `CardOutcome` props.
    - `recorded`:
      - An empty record gains its first answer.
      - Past 5 answers, the oldest is dropped.
      - Lifetime counts keep growing past the window.
      - Only a miss bumps `misses`.
    - `recentMissRate`, `isProblematic` and `lastQuizzedAt`, on an empty record and on a full
      one.
    - A miss that slides out of the window clears `isProblematic`.
    - `compareByTrouble`: 1/1 ranks above 3/5, 2/5 above 1/5, and at an equal rate, more
      misses rank first.
  - **Local storage**, using `_FailingStore` as `local_storage_recipes_api_test.dart` does:
    - It restores an empty, a stored and a corrupt blob. Only the corrupt one is reported.
    - `record` persists and emits.
    - Two overlapping `record`s for the same recipe both land.
    - A write that returns false or throws raises `QuizStatsPersistenceException` and emits
      nothing.
    - `close` closes the stream.
  - **Repository:** each method delegates to a mocktail `QuizStatsApi`.

#### Phase 2: Record and details stats

- [ ] Add path dependencies on `quiz_stats_repository` and `local_storage_quiz_stats_api` to the
  root `pubspec.yaml`.
- [ ] In `lib/main_{development,staging,production}.dart`:
  - Build `QuizStatsRepository(quizStatsApi: LocalStorageQuizStatsApi(plugin: <same prefs>,
    onRecoveryError: talker.storage))`.
  - `App` takes it as `required quizStatsRepository` and adds a `RepositoryProvider.value`.
- [ ] Add `lib/quiz_stats/bloc/`:
  - `QuizStatsBloc({required QuizStatsRepository quizStatsRepository})`.
  - `QuizStatsSubscriptionRequested` handled with `emit.forEach` and `restartable()`, as
    `RecipesSubscriptionRequested` does.
  - `QuizStatsState(stats)`, with `statsFor(id)`.
- [ ] `RecipesPage` uses a `MultiBlocProvider` to create `RecipesBloc` and `QuizStatsBloc`,
  each subscribed. Update its doc comment.
- [ ] Changes to `QuizBloc`:
  - It takes `required QuizStatsRepository quizStatsRepository`.
  - `_onCardGraded` emits as it does today. Then, when `passStart == 0`, it awaits
    `record(outcome)`.
  - On a `QuizStatsPersistenceException` it calls `addError(error, stack)` only.
- [ ] Delete `lib/quiz/bloc/card_outcome.dart` and `test/quiz/bloc/card_outcome_test.dart`.
  `lib/quiz` then imports `CardOutcome` from `quiz_stats_repository`.
- [ ] `QuizPage.route` creates `QuizBloc(recipes:, quizStatsRepository: context.read())`.
- [ ] Change the `quizLeaveDescription` value to "Your answers so far are saved. The rest of
  this pass is skipped."
- [ ] `RecipeDetailsPage.route` takes `statsBloc` and re-provides it. Update its one caller in
  `recipes_view.dart`.
- [ ] Add `lib/quiz_stats/widgets/recipe_stats_section.dart`: `RecipeStatsSection(recipeId)`.
  It is titled `recipeStatsSectionTitle`, built from the shared `RecipeSectionTitle`, and spaced
  with `AppSpacing`. It must not copy the private `_Section` styling.
  - **With no record:** a muted `recipeStatsNeverQuizzed` line ("Not quizzed yet").
  - **With a record**, it shows:
    - The recent answers as `FLucideIcons.check` and `FLucideIcons.x` icons, oldest first,
      inside `Semantics(label: recipeStatsRecentSemantics(...))`.
    - `recipeStatsRecentMisses(misses, count)`.
    - `recipeStatsLifetime(attempts, misses)`.
    - `recipeStatsLastQuizzed(date)`.
  - The details page places the section after Notes.
- [ ] Strings go in `app_en.arb`. Every key and placeholder gets an `@` description, and
  plurals use the ICU form, following `quizSummaryAllRemembered`.
- [ ] `test/helpers/pump_app.dart`:
  - Add an optional `quizStatsRepository`, placed above `MaterialApp`.
  - Add an optional `quizStatsBloc`, which wraps `home` the same way `recipesBloc` does.
- [ ] Update `docs/known-issues.md`:
  - Rewrite "A quiz session is lost when the user leaves" as **"An unfinished quiz cannot be
    resumed"**. Graded answers persist; the position in the pass and the retry state do not.
  - Add **"Stats outlive the recipes they describe"**. Deleting a recipe or a library, or
    reseeding, leaves orphan records. They are filtered on read. Closing this means pruning
    the stats against the recipes snapshot.
- [ ] Tests:
  - **`quiz_stats_bloc_test.dart`**:
    - The bloc emits the stats from the repository stream.
    - `statsFor` returns a recipe's record, and null for a recipe with none.
  - **`quiz_bloc_test.dart`**:
    - A first-pass grade calls `record` with the exact outcome.
    - Retry-pass grades never call `record`.
    - **The grade is emitted before the save resolves.** Use a `Completer`-backed `record`.
    - A `QuizStatsPersistenceException` reaches `onError`, and the quiz still advances.
    - Closing the bloc while `record` is in flight neither throws nor emits.
    - Every test that builds a real `QuizBloc` passes a mock repository.
  - **`quiz_page_test.dart`**: the page reads the repository from context.
  - **`quiz_view_test.dart`**: the leave dialog shows the new text.
  - **`recipes_page_test.dart`**: the page provides both blocs.
  - **`app_test.dart`**: the app provides the repository.
  - **`recipe_stats_section_test.dart`**:
    - A recipe with no record shows the never-quizzed line.
    - Partial (2) and full (5) windows show the icons oldest first, with the semantics
      label.
    - Lifetime counts beyond the window.
    - The date format.
  - **`recipe_details_page_test.dart`**: the section renders. The existing cases pass with a
    `QuizStatsBloc` mock.
  - **`recipes_view_test.dart`**: opening details re-provides the stats bloc.

#### Phase 3: Drill (deck picker)

- [ ] Document the creation-order contract:
  - `RecipesSnapshot.recipes` becomes "every recipe across all libraries, in creation order".
  - Add the same sentence to `RecipesApi.watch`.
  - New `local_storage_recipes_api` tests pin it. None exists yet. A new recipe appends, an
    edit keeps its position, and an import appends in import order.
- [ ] Add `RecipesState.libraryRecipes`: the active library's recipes in creation order.
  `visibleRecipes`, `libraryTags` and `_RecipeList` use it in place of their inline filters.
- [ ] Add `lib/quiz/models/quiz_deck.dart`:
  - `enum QuizDeckMode { all, problematic, newest, neverQuizzed }` and
    `const kNewestDeckSize = 10`.
  - `quizDeck(...)` first filters by tag, then applies the mode:

    | Mode | Keeps |
    |---|---|
    | All | everything |
    | Problematic | recipes whose stats say `isProblematic` |
    | Newest | the last `kNewestDeckSize` recipes |
    | Never quizzed | recipes with no stats record |
- [ ] Add `lib/quiz/widgets/quiz_deck_sheet.dart`:
  `showQuizDeckSheet(context, {required RecipesBloc bloc, required QuizStatsBloc statsBloc})`.
  - It uses `showFSheet` and re-provides both blocs. The body is a `StatefulWidget` holding
    the mode and the tag, starting at All with no tag.
  - **A mode list.** Each mode is a radio-style selectable row, with the selected state
    exposed to semantics. The row shows the mode's label and its `quizDeck` count, and the
    count is part of the row's semantics label.
  - **A tag picker.** `FSelect<String?>` offering "Any tag" plus `libraryTags`, shown only
    when the library has tags.
  - **`quizDeckStartLabel`.** Disabled at count 0. It captures the navigator, pops the
    sheet, and pushes `QuizPage.route(bloc:, recipes: deck)`.
- [ ] `_QuizButton` in `recipes_view.dart` opens the sheet.
- [ ] Add the strings `quizDeckTitle`, the four mode labels, `quizDeckModeCount` (plural),
  `quizDeckTagLabel`, `quizDeckAnyTag` and `quizDeckStartLabel`.
- [ ] Tests:
  - **`recipes_state_test.dart`** or the bloc test: `libraryRecipes` keeps the stored order
    and excludes other libraries.
  - **`quiz_deck_test.dart`**:
    - Every mode, with and without a tag.
    - The tag is applied before Newest: the result is the 10 newest gin recipes, not the gin
      recipes among the 10 newest.
    - A library with fewer than 10 recipes.
    - Tag case is ignored.
    - Orphan stats are ignored.
    - A miss that has slid out of the window no longer counts as problematic.
  - **`quiz_deck_sheet_test.dart`**:
    - The counts update as the tag changes.
    - Start is disabled at 0.
    - Start closes the sheet and pushes `quiz` with the deck, and popping the quiz lands on
      the list.
    - The tag select is hidden when the library has no tags.
    - Each mode row's semantics label includes its count.
  - **`recipes_view_test.dart`**: the Quiz button opens the sheet. The old case "pushes
    `quiz` with every recipe" moves to the sheet test.

#### Phase 4: Extras (list badge and stats screen)

- [ ] `RecipeTile` gains `bool problematic = false`. When it is true, the tile gets the suffix
  `FBadge(variant: destructive)` labelled `recipeProblematicBadge` ("Needs practice").
  `_RecipeList` passes `statsFor(id)?.isProblematic ?? false`.
- [ ] Add `lib/quiz_stats/view/quiz_stats_page.dart`. Its route is
  `QuizStatsPage.route(bloc:, statsBloc:)`, named `quiz-stats`, with a nested header. It covers
  the `libraryRecipes` and shows:
  - **Accuracy.** `quizStatsAccuracy(double)` in `percentPattern`: lifetime remembered over
    lifetime attempts. With no attempts it shows `quizStatsNoAttempts`.
  - **Never quizzed.** `quizStatsNeverQuizzed(count)`.
  - **Problematic.** Recipes sorted by `compareByTrouble`, each showing its name and
    `recipeStatsRecentMisses`. When the list is empty it shows `quizStatsNoProblematic`.
- [ ] Add the `quizDeckViewStatsLabel` link to the deck sheet. It captures the navigator, pops
  the sheet, and pushes `QuizStatsPage.route`.
- [ ] Tests:
  - **`recipe_tile_test.dart`**: the badge shows only when `problematic` is true.
  - **`recipes_view_test.dart`**: a problematic recipe's tile shows the badge.
  - **`quiz_stats_page_test.dart`**:
    - Accuracy is computed across all recipes.
    - With no attempts, the screen shows its empty state.
    - Other libraries and orphan records are excluded.
    - The ranking order.
    - An empty problematic list shows its message.
  - **`quiz_deck_sheet_test.dart`**: the link pushes `quiz-stats`.

#### Phase 5: Device check

- [ ] Run the full VERIFICATION COMMAND, then the manual steps in Success Criteria. Fix
  anything found, in this commit.

## Technical Considerations

- **Layering.** `lib/` imports only `quiz_stats_repository`. `QuizStatsApi` never leaks above
  it, which a grep enforces.
- **Write cost.** Each first-pass grade rewrites one blob of at most N recipes × 5 answers. The
  queue serializes the writes.
- **The `SharedPreferences` instance is shared.** The stats key is distinct from every recipes
  key. A recipes reseed leaves its stats behind as orphans, which is accepted (see known
  issues).
- **Stored order is now a contract.** A future remote or sync store must preserve it, or add
  `createdAt` at that point. This is documented on `RecipesSnapshot`.
- **Accessibility.** The recent-answer icons are read through a single label. Mode rows
  expose their selection and their count. A disabled Start keeps its label.
- **No new third-party dependencies.** `rxdart`, `shared_preferences` and `intl` are already in
  the tree. `license_check.yaml` triggers only on the root pubspec, and nothing new is added
  there besides path packages.

## Implementation Phases

### Phase 1: Stats packages

- **Status:** Done
- **Scope:** `quiz_stats_api`, `local_storage_quiz_stats_api` and `quiz_stats_repository`, with
  their CI jobs. Nothing uses them yet.
- **Files touched:** `packages/quiz_stats_api/**`, `packages/local_storage_quiz_stats_api/**`, `packages/quiz_stats_repository/**`, `.github/workflows/main.yaml`
- **Acceptance criteria:** All three packages pass analysis and their tests at 100% coverage.
- **Validation:** `(cd packages/quiz_stats_api && dart pub get && dart run build_runner build --delete-conflicting-outputs && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/local_storage_quiz_stats_api && flutter pub get && flutter analyze && very_good test --coverage --min-coverage 100) && (cd packages/quiz_stats_repository && dart pub get && dart analyze && very_good test --coverage --min-coverage 100)`

### Phase 2: Record and details stats

- **Status:** Not started
- **Scope:** App wiring, `QuizStatsBloc`, first-pass recording in `QuizBloc`, the new leave
  text, the stats section on recipe details, and the known-issues updates.
- **Files touched:** `pubspec.yaml`, `lib/main_*.dart`, `lib/app/view/app.dart`, `lib/recipes/view/{recipes_page,recipes_view,recipe_details_page}.dart`, `lib/quiz_stats/**`, `lib/quiz/bloc/*`, `lib/quiz/view/quiz_page.dart`, `lib/l10n/arb/app_en.arb`, `test/helpers/pump_app.dart`, `test/app/**`, `test/quiz/**`, `test/quiz_stats/**`, `test/recipes/view/*`, `docs/known-issues.md`
- **Acceptance criteria:** First-pass grades persist, and retry-pass grades do not. Recipe
  details show the stats, or "Not quizzed yet". Coverage is 100%.
- **Validation:** the app gates in the VERIFICATION COMMAND, plus `test ! -e lib/quiz/bloc/card_outcome.dart`

### Phase 3: Drill

- **Status:** Not started
- **Scope:** The creation-order contract, `libraryRecipes`, `quizDeck`, and the picker sheet
  with four modes, a tag and counts. The Quiz button opens the sheet.
- **Files touched:** `packages/recipes_api/lib/src/{recipes_api.dart,models/recipes_snapshot.dart}`, `packages/local_storage_recipes_api/test/src/*`, `lib/recipes/bloc/recipes_state.dart`, `lib/recipes/view/recipes_view.dart`, `lib/quiz/models/quiz_deck.dart`, `lib/quiz/widgets/quiz_deck_sheet.dart`, `lib/quiz/quiz.dart`, `lib/l10n/arb/app_en.arb`, `test/quiz/**`, `test/recipes/**`
- **Acceptance criteria:** Each mode and tag combination builds the right deck, and Start is
  disabled at 0. The app and `local_storage_recipes_api` stay at 100% coverage.
- **Validation:** the app gates, plus `(cd packages/local_storage_recipes_api && very_good test --coverage --min-coverage 100)`

### Phase 4: Extras

- **Status:** Not started
- **Scope:** The problematic badge on list tiles, the stats screen, and the picker's link to
  it.
- **Files touched:** `lib/recipes/widgets/recipe_tile.dart`, `lib/recipes/view/recipes_view.dart`, `lib/quiz_stats/view/quiz_stats_page.dart`, `lib/quiz_stats/quiz_stats.dart`, `lib/quiz/widgets/quiz_deck_sheet.dart`, `lib/l10n/arb/app_en.arb`, `test/recipes/**`, `test/quiz_stats/view/*`, `test/quiz/widgets/quiz_deck_sheet_test.dart`
- **Acceptance criteria:** The badge and the stats screen behave as specified. Coverage is
  100%.
- **Validation:** the full VERIFICATION COMMAND.

### Phase 5: Device check

- **Status:** Not started
- **Scope:** End-to-end manual verification on a device, plus any fixes it turns up.
- **Files touched:** whatever the fixes need
- **Acceptance criteria:** Every manual step passes.
- **Validation:** manual (see the Success Criteria).

## Success Criteria

```success-criteria
GOAL: Each recipe's first answer per quiz session is persisted as a bounded per-recipe record. The user can see recent and lifetime stats on recipe details, spot problematic recipes by a list badge and on a stats screen, and start a quiz from a picker sheet. The picker offers All, Problematic, Newest or Never quizzed, optionally narrowed to one tag, within the active library.

SUCCESS CRITERIA:
- Localized strings generate and the app analyzes cleanly | verify: flutter pub get && flutter gen-l10n && flutter analyze
- Code is formatted | verify: dart format --output=none --set-exit-if-changed .
- Bloc lints pass | verify: echo N | flutter pub run bloc_tools:bloc lint .
- App tests pass at 100% coverage, covering every case in the phases' test lists | verify: very_good test --coverage --min-coverage 100
- The three stats packages pass at 100% coverage | verify: (cd packages/quiz_stats_api && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/local_storage_quiz_stats_api && flutter analyze && very_good test --coverage --min-coverage 100) && (cd packages/quiz_stats_repository && dart analyze && very_good test --coverage --min-coverage 100)
- local_storage_recipes_api still passes at 100%, with the creation-order tests | verify: (cd packages/local_storage_recipes_api && very_good test --coverage --min-coverage 100)
- The app reaches stats only through the repository | verify: ! grep -rqE "package:quiz_stats_api|package:local_storage_quiz_stats_api|shared_preferences" lib/quiz lib/quiz_stats lib/recipes
- CardOutcome lives only in the stats package | verify: test ! -e lib/quiz/bloc/card_outcome.dart && grep -q "class CardOutcome" packages/quiz_stats_api/lib/src/models/card_outcome.dart
- The feature works end to end on a device | verify: manual 1) run `flutter run --flavor development --target lib/main_development.dart` on a library with 12+ recipes, some tagged "gin" 2) open a recipe that has never been quizzed and confirm "Not quizzed yet" 3) tap Quiz; confirm the sheet shows All=N, Problematic=0, Newest=10 and Never quizzed=N; pick the tag gin and confirm the counts change; pick Problematic and confirm Start is disabled 4) start All, miss 2 recipes and remember the rest, tap Retry missed, remember both, and finish 5) open a missed recipe and confirm a single ✗, "1 of last 1 missed", 1 attempt and 1 miss, and today's date; confirm its list tile shows "Needs practice" 6) tap Quiz and confirm Problematic=2 and Never quizzed=0; start Problematic and confirm exactly those 2 come up; after Done, confirm you land on the list, not the sheet 7) start a quiz, grade one card and confirm the leave dialog says answers are saved; leave, kill and relaunch the app, and confirm that answer is on the recipe's details 8) open View stats from the sheet and confirm the accuracy %, the never-quizzed count and the 2 problematic recipes in rank order 9) delete a problematic recipe and confirm it disappears from the stats screen and from the counts 10) with VoiceOver or TalkBack, confirm the recent answers read as words, a mode row announces its count and whether it is selected, and a disabled Start is announced as disabled

NON-GOALS:
- Trend charts, streaks, spaced repetition or confidence grades
- A Recipe.createdAt field or any recipes schema bump
- Pruning orphan stats, or stats across libraries other than the active one
- User-facing UI for a failed stats save, or for stats that failed to load
- Resuming an unfinished quiz session
- Combining modes or tags, or remembering the picker's last choice
- Ordering a deck by rank (decks stay shuffled)

VERIFICATION COMMAND: flutter pub get && flutter gen-l10n && flutter analyze && dart format --output=none --set-exit-if-changed . && (echo N | flutter pub run bloc_tools:bloc lint .) && very_good test --coverage --min-coverage 100 && (cd packages/quiz_stats_api && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/local_storage_quiz_stats_api && flutter analyze && very_good test --coverage --min-coverage 100) && (cd packages/quiz_stats_repository && dart analyze && very_good test --coverage --min-coverage 100) && (cd packages/local_storage_recipes_api && very_good test --coverage --min-coverage 100) && ! grep -rqE "package:quiz_stats_api|package:local_storage_quiz_stats_api|shared_preferences" lib/quiz lib/quiz_stats lib/recipes && test ! -e lib/quiz/bloc/card_outcome.dart
```

## Success Metrics

- After a session with misses, Problematic is non-empty. It empties again once those recipes
  have been remembered 5 times in a row.
- Leaving a quiz midway loses no answer that was already graded.

## Dependencies & Risks

- **The scope assessment recommends three stacked PRs at the phase seams:**
  - PR 1: phase 1
  - PR 2: phase 2
  - PR 3: phases 3–5

  The plan keeps one phased file, and each phase is a green commit.
- **Phase 2 is the largest phase.** If it runs long, the `App`, `RecipesPage` and `pumpApp`
  wiring can land first, with `QuizBloc` unchanged.
- **A reseed generates new recipe ids**, which orphans the stats from before it. This is
  accepted under the WIP rule.

## References & Research

- **Package pattern:**
  - `packages/recipes_api/lib/src/recipes_api.dart`
  - `packages/local_storage_recipes_api/lib/src/local_storage_recipes_api.dart`
    (`_serialized`, `_write`, `_decodeList`, `_FailingStore` in its test)
  - `packages/recipes_repository/lib/recipes_repository.dart` (the rationale for its exports)
- **Insertion order:** `saveRecipe` (appends, or replaces in place) and `importRecipes`
  (appends) in `local_storage_recipes_api.dart`.
- **Quiz:** `lib/quiz/bloc/quiz_bloc.dart` (`_onCardGraded`, `passStart`) and
  `lib/quiz/view/quiz_page.dart`.
- **Providers:** `lib/recipes/view/recipes_page.dart` (its re-provide rule) and
  `RecipeDetailsPage.route`.
- **Entry point:** `_QuizButton` in `lib/recipes/view/recipes_view.dart`.
- **Sheets:** `lib/libraries/widgets/library_editor_sheet.dart` (`showFSheet`, `FSelect`).
- **Prior plan:** `docs/plan/2026-11-11-feat-add-flash-card-quiz-plan.md`, whose
  known-issues entry anticipated this design.
