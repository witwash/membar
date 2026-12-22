import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/app/app.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';

extension PumpApp on WidgetTester {
  /// Pumps [widget] inside a tree mirroring the real app's: the `lui_ds` and
  /// forui themes for the platform brightness, the toaster and tooltip
  /// group, both sets of localization delegates, and the repositories and
  /// blocs a recipe screen expects above it.
  ///
  /// [goRouter], usually a `MockGoRouter`, is what the typed routes navigate
  /// through, so a test can verify where a tap leads.
  Future<void> pumpApp(
    Widget widget, {
    RecipesRepository? recipesRepository,
    StarterRecipesRepository? starterRecipesRepository,
    QuizStatsRepository? quizStatsRepository,
    RecipesBloc? recipesBloc,
    QuizStatsBloc? quizStatsBloc,
    CoverPhotoPicker? coverPhotoPicker,
    GoRouter? goRouter,
  }) {
    Widget app = MaterialApp(
      theme: membarMaterialTheme(Brightness.light),
      darkTheme: membarMaterialTheme(Brightness.dark),
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MembarThemeScope(child: child!),
      home: widget,
    );
    // Above the navigator, as in `App`, so a pushed route can read them too.
    if (goRouter != null) {
      app = InheritedGoRouter(goRouter: goRouter, child: app);
    }
    if (recipesBloc != null) {
      app = BlocProvider.value(value: recipesBloc, child: app);
    }
    if (quizStatsBloc != null) {
      app = BlocProvider.value(value: quizStatsBloc, child: app);
    }
    if (recipesRepository != null) {
      app = RepositoryProvider.value(value: recipesRepository, child: app);
    }
    if (starterRecipesRepository != null) {
      app = RepositoryProvider.value(
        value: starterRecipesRepository,
        child: app,
      );
    }
    if (quizStatsRepository != null) {
      app = RepositoryProvider.value(value: quizStatsRepository, child: app);
    }
    if (coverPhotoPicker != null) {
      app = RepositoryProvider.value(value: coverPhotoPicker, child: app);
    }

    return pumpWidget(app);
  }
}
