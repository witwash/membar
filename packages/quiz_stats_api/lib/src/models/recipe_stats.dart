import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:quiz_stats_api/quiz_stats_api.dart';

part 'recipe_stats.g.dart';

/// {@template recipe_stats}
/// Everything remembered about how one recipe has been quizzed.
///
/// [recent] is bounded to [kRecentWindow] answers so the record stays small
/// however often the recipe is quizzed, while [attempts] and [misses] keep the
/// lifetime totals the window has forgotten.
/// {@endtemplate}
@JsonSerializable()
class RecipeStats extends Equatable {
  /// {@macro recipe_stats}
  ///
  /// Only the last [kRecentWindow] of [recent] are kept. Trimming rather than
  /// asserting lets a record stored under a larger window still load.
  RecipeStats({
    required this.recipeId,
    List<RecentAnswer> recent = const [],
    this.attempts = 0,
    this.misses = 0,
  }) : recent = List.unmodifiable(
         recent.length > kRecentWindow
             ? recent.sublist(recent.length - kRecentWindow)
             : recent,
       );

  /// Converts a JSON [Map] into a [RecipeStats].
  factory RecipeStats.fromJson(Map<String, dynamic> json) =>
      _$RecipeStatsFromJson(json);

  /// How many answers [recent] keeps.
  static const kRecentWindow = 5;

  /// The id of the recipe these stats describe.
  final String recipeId;

  /// The last [kRecentWindow] answers, oldest first.
  final List<RecentAnswer> recent;

  /// How many answers were ever recorded.
  final int attempts;

  /// How many of [attempts] were misses.
  final int misses;

  /// How many of the [recent] answers were misses.
  int get recentMisses => recent.where((answer) => !answer.remembered).length;

  /// The share of [recent] answers that were misses, or 0 with none.
  double get recentMissRate =>
      recent.isEmpty ? 0 : recentMisses / recent.length;

  /// Whether any of the [recent] answers was a miss.
  bool get isProblematic => recentMisses > 0;

  /// When the recipe was last quizzed, in UTC, or null when it never was.
  DateTime? get lastQuizzedAt => recent.lastOrNull?.answeredAt;

  /// These stats with [outcome] recorded: appended to [recent], dropping the
  /// oldest answer past [kRecentWindow], and counted in the lifetime totals.
  RecipeStats recorded(CardOutcome outcome) {
    assert(
      outcome.recipeId == recipeId,
      'An outcome is recorded only against its own recipe.',
    );
    return RecipeStats(
      recipeId: recipeId,
      recent: [
        ...recent,
        RecentAnswer(
          remembered: outcome.remembered,
          // Stored without an offset, a local time would be read back in
          // whatever zone the device is in later.
          answeredAt: outcome.answeredAt.toUtc(),
        ),
      ],
      attempts: attempts + 1,
      misses: misses + (outcome.remembered ? 0 : 1),
    );
  }

  /// Orders the most troubled recipe first: by [recentMissRate], then by
  /// [recentMisses], both descending.
  ///
  /// The rate leads so one miss in one answer outranks three in five; the
  /// count breaks a tie in favour of the recipe with more evidence.
  static int compareByTrouble(RecipeStats a, RecipeStats b) {
    final byRate = b.recentMissRate.compareTo(a.recentMissRate);
    if (byRate != 0) return byRate;
    return b.recentMisses.compareTo(a.recentMisses);
  }

  /// Converts this [RecipeStats] into a JSON [Map].
  Map<String, dynamic> toJson() => _$RecipeStatsToJson(this);

  @override
  List<Object?> get props => [recipeId, recent, attempts, misses];
}
