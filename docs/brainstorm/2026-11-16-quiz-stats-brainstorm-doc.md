---
date: 2026-11-16
topic: quiz-stats
---

# Quiz Stats and Tailored Decks

## What We're Building

This is the tracking follow-up that the flash-card quiz left room for. Its core loop is: see
which recipes you keep getting wrong, then drill those.

**Recording.** Every graded card is saved as soon as it is graded, so leaving a quiz midway
keeps what you already answered. Only each recipe's **first answer in a session** counts. A
session is one quiz, from the deck picker to closing the summary, including its retry passes.
"Retry missed" passes run straight after you have seen the answer, so they measure
short-term memory and are not recorded.

**Problematic.** A recipe's **recent miss rate** is its miss rate over its last 5 recorded
answers. A recipe is *problematic* when that window contains at least one miss. Problematic
recipes are ranked by miss rate, worst first. Because the rate covers only recent answers,
a recipe drops off the list once you have learned it, and a single bad session can't keep
it there.

**Tailored decks.** Tapping Quiz now opens a deck picker first. You pick one mode and can
optionally narrow it to a tag. All of it works within the active library.

| Mode | Deck |
|---|---|
| All | Every recipe (today's behaviour) |
| Problematic | Every problematic recipe, worst first, with no cap |
| Newest | The 10 most recently added recipes |
| Never quizzed | Recipes with no recorded answers |

Adding a tag works with any mode. The tag narrows the pool first, and then the mode picks
from what remains. For example, "Problematic" plus "gin" gives the problematic gin recipes,
and "Newest" plus "gin" gives the 10 newest gin recipes, not whichever of the 10 newest
recipes happen to be gin.

**Stats surfaces:**
- **Recipe details:** the recent answers (✓✗✓✓✗), recent miss rate, lifetime
  attempts and misses, and when the recipe was last quizzed.
- **Recipe list:** a badge on tiles of recipes that are currently problematic.
- **Stats screen:** overall accuracy (lifetime remembered ÷ lifetime attempts, summed over
  recipes), a ranked list of problematic recipes and a never-quizzed count.

## Why This Approach

We chose **separate stats packages that keep one summary record per recipe**:
`quiz_stats_api`, `local_storage_quiz_stats_api` and `quiz_stats_repository`. They follow the
same pattern as the recipes packages.

Each record holds the last 5 answers with their timestamps, the lifetime attempt and miss
counts, and the time the recipe was last quizzed. That covers everything above directly.
Storage per recipe stays bounded, and `RecipesApi` gets no stats code.
This also matches the quiz plan, which said `CardOutcome` would move into a package once
tracking persisted it.

We rejected two alternatives:
- **Folding stats into `recipes_api`.** This would avoid new packages and make it easy to
  delete stats along with a recipe. The cost is giving `RecipesApi` a second job and putting
  stats in the store that is rewritten in full on every recipe change.
- **An append-only log of every answer.** It would support trends and spaced repetition
  later. But the log grows without limit, `shared_preferences` rewrites the whole blob on
  every grade, and nothing in scope needs it.

## Key Decisions

- **Delivery order, so each slice is usable on its own:**
  1. **Record.** The stats packages, saving answers from the quiz, and stats on recipe
     details.
  2. **Drill.** The deck picker with All, Problematic and Never quizzed, plus the tag filter.
     Steps 1 and 2 together make up the core loop.
  3. **Extras.** `createdAt` with the schema bump and the Newest mode, the list badge, and
     the stats screen.
- **Main goal is drilling weak recipes.** Stats exist mainly to feed the choice of deck.
  Trend charts, streaks and spaced repetition are out of scope.
- **"Problematic" means at least one miss among the last 5 recorded answers, ranked by miss
  rate.** No tuned threshold and no top-N cut-off, so the list empties as you improve. The
  window size of 5 is a constant.
- **Grades stay binary** (remembered or missed). There is no confidence scale.
- **Only each recipe's first answer per session counts.** Counting retries would make
  problem recipes look better than they are and push misses out of the window too quickly.
- **Answers are saved as each card is graded.** Abandoned sessions still count. This fits the
  quiz's no-resume and no-undo design.
- **The picker is one mode plus an optional tag.** Free combination of filters is YAGNI.
- **"Newest" means the last 10 added.** A fixed count is never empty after a quiet stretch,
  which a time window would be. It needs a new `createdAt` on `Recipe` and a `kSchemaVersion`
  bump, which reseeds existing installs. There is no migration (see the WIP rule).
- **Stats use their own storage.** Stats code never touches the recipes store. `createdAt` is
  the only change on the recipes side. A recipes reseed generates new recipe ids, which
  orphans any existing stats. Under the WIP rule that is acceptable.

## Open Questions

- **Ordering within a deck.** Should Problematic play worst-first, or keep today's shuffle
  after the cards are picked by rank? The default is to shuffle, so the order doesn't give
  answers away.
- **Ranking with little data.** A recipe answered once and missed ranks at 100%, above one
  missed 3 times out of 5. Is that acceptable, or should ties and small samples break on
  number of misses, then on the most recent miss?
- **Empty decks.** When a mode plus tag yields 0 recipes, should Start be disabled with a
  message? Should the picker show counts per mode? Counts weren't requested as a stats
  surface, but they are the obvious way to signal an empty mode.
- **Picker form.** Should it be a bottom sheet over the recipes screen or its own page?
- **Stats for deleted recipes.** Should the repository delete stats when a recipe is deleted,
  or should readers filter them out against the current recipes? Recipe edits keep their
  stats either way.
- **Stats screen scope.** Should it cover the active library only, which matches the decks,
  or all libraries?
- **Entry point to the stats screen.** Where does it live in the current navigation?
- **`createdAt` for bulk imports.** Starter imports and seeds create many recipes at once
  with the same timestamp, so "Newest" needs a tie-breaker, such as import order.
- **Swipe handler wiring.** Should `QuizBloc` take the stats repository directly, or emit
  outcomes for a listener to persist? The quiz plan's acceptance check, "the quiz persists
  nothing", is a grep over `lib/quiz` and has to be replaced.
