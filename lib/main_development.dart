import 'dart:io';

import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter/services.dart';
import 'package:local_storage_quiz_stats_api/local_storage_quiz_stats_api.dart';
import 'package:local_storage_recipes_api/local_storage_recipes_api.dart';
import 'package:membar/app/app.dart';
import 'package:membar/bootstrap.dart';
import 'package:membar/logging/logging.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipe_image_store/recipe_image_store.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';
import 'package:talker/talker.dart';

Future<void> main() async {
  await bootstrap(logLevel: LogLevel.verbose, (talker) async {
    final preferences = await SharedPreferences.getInstance();
    final supportDirectory = await getApplicationSupportDirectory();

    final recipesRepository = RecipesRepository(
      recipesApi: LocalStorageRecipesApi(
        plugin: preferences,
        onRecoveryError: talker.storage,
      ),
      imageStore: RecipeImageStore(
        directory: Directory('${supportDirectory.path}/recipe_images'),
      ),
    );

    final quizStatsRepository = QuizStatsRepository(
      quizStatsApi: LocalStorageQuizStatsApi(
        plugin: preferences,
        onRecoveryError: talker.storage,
      ),
    );

    final starterRecipesRepository = StarterRecipesRepository(
      loader: StarterRecipesLoader(rootBundle),
    );

    return App(
      recipesRepository: recipesRepository,
      starterRecipesRepository: starterRecipesRepository,
      quizStatsRepository: quizStatsRepository,
      coverPhotoPicker: CoverPhotoPicker(),
      talker: talker,
    );
  });
}
