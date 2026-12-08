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

      test('recovers from JSON that is not a list as empty', () async {
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: '{"r1": 1}'});

        final api = buildApi();

        expect(await api.watch().first, isEmpty);
        expect(reported.single, contains('could not be read'));
      });

      test('recovers from a value of another type as empty', () async {
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: 42});

        final api = buildApi();

        expect(await api.watch().first, isEmpty);
        expect(reported.single, contains('could not be read'));
      });

      test('skips only an unreadable record, keeping the rest', () async {
        final negroni = RecipeStats(recipeId: 'r1').recorded(outcome('r1'));
        await setUpPrefs({
          LocalStorageQuizStatsApi.kStatsKey: jsonEncode([
            negroni.toJson(),
            {'attempts': 'many'},
            'not a record',
          ]),
        });

        final api = buildApi();

        expect(await api.watch().first, equals({'r1': negroni}));
        expect(reported, hasLength(2));
        expect(reported, everyElement(contains('skipping it')));
      });

      test('trims a record holding more answers than the window', () async {
        final answers = [
          for (var minute = 0; minute <= RecipeStats.kRecentWindow; minute++)
            RecentAnswer(
              remembered: true,
              answeredAt: DateTime.utc(2026, 11, 16, 9, minute),
            ).toJson(),
        ];
        await setUpPrefs({
          LocalStorageQuizStatsApi.kStatsKey: jsonEncode([
            {'recipeId': 'r1', 'recent': answers, 'attempts': 6, 'misses': 0},
          ]),
        });

        final restored = (await buildApi().watch().first)['r1']!;

        expect(restored.recent, hasLength(RecipeStats.kRecentWindow));
        expect(
          restored.recent.first.answeredAt,
          DateTime.utc(2026, 11, 16, 9, 1),
        );
        expect(restored.attempts, 6);
        expect(reported, isEmpty);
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

    group('an unreadable blob', () {
      const backupKey = LocalStorageQuizStatsApi.kUnreadableStatsKey;

      test('is copied aside before the first record rewrites it', () async {
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: 'not json'});
        final api = buildApi();

        await api.record(outcome('r1'));

        expect(plugin.getString(backupKey), 'not json');
        expect(
          plugin.getString(LocalStorageQuizStatsApi.kStatsKey),
          contains('r1'),
        );
      });

      test('is copied aside when only some records were skipped', () async {
        final blob = jsonEncode([
          RecipeStats(recipeId: 'r1').recorded(outcome('r1')).toJson(),
          'not a record',
        ]);
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: blob});
        final api = buildApi();

        await api.record(outcome('r2'));

        expect(plugin.getString(backupKey), blob);
      });

      test('of another type is copied aside as text', () async {
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: 42});
        final api = buildApi();

        await api.record(outcome('r1'));

        expect(plugin.getString(backupKey), '42');
      });

      test('is copied aside only once', () async {
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: 'not json'});
        final api = buildApi();
        await api.record(outcome('r1'));
        await plugin.setString(backupKey, 'kept by hand');

        await api.record(outcome('r2'));

        expect(plugin.getString(backupKey), 'kept by hand');
      });

      test('fails the record when it cannot be copied aside', () async {
        await setUpPrefs({LocalStorageQuizStatsApi.kStatsKey: 'not json'});
        final api = buildApi();
        SharedPreferencesStorePlatform.instance = _FailingStore();

        await expectLater(
          () => api.record(outcome('r1')),
          throwsA(
            isA<QuizStatsPersistenceException>().having(
              (error) => error.message,
              'message',
              contains(backupKey),
            ),
          ),
        );
        expect(
          plugin.getString(LocalStorageQuizStatsApi.kStatsKey),
          'not json',
        );
        expect(await api.watch().first, isEmpty);
      });
    });

    test('a readable store records without a backup', () async {
      final api = buildApi();

      await api.record(outcome('r1'));

      expect(
        plugin.getString(LocalStorageQuizStatsApi.kUnreadableStatsKey),
        isNull,
      );
    });

    test('close lets a pending record finish first', () async {
      final api = buildApi();

      final recording = api.record(outcome('r1'));
      await api.close();

      await expectLater(recording, completes);
      // The subject replays only its latest value, so seeing the record here
      // means it was published before the stream closed.
      await expectLater(
        api.watch(),
        emitsInOrder(<Object>[
          {'r1': RecipeStats(recipeId: 'r1').recorded(outcome('r1'))},
          emitsDone,
        ]),
      );
    });

    test('close lets a record queued while it waits finish too', () async {
      final api = buildApi();

      final first = api.record(outcome('r1'));
      final closing = api.close();
      final second = api.record(outcome('r2'));

      await expectLater(Future.wait([first, closing, second]), completes);
      expect(await api.watch().last, hasLength(2));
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
