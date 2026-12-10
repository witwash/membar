# Known issues

Deliberate limitations carried by shipped code. Each entry says what is wrong,
why it was left, and what closing it involves.

## Spacing literals have not been moved onto the design system

`lib/ui/app_spacing.dart` names the app's spacing scale, but only the shared
dialog, the ingredient sheets and the ingredients screen read from it. The
recipe screens still write their gaps as literals —
`spacing: 8`, `SizedBox(height: 12)`, `EdgeInsets.only(top: 24)` — across
`lib/recipes/view/` and `lib/recipes/widgets/`. Nothing stops a new screen from
inventing a step that is not on the scale.

**Why it was left:** the tokens arrived with a hotfix for the dialog's missing
padding, and a sweep of every recipe screen is a wider blast radius than a
hotfix should carry.

**Closing it:** replace the literals in `lib/recipes/` with `AppSpacing` steps,
adding a named step for any value that has no equivalent rather than widening
the scale by reflex. Widget tests assert behaviour rather than pixel gaps, so
the sweep should be verifiable by the existing suite. Consider promoting
`lib/ui/` to a `packages/app_ui` package at the same time if a second app or
package needs the tokens.

## A deleted library cannot be restored

Deleting a library removes it and every recipe in it at once, and nothing
keeps a copy. The delete sheet states the recipe count first, but confirming
is final. Catalog ingredients are the exception: they are never deleted, and
the ones that belonged only to that library move to one the user picks.

**Why it was left:** a "recently deleted" area was asked for and is the next
slice. It was kept out of the one that introduced deletion so the cascade and
the ingredient handover could be reviewed on their own.

**Closing it:** keep a deleted library and its recipes in a separate store
until the user restores or purges them, and decide what a restore does to the
ingredients that moved away in the meantime.

## Two libraries cannot be merged

A recipe belongs to the library it was created in and cannot move to another,
so folding one library into another means re-entering its recipes.

**Why it was left:** two libraries rarely declare the same fields, so a move
has to decide what happens to the values the destination has no field for.

**Closing it:** add a move that maps each source field onto a destination
field or drops it, stating the count of values dropped before it runs — the
rule schema edits already follow.

## Unit labels are not localized

`Unit.label` is the canonical spelling (`ml`, `barspoon`) and is rendered as-is
by the unit selectors and the ingredients screen.

**Why it was left:** the app ships `en` only, so nothing renders
inconsistently today, and the label doubles as the text copied into a recipe
row's free-text unit.

**Closing it:** add ARB keys per `StandardUnit` for display, keeping `label`
as the stored and copied spelling.

## Ingredient and recipe names fold on case and surrounding whitespace only

`St. Germain` and `St Germain` are two catalog entries, and `Negroni` and
`Negroni.` are two recipes in one library. Folding matches the rule tags
already use, so the app has one notion of "the same name".

**Why it was left:** a stricter rule for one entity would leave the app with
two, and merging near-duplicates is a rename on the ingredients screen.

**Closing it:** introduce a shared normalization for tags, ingredients and
recipe names together, and migrate existing duplicates deliberately.

## Unmatched field values are dropped silently on import

A starter recipe's field value is imported only when the library has a field
whose label matches it, ignoring case, and whose type accepts the value. A
Cocktails library whose `Glassware` field was renamed or deleted imports its
recipes without a glass, and the user is not told.

**Why it was left:** the bundle is schema-tested against the templates, so a
value is lost only after the user has reshaped the library, and the recipe
itself still lands. A report per import was judged more noise than help.

**Closing it:** count the dropped values while building the import and state
the count on the catalog before it runs, the way schema edits state the values
they clear.

## A failed import can leave unused ingredients

An import writes the new ingredients, then the recipes. If the recipes write
fails after the ingredients write succeeded, nothing is emitted: the new
entries are on disk but not in memory. They appear only after a relaunch, as
unused entries, and the next ingredient write erases them.

**Why it was left:** the storage layer is key-value, with no transaction
across keys, and the entries are harmless: nothing references them, and they
do not survive the next ingredient write.

**Closing it:** move to a store with transactions, or write both lists under
one key.

## Empty inline callbacks stand in for "do nothing"

Where an API requires a callback and the caller has nothing to do, the code
writes an empty closure on the spot:

- `onSuccess: (_) {}` on three `RecipesMutationListener`s — both in
  `lib/ingredients/view/ingredients_view.dart` and the `fieldDeleted` one in
  `lib/libraries/view/library_fields_view.dart`.
- `result.then((_) {}, …)` in `_serialized` in
  `packages/local_storage_recipes_api/lib/src/local_storage_recipes_api.dart`.

Each reads as a body someone forgot to fill in rather than a decision to
discard the value.

**Why it was left:** every one is correct as written, so this is a readability
cleanup with no behaviour attached, deferred until the helper below exists.

**Closing it:** add a helper named `ignore` that takes one nullable dynamic
argument and does nothing — `void ignore(dynamic _) {}` — and pass it as a
tear-off (`onSuccess: ignore`) in place of every empty single-argument
closure. The app and `local_storage_recipes_api` cannot share an app-level
file, so the helper needs a home both can import, or one copy per package.
Closures of a different shape are out of its reach and stay as they are: the
two-argument `onError: (_, _) {}` beside the `then` above, zero-argument ones
such as `setState(() {})`, and `parse: (_) => null` in
`lib/recipes/widgets/ingredient_picker.dart`, which must return a value.

## Mutable state is declared with `var`, and no linter says otherwise

Seventeen mutable fields across eight files in `lib/` are declared as
`var _submitted = false;` rather than `bool _submitted = false;`, and three
locals in `lib/recipes/bloc/recipes_state.dart` and
`packages/local_storage_recipes_api/lib/src/local_storage_recipes_api.dart`
do the same. The type is inferred correctly everywhere, but a reader has to
work it out from the initializer, and the house preference is to see it
written.

The gap behind it is wider than `var`: the only static analysis is
`very_good_analysis` plus `bloc_lint`, which cover style and Bloc usage but
not metrics, unused code or the stricter rules a dedicated linter adds.

**Why it was left:** the code follows the lint set as configured.
`very_good_analysis` 10.3.0 asks for a type only when there is no initializer
or the type is not obvious, and its `omit_local_variable_types` rejects a
type on a local outright. Retyping by hand with no rule behind it would drift
back.

**Closing it:** two steps, the second of which keeps the first from undoing
itself.

1. Give the seventeen fields and three locals explicit types. The locals need
   `omit_local_variable_types` switched off in every `analysis_options.yaml`
   first — the root and the three under `packages/` — or the fix trades one
   warning for another.
2. Add DCM (dcm.dev) on its Free plan and enable a chosen set of its rules
   under `dcm: rules:` in `analysis_options.yaml`. As of October 2026 that plan
   offers 100 lint rules and 22 metrics for one seat and up to 50k analyzed
   lines, activated per device with a licence key; the repo holds about 23k
   lines of Dart including tests.

Two things to settle before step 2:

- DCM's rule for this, `prefer-type-over-var`, is badged "pro+" in its docs,
  so the Free plan will not enforce step 1. Either accept the Pro plan for
  that rule, enable Dart's own `always_specify_types` (which also demands
  types on closure parameters and generic literals), or leave step 1 as a
  convention.
- The pricing page lists the CI/CD key under the Teams plan. Confirm whether
  a Free licence can run in `.github/workflows/main.yaml`; if not, DCM is a
  local and IDE check only.

## An unfinished quiz cannot be resumed

Every grade of a quiz's first pass is saved to the recipe's stats as soon as
it is given, so leaving a quiz loses no answer. What is lost is the session
itself: the position in the pass, the shuffle, and the missed list a Retry
missed pass would start from. Leaving — with back, by confirming the Leave
dialog, or by the OS killing the app — and quizzing again starts a fresh
shuffle.

**Why it was left:** the stats were what the quiz needed to remember; a
resumable session is a separate feature with its own questions, such as how
long a paused session stays valid and what happens to it when a recipe in its
deck is edited or deleted.

**Closing it:** persist the running `QuizState` (deck ids, index, outcomes and
`passStart`) when the quiz is left, and offer to resume it the next time Quiz
is tapped.

## The leave dialog promises a save that may have failed

Leaving a first pass with grades in it asks first, saying "Your answers so far
are saved." A grade whose write failed (a full disk, a platform error) is only
logged through `QuizBloc.addError`, so the dialog makes that promise even
when an answer was not saved.

**Why it was left:** a failed `shared_preferences` write is rare, and the
dialog is right every other time.

**Closing it:** track a failed save in `QuizState` and show a different leave
description when one happened, with a test that drives a failing
`QuizStatsRepository.record` through to the dialog.

## Stats outlive the recipes they describe

Quiz stats are stored apart from recipes, keyed by recipe id, and nothing
deletes them. Deleting a recipe or a library, or a reseed that gives every
recipe a new id, leaves orphan records behind in storage.

**Why it was left:** every stats surface iterates the current recipes and
looks up their stats, so an orphan is never shown and never counted. The
records are bounded to five recent answers each, so the cost is a little
storage.

**Closing it:** prune the stats against the recipes snapshot, either when a
recipe or library is deleted or on startup, and test that the surfaces keep
filtering on read while the two stores disagree.

## Photo files can outlive their recipes

A recipe's cover photo is a file under `recipe_images/`, written apart from the
recipes JSON. A crash between copying the file in and writing the JSON, a
schema reseed, a corrupt-blob recovery or a failed delete leaves files that no
recipe names.

**Why it was left:** an orphan is never shown and costs a few hundred
kilobytes. Every delete goes through `RecipesRepository._discardImages`, so the
cases that can be handled in line already are.

**Closing it:** a startup sweep that deletes every file in `recipe_images/`
the first snapshot does not name.

## Photos are not in Android cloud backup

`recipe_images/` is excluded from Android Auto Backup, because Auto Backup
skips the whole backup, recipes included, once it passes 25 MB (about 80
photos). An Android restore shows placeholders where the photos were. iOS
backs the photos up with everything else.

**Why it was left:** losing photos on restore is better than losing every
recipe once a library grows.

**Closing it:** one policy for both platforms, such as a size-capped export of
the photos alongside the recipes.

## Cover photos are center-cropped, not framed

A photo fills the square slot and is cropped to its center, so a subject off
to one side can be cut off. The user cannot choose the crop.

**Why it was left:** a crop step is a separate interaction and a further
dependency; most cover shots are centered.

**Closing it:** add a square-crop step after the pick, such as `image_cropper`.

## A camera capture is lost if Android kills the app

While the camera is open, Android may kill the app to reclaim memory. The
photo taken is then returned through `ImagePicker.retrieveLostData`, which the
app never calls, so the capture is lost.

**Why it was left:** the editor's unsaved state dies with the app too, so a
recovered photo would have no form to return to.

**Closing it:** restore the editor's state after a kill, then hand it the
photo from `retrieveLostData`.
