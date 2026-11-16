import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_storage_quiz_stats_api/local_storage_quiz_stats_api.dart';
import 'package:quiz_stats_api/quiz_stats_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

/// A store whose every write fails, so the persistence failure paths can be
/// driven without mocking the `shared_preferences` surface itself.
class _FailingStore extends SharedPreferencesStorePlatform {
  _FailingStore({this.throws = false});

  /// Whether a write throws rather than reporting failure by returning false.
  final bool throws;

  @override
  Future<bool> clear() async => false;

  @override
  Future<Map<String, Object>> getAll() async => {};

  @override
  Future<bool> remove(String key) async => false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (throws) throw Exception('the disk is on fire');
    return false;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalStorageQuizStatsApi', () {
    late SharedPreferences plugin;
    late List<String> reported;
    final opened = <LocalStorageQuizStatsApi>[];

    LocalStorageQuizStatsApi buildApi() {
      final built = LocalStorageQuizStatsApi(
        plugin: plugin,
        onRecoveryError: reported.add,
      );
      opened.add(built);
      return built;
    }

    Future<void> setUpPrefs(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      plugin = await SharedPreferences.getInstance();
    }

    CardOutcome outcome(
      String recipeId, {
      bool remembered = true,
      int minute = 0,
    }) => CardOutcome(
      recipeId: recipeId,
      remembered: remembered,
      answeredAt: DateTime(2026, 11, 16, 9, minute),
    );

    setUp(() async {
      reported = [];
      await setUpPrefs({});
    });

    tearDown(() async {
      for (final open in opened) {
        await open.close();
      }
      opened.clear();
    });

    group('on start', () {
      test('starts empty when nothing is stored, reporting nothing', () async {
        final api = buildApi();

        expect(await api.watch().first, isEmpty);
        expect(reported, isEmpty);
      });

      test('restores the stored stats, keyed by recipe id', () async {
        final negroni = RecipeStats(
          recipeId: 'r1',
        ).recorded(outcome('r1', remembered: false));
        final daiquiri = RecipeStats(recipeId: 'r2').recorded(outcome('r2'));
        await setUpPrefs({
          LocalStorageQuizStatsApi.kStatsKey: jsonEncode([
            negroni.toJson(),
            daiquiri.toJson(),
          ]),
        });

        final api = buildApi();

        expect(
          await api.watch().first,
          equals({'r1': negroni, 'r2': daiquiri}),
        );
        expect(reported, isEmpty);
      });

      test('recovers from a corrupt blob as empty and reports it', () async {
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: 'not json'});

        final api = buildApi();

        expect(await api.watch().first, isEmpty);
        expect(reported, hasLength(1));
        expect(reported.single, contains('could not be read'));
      });

      test('reports a corrupt blob through debugPrint by default', () async {
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: 'not json'});
        final printed = <String?>[];
        final original = debugPrint;
        debugPrint = (message, {wrapWidth}) => printed.add(message);
        addTearDown(() => debugPrint = original);

        opened.add(LocalStorageQuizStatsApi(plugin: plugin));

        expect(printed.single, contains('could not be read'));
      });
    });

    test('emits an unmodifiable map', () async {
      final api = buildApi();
      await api.record(outcome('r1'));

      final stats = await api.watch().first;

      expect(
        () => stats['r2'] = RecipeStats(recipeId: 'r2'),
        throwsUnsupportedError,
      );
    });

    group('record', () {
      test('creates the record of a recipe that has none', () async {
        final api = buildApi();

        await api.record(outcome('r1', remembered: false));

        expect(
          await api.watch().first,
          equals({
            'r1': RecipeStats(
              recipeId: 'r1',
            ).recorded(outcome('r1', remembered: false)),
          }),
        );
      });

      test('folds into the record a recipe already has', () async {
        final api = buildApi();

        await api.record(outcome('r1'));
        await api.record(outcome('r1', remembered: false, minute: 1));

        final stats = (await api.watch().first)['r1']!;
        expect(stats.attempts, equals(2));
        expect(stats.misses, equals(1));
      });

      test('persists what it emits', () async {
        final api = buildApi();

        await api.record(outcome('r1'));
        await api.record(outcome('r2', remembered: false));

        final restored = buildApi();
        expect(
          await restored.watch().first,
          equals(await api.watch().first),
        );
      });

      test('lands two overlapping records for the same recipe', () async {
        final api = buildApi();

        await Future.wait([
          api.record(outcome('r1')),
          api.record(outcome('r1', remembered: false, minute: 1)),
        ]);

        expect((await api.watch().first)['r1']!.attempts, equals(2));
        final restored = await buildApi().watch().first;
        expect(restored['r1']!.attempts, equals(2));
      });

      test('throws and emits nothing when the write reports failure', () async {
        final api = buildApi();
        final emitted = <Map<String, RecipeStats>>[];
        final subscription = api.watch().listen(emitted.add);
        await pumpEventQueue();
        SharedPreferencesStorePlatform.instance = _FailingStore();

        await expectLater(
          () => api.record(outcome('r1')),
          throwsA(isA<QuizStatsPersistenceException>()),
        );
        await pumpEventQueue();

        expect(emitted, equals([<String, RecipeStats>{}]));
        await subscription.cancel();
      });

      test('throws and emits nothing when the write throws', () async {
        final api = buildApi();
        final emitted = <Map<String, RecipeStats>>[];
        final subscription = api.watch().listen(emitted.add);
        await pumpEventQueue();
        SharedPreferencesStorePlatform.instance = _FailingStore(throws: true);

        await expectLater(
          () => api.record(outcome('r1')),
          throwsA(
            isA<QuizStatsPersistenceException>().having(
              (error) => error.message,
              'message',
              contains('the disk is on fire'),
            ),
          ),
        );
        await pumpEventQueue();

        expect(emitted, equals([<String, RecipeStats>{}]));
        await subscription.cancel();
      });

      test('keeps recording after a failed write', () async {
        final api = buildApi();
        SharedPreferencesStorePlatform.instance = _FailingStore();
        await expectLater(
          () => api.record(outcome('r1')),
          throwsA(isA<QuizStatsPersistenceException>()),
        );
        await setUpPrefs({});

        await api.record(outcome('r1'));

        expect((await api.watch().first)['r1']!.attempts, equals(1));
      });
    });

    test('close ends the stream', () async {
      final api = buildApi();

      final stream = api.watch();
      await api.close();

      await expectLater(
        stream,
        emitsInOrder(<Object>[isA<Map<String, RecipeStats>>(), emitsDone]),
      );
    });
  });
}
