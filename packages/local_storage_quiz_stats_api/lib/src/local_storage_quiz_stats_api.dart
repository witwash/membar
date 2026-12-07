import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:quiz_stats_api/quiz_stats_api.dart';
import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _reportRecoveryError(String message) => debugPrint(message);

/// {@template local_storage_quiz_stats_api}
/// A [QuizStatsApi] backed by `shared_preferences`.
///
/// Every recipe's [RecipeStats] is stored as one JSON list under [kStatsKey],
/// rewritten in full on every [record]. Each record is bounded to
/// [RecipeStats.kRecentWindow] answers, so the blob grows with the number of
/// recipes quizzed, not with how often they are.
///
/// Every [record] runs after the ones already queued, so two grades recorded
/// back to back cannot compute from the same map and drop each other.
/// {@endtemplate}
class LocalStorageQuizStatsApi extends QuizStatsApi {
  /// {@macro local_storage_quiz_stats_api}
  ///
  /// `onRecoveryError` reports a stored blob that could not be read, and
  /// defaults to [debugPrint].
  LocalStorageQuizStatsApi({
    required this._plugin,
    this._onRecoveryError = _reportRecoveryError,
  }) {
    _subject = BehaviorSubject.seeded(Map.unmodifiable(_restore()));
  }

  /// The key the encoded list of [RecipeStats] is stored under.
  @visibleForTesting
  static const kStatsKey = '__quiz_stats_key__';

  final SharedPreferences _plugin;
  final void Function(String message) _onRecoveryError;

  late final BehaviorSubject<Map<String, RecipeStats>> _subject;
  Future<void> _queue = Future<void>.value();

  @override
  Stream<Map<String, RecipeStats>> watch() => _subject.stream;

  @override
  Future<void> record(CardOutcome outcome) => _serialized(() async {
    final stats = {..._subject.value};
    final current =
        stats[outcome.recipeId] ?? RecipeStats(recipeId: outcome.recipeId);
    stats[outcome.recipeId] = current.recorded(outcome);

    await _write(
      jsonEncode([for (final record in stats.values) record.toJson()]),
    );
    _subject.add(Map.unmodifiable(stats));
  });

  /// Waits for queued [record]s first, including ones queued while waiting:
  /// one finishing after the subject closed would throw on publishing its
  /// result.
  @override
  Future<void> close() async {
    Future<void> drained;
    do {
      drained = _queue;
      await drained;
    } while (!identical(drained, _queue));
    await _subject.close();
  }

  /// Runs [mutation] after every mutation already queued. Failures reach the
  /// caller without stalling the queue behind them.
  Future<void> _serialized(Future<void> Function() mutation) {
    final result = _queue.then((_) => mutation());
    _queue = result.then((_) {}, onError: (_, _) {});
    return result;
  }

  /// Reads the stored stats, recovering rather than throwing. Each record is
  /// decoded on its own, so one unreadable record costs only itself: dropping
  /// the whole map would let the next [record] overwrite every recipe's
  /// history. Nothing is rewritten until then.
  Map<String, RecipeStats> _restore() {
    final List<dynamic> entries;
    try {
      // getString throws too, when the key holds another type.
      final stored = _plugin.getString(kStatsKey);
      if (stored == null) return const {};
      entries = jsonDecode(stored) as List<dynamic>;
    } on Object catch (error) {
      _onRecoveryError(
        'The stored quiz stats could not be read ($error); recovering as '
        'empty.',
      );
      return const {};
    }

    final stats = <String, RecipeStats>{};
    for (final entry in entries) {
      try {
        final record = RecipeStats.fromJson(entry as Map<String, dynamic>);
        stats[record.recipeId] = record;
      } on Object catch (error) {
        _onRecoveryError(
          'A stored quiz stats record could not be read ($error); skipping '
          'it.',
        );
      }
    }
    return stats;
  }

  Future<void> _write(String value) async {
    final bool written;
    try {
      written = await _plugin.setString(kStatsKey, value);
    } on Object catch (error) {
      throw QuizStatsPersistenceException(
        'could not write "$kStatsKey" ($error).',
      );
    }
    if (!written) {
      throw const QuizStatsPersistenceException(
        'could not write "$kStatsKey".',
      );
    }
  }
}
