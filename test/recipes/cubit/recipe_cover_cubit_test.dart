import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';

class _MockCoverPhotoPicker extends Mock implements CoverPhotoPicker {}

void main() {
  group(RecipeCoverCubit, () {
    late CoverPhotoPicker picker;

    setUpAll(() => registerFallbackValue(CoverPhotoSource.camera));

    setUp(() => picker = _MockCoverPhotoPicker());

    RecipeCoverCubit buildCubit({String? keptFileName}) =>
        RecipeCoverCubit(picker: picker, keptFileName: keptFileName);

    void stubPick(Future<String?> Function() answer) =>
        when(() => picker.pick(any())).thenAnswer((_) => answer());

    test('initial state carries the kept file name', () {
      final cubit = buildCubit(keptFileName: 'kept.jpg');
      addTearDown(cubit.close);

      expect(
        cubit.state,
        equals(const RecipeCoverState(keptFileName: 'kept.jpg')),
      );
    });

    group('pick', () {
      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'emits picking, then the picked path, from the chosen source',
        setUp: () => stubPick(() async => '/tmp/picked.jpg'),
        build: () => buildCubit(keptFileName: 'kept.jpg'),
        act: (cubit) => cubit.pick(CoverPhotoSource.gallery),
        expect: () => const [
          RecipeCoverState(
            keptFileName: 'kept.jpg',
            status: RecipeCoverStatus.picking,
          ),
          RecipeCoverState(
            keptFileName: 'kept.jpg',
            pickedPath: '/tmp/picked.jpg',
          ),
        ],
        verify: (_) =>
            verify(() => picker.pick(CoverPhotoSource.gallery)).called(1),
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'returns to idle with nothing changed when the user cancels',
        setUp: () => stubPick(() async => null),
        build: () => buildCubit(keptFileName: 'kept.jpg'),
        act: (cubit) => cubit.pick(CoverPhotoSource.camera),
        expect: () => const [
          RecipeCoverState(
            keptFileName: 'kept.jpg',
            status: RecipeCoverStatus.picking,
          ),
          RecipeCoverState(keptFileName: 'kept.jpg'),
        ],
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'reports refused access',
        setUp: () => stubPick(
          () async => throw const CoverPhotoAccessDeniedException(),
        ),
        build: buildCubit,
        act: (cubit) => cubit.pick(CoverPhotoSource.camera),
        expect: () => const [
          RecipeCoverState(status: RecipeCoverStatus.picking),
          RecipeCoverState(failure: RecipeCoverFailure.accessDenied),
        ],
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'reports any other failure as other, and through addError',
        setUp: () => stubPick(
          () async => throw const CoverPhotoPickException('no camera'),
        ),
        build: buildCubit,
        act: (cubit) => cubit.pick(CoverPhotoSource.camera),
        expect: () => const [
          RecipeCoverState(status: RecipeCoverStatus.picking),
          RecipeCoverState(failure: RecipeCoverFailure.other),
        ],
        errors: () => [isA<CoverPhotoPickException>()],
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'returns to idle when the picker throws something unexpected',
        setUp: () => stubPick(() async => throw StateError('plugin bug')),
        build: buildCubit,
        act: (cubit) => cubit.pick(CoverPhotoSource.camera),
        expect: () => const [
          RecipeCoverState(status: RecipeCoverStatus.picking),
          RecipeCoverState(failure: RecipeCoverFailure.other),
        ],
        errors: () => [isA<StateError>()],
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'keeps an earlier pick when the next one is cancelled',
        setUp: () => stubPick(() async => null),
        build: buildCubit,
        seed: () => const RecipeCoverState(pickedPath: '/tmp/picked.jpg'),
        act: (cubit) => cubit.pick(CoverPhotoSource.camera),
        expect: () => const [
          RecipeCoverState(
            pickedPath: '/tmp/picked.jpg',
            status: RecipeCoverStatus.picking,
          ),
          RecipeCoverState(pickedPath: '/tmp/picked.jpg'),
        ],
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'keeps an earlier pick when the next one fails',
        setUp: () => stubPick(
          () async => throw const CoverPhotoAccessDeniedException(),
        ),
        build: buildCubit,
        seed: () => const RecipeCoverState(pickedPath: '/tmp/picked.jpg'),
        act: (cubit) => cubit.pick(CoverPhotoSource.camera),
        expect: () => const [
          RecipeCoverState(
            pickedPath: '/tmp/picked.jpg',
            status: RecipeCoverStatus.picking,
          ),
          RecipeCoverState(
            pickedPath: '/tmp/picked.jpg',
            failure: RecipeCoverFailure.accessDenied,
          ),
        ],
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'clears a failure once a pick succeeds',
        setUp: () => stubPick(() async => '/tmp/picked.jpg'),
        build: buildCubit,
        seed: () => const RecipeCoverState(
          failure: RecipeCoverFailure.accessDenied,
        ),
        act: (cubit) => cubit.pick(CoverPhotoSource.camera),
        expect: () => const [
          RecipeCoverState(
            status: RecipeCoverStatus.picking,
            failure: RecipeCoverFailure.accessDenied,
          ),
          RecipeCoverState(pickedPath: '/tmp/picked.jpg'),
        ],
      );

      group('once closed while the picker is open', () {
        // The completer is made inside act, in blocTest's error zone: an
        // error completed from another zone never reaches the cubit.
        Future<void> closeMidPick(
          RecipeCoverCubit cubit,
          void Function(Completer<String?> picked) finish,
        ) async {
          final picked = Completer<String?>();
          stubPick(() => picked.future);
          final pick = cubit.pick(CoverPhotoSource.camera);
          await cubit.close();
          finish(picked);
          await pick;
        }

        blocTest<RecipeCoverCubit, RecipeCoverState>(
          'emits nothing when a photo arrives',
          build: buildCubit,
          act: (cubit) => closeMidPick(
            cubit,
            (picked) => picked.complete('/tmp/picked.jpg'),
          ),
          expect: () => const [
            RecipeCoverState(status: RecipeCoverStatus.picking),
          ],
        );

        blocTest<RecipeCoverCubit, RecipeCoverState>(
          'emits nothing when access is refused',
          build: buildCubit,
          act: (cubit) => closeMidPick(
            cubit,
            (picked) =>
                picked.completeError(const CoverPhotoAccessDeniedException()),
          ),
          expect: () => const [
            RecipeCoverState(status: RecipeCoverStatus.picking),
          ],
        );

        blocTest<RecipeCoverCubit, RecipeCoverState>(
          'emits nothing when the pick fails',
          build: buildCubit,
          act: (cubit) => closeMidPick(
            cubit,
            (picked) =>
                picked.completeError(const CoverPhotoPickException('gone')),
          ),
          expect: () => const [
            RecipeCoverState(status: RecipeCoverStatus.picking),
          ],
        );
      });
    });

    blocTest<RecipeCoverCubit, RecipeCoverState>(
      'remove clears the kept name, the picked path and the failure',
      build: buildCubit,
      seed: () => const RecipeCoverState(
        keptFileName: 'kept.jpg',
        pickedPath: '/tmp/picked.jpg',
        failure: RecipeCoverFailure.other,
      ),
      act: (cubit) => cubit.remove(),
      expect: () => const [RecipeCoverState()],
    );
  });
}
