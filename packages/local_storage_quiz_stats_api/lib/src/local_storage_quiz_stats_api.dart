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
///
/// A stored blob that could not be fully read is copied to
/// [kUnreadableStatsKey] before the first [record] rewrites it, so what was
/// lost on load can still be recovered by hand. Only the latest such blob is
/// kept.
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

  /// The key an unreadable stored blob is copied to before it is rewritten.
  @visibleForTesting
  static const kUnreadableStatsKey = '__quiz_stats_unreadable_key__';

  final SharedPreferences _plugin;
  final void Function(String message) _onRecoveryError;

  late final BehaviorSubject<Map<String, RecipeStats>> _subject;
  Future<void> _queue = Future<void>.value();

  /// The stored blob as it was found, while part of it could not be read and
  /// it has not been backed up yet.
  String? _unreadable;

  @override
  Stream<Map<String, RecipeStats>> watch() => _subject.stream;

  @override
  Future<void> record(CardOutcome outcome) => _serialized(() async {
    if (_unreadable case final unreadable?) {
      await _write(kUnreadableStatsKey, unreadable);
      _unreadable = null;
    }

    final stats = {..._subject.value};
    final current =
        stats[outcome.recipeId] ?? RecipeStats(recipeId: outcome.recipeId);
    stats[outcome.recipeId] = current.recorded(outcome);

    await _write(
      kStatsKey,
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
  /// history. Whatever could not be read is kept in [_unreadable] for [record]
  /// to back up.
  Map<String, RecipeStats> _restore() {
    final stored = _plugin.get(kStatsKey);
    if (stored == null) return const {};

    final List<dynamic> entries;
    try {
      entries = jsonDecode(stored as String) as List<dynamic>;
    } on Object catch (error) {
      _unreadable = '$stored';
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
        _unreadable = stored;
        _onRecoveryError(
          'A stored quiz stats record could not be read ($error); skipping '
          'it.',
        );
      }
    }
    return stats;
  }

  Future<void> _write(String key, String value) async {
    final bool written;
    try {
      written = await _plugin.setString(key, value);
    } on Object catch (error) {
      throw QuizStatsPersistenceException('could not write "$key" ($error).');
    }
    if (!written) {
      throw QuizStatsPersistenceException('could not write "$key".');
    }
  }
}
