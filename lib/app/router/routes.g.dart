// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$recipesRoute];

RouteBase get $recipesRoute => GoRouteData.$route(
  path: '/',
  name: 'recipes',
  hasOverriddenOnExit: false,
  factory: $RecipesRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'recipes/new',
      name: 'recipe-new',
      hasOverriddenOnExit: false,
      factory: $RecipeNewRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'recipes/:recipeId',
      name: 'recipe-details',
      hasOverriddenOnExit: false,
      factory: $RecipeDetailsRoute._fromState,
      routes: [
        GoRouteData.$route(
          path: 'edit',
          name: 'recipe-edit',
          hasOverriddenOnExit: false,
          factory: $RecipeEditRoute._fromState,
        ),
      ],
    ),
    GoRouteData.$route(
      path: 'libraries',
      name: 'libraries',
      hasOverriddenOnExit: false,
      factory: $LibrariesRoute._fromState,
      routes: [
        GoRouteData.$route(
          path: ':libraryId/fields',
          name: 'library-fields',
          hasOverriddenOnExit: false,
          factory: $LibraryFieldsRoute._fromState,
        ),
        GoRouteData.$route(
          path: ':libraryId/starters',
          name: 'starter-catalog',
          hasOverriddenOnExit: false,
          factory: $StarterCatalogRoute._fromState,
        ),
      ],
    ),
    GoRouteData.$route(
      path: 'ingredients',
      name: 'ingredients',
      hasOverriddenOnExit: false,
      factory: $IngredientsRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'quiz',
      name: 'quiz',
      hasOverriddenOnExit: false,
      factory: $QuizRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'stats',
      name: 'quiz-stats',
      hasOverriddenOnExit: false,
      factory: $QuizStatsRoute._fromState,
    ),
  ],
);

mixin $RecipesRoute on GoRouteData {
  static RecipesRoute _fromState(GoRouterState state) => const RecipesRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RecipeNewRoute on GoRouteData {
  static RecipeNewRoute _fromState(GoRouterState state) =>
      RecipeNewRoute(libraryId: state.uri.queryParameters['library-id']!);

  RecipeNewRoute get _self => this as RecipeNewRoute;

  @override
  String get location => GoRouteData.$location(
    '/recipes/new',
    queryParams: {'library-id': _self.libraryId},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RecipeDetailsRoute on GoRouteData {
  static RecipeDetailsRoute _fromState(GoRouterState state) =>
      RecipeDetailsRoute(recipeId: state.pathParameters['recipeId']!);

  RecipeDetailsRoute get _self => this as RecipeDetailsRoute;

  @override
  String get location =>
      GoRouteData.$location('/recipes/${Uri.encodeComponent(_self.recipeId)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RecipeEditRoute on GoRouteData {
  static RecipeEditRoute _fromState(GoRouterState state) =>
      RecipeEditRoute(recipeId: state.pathParameters['recipeId']!);

  RecipeEditRoute get _self => this as RecipeEditRoute;

  @override
  String get location => GoRouteData.$location(
    '/recipes/${Uri.encodeComponent(_self.recipeId)}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LibrariesRoute on GoRouteData {
  static LibrariesRoute _fromState(GoRouterState state) =>
      const LibrariesRoute();

  @override
  String get location => GoRouteData.$location('/libraries');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LibraryFieldsRoute on GoRouteData {
  static LibraryFieldsRoute _fromState(GoRouterState state) =>
      LibraryFieldsRoute(libraryId: state.pathParameters['libraryId']!);

  LibraryFieldsRoute get _self => this as LibraryFieldsRoute;

  @override
  String get location => GoRouteData.$location(
    '/libraries/${Uri.encodeComponent(_self.libraryId)}/fields',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $StarterCatalogRoute on GoRouteData {
  static StarterCatalogRoute _fromState(GoRouterState state) =>
      StarterCatalogRoute(libraryId: state.pathParameters['libraryId']!);

  StarterCatalogRoute get _self => this as StarterCatalogRoute;

  @override
  String get location => GoRouteData.$location(
    '/libraries/${Uri.encodeComponent(_self.libraryId)}/starters',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $IngredientsRoute on GoRouteData {
  static IngredientsRoute _fromState(GoRouterState state) =>
      const IngredientsRoute();

  @override
  String get location => GoRouteData.$location('/ingredients');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $QuizRoute on GoRouteData {
  static QuizRoute _fromState(GoRouterState state) => QuizRoute(
    ids:
        state.uri.queryParametersAll['ids']?.map((e) => e).toList() ?? const [],
  );

  QuizRoute get _self => this as QuizRoute;

  @override
  String get location => GoRouteData.$location(
    '/quiz',
    queryParams: {
      if (!_$iterablesEqual(_self.ids, const []))
        'ids': _self.ids.map((e) => e).toList(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $QuizStatsRoute on GoRouteData {
  static QuizStatsRoute _fromState(GoRouterState state) =>
      const QuizStatsRoute();

  @override
  String get location => GoRouteData.$location('/stats');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

bool _$iterablesEqual<T>(Iterable<T>? iterable1, Iterable<T>? iterable2) {
  if (identical(iterable1, iterable2)) return true;
  if (iterable1 == null || iterable2 == null) return false;
  final iterator1 = iterable1.iterator;
  final iterator2 = iterable2.iterator;
  while (true) {
    final hasNext1 = iterator1.moveNext();
    final hasNext2 = iterator2.moveNext();
    if (hasNext1 != hasNext2) return false;
    if (!hasNext1) return true;
    if (iterator1.current != iterator2.current) return false;
  }
}
