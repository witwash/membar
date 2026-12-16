import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/app/theme/membar_theme.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/logging/logging.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';
import 'package:talker/talker.dart';

/// The themes every screen renders under, which follow the platform
/// brightness, the repositories above it, and the one [QuizStatsBloc] that
/// backs every stats surface.
class App extends StatelessWidget {
  /// Creates an [App] backed by [recipesRepository],
  /// [starterRecipesRepository] and [quizStatsRepository], picking photos
  /// through [coverPhotoPicker] and logging through [talker].
  const App({
    required this.recipesRepository,
    required this.starterRecipesRepository,
    required this.quizStatsRepository,
    required this.coverPhotoPicker,
    this.talker,
    super.key,
  });

  /// The repository every recipe screen reads and writes through.
  final RecipesRepository recipesRepository;

  /// The repository the bundled starter recipes are read through.
  final StarterRecipesRepository starterRecipesRepository;

  /// The repository quiz answers are recorded in and stats are read from.
  final QuizStatsRepository quizStatsRepository;

  /// What the recipe editor takes and picks cover photos through.
  final CoverPhotoPicker coverPhotoPicker;

  /// The logger navigation changes are reported to.
  ///
  /// Null in a test that has no interest in them; `bootstrap` always supplies
  /// one.
  final Talker? talker;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: recipesRepository),
        RepositoryProvider.value(value: starterRecipesRepository),
        RepositoryProvider.value(value: quizStatsRepository),
        RepositoryProvider.value(value: coverPhotoPicker),
      ],
      // Above the navigator, so every pushed route reads the same stats
      // without re-providing them.
      child: BlocProvider(
        // Subscribed up front, so the first screen that reads the stats has
        // them already rather than flashing "Not quizzed yet".
        lazy: false,
        create: (context) => QuizStatsBloc(
          quizStatsRepository: context.read<QuizStatsRepository>(),
        )..add(const QuizStatsSubscriptionRequested()),
        child: MaterialApp(
          theme: membarTheme(Brightness.light).$2.toApproximateMaterialTheme(),
          darkTheme: membarTheme(Brightness.dark).$2
              .toApproximateMaterialTheme(),
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: [
            if (talker case final talker?) LoggingRouteObserver(talker),
          ],
          builder: (context, child) {
            final (lui, forui) = membarTheme(
              MediaQuery.platformBrightnessOf(context),
            );
            return LuiTheme(
              data: lui,
              child: FTheme(
                data: forui,
                child: FToaster(child: FTooltipGroup(child: child!)),
              ),
            );
          },
          home: const RecipesPage(),
        ),
      ),
    );
  }
}
