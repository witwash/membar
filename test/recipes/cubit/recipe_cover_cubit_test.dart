import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';

class _MockImagePicker extends Mock implements ImagePicker {}

void main() {
  group('RecipeCoverCubit', () {
    late ImagePicker imagePicker;

    setUpAll(() => registerFallbackValue(ImageSource.camera));

    setUp(() => imagePicker = _MockImagePicker());

    RecipeCoverCubit buildCubit({String? keptFileName}) =>
        RecipeCoverCubit(imagePicker: imagePicker, keptFileName: keptFileName);

    void stubPick(Future<XFile?> Function() answer) => when(
      () => imagePicker.pickImage(
        source: any(named: 'source'),
        maxWidth: any(named: 'maxWidth'),
        maxHeight: any(named: 'maxHeight'),
        imageQuality: any(named: 'imageQuality'),
      ),
    ).thenAnswer((_) => answer());

    test('initial state carries the kept file name', () {
      final cubit = buildCubit(keptFileName: 'kept.jpg');
      addTearDown(cubit.close);

      expect(cubit.state, const RecipeCoverState(keptFileName: 'kept.jpg'));
      expect(cubit.state.hasPhoto, isTrue);
    });

    test('initial state without a kept file has no photo', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      expect(cubit.state.hasPhoto, isFalse);
    });

    group('pick', () {
      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'emits picking, then the picked path, asking for a downscaled photo',
        setUp: () => stubPick(() async => XFile('/tmp/picked.jpg')),
        build: () => buildCubit(keptFileName: 'kept.jpg'),
        act: (cubit) => cubit.pick(ImageSource.gallery),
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
        verify: (_) => verify(
          () => imagePicker.pickImage(
            source: ImageSource.gallery,
            maxWidth: 1600,
            maxHeight: 1600,
            imageQuality: 85,
          ),
        ).called(1),
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'returns to idle with nothing changed when the user cancels',
        setUp: () => stubPick(() async => null),
        build: () => buildCubit(keptFileName: 'kept.jpg'),
        act: (cubit) => cubit.pick(ImageSource.camera),
        expect: () => const [
          RecipeCoverState(
            keptFileName: 'kept.jpg',
            status: RecipeCoverStatus.picking,
          ),
          RecipeCoverState(keptFileName: 'kept.jpg'),
        ],
      );

      for (final code in ['camera_access_denied', 'photo_access_denied']) {
        blocTest<RecipeCoverCubit, RecipeCoverState>(
          'reports refused access on $code',
          setUp: () =>
              stubPick(() async => throw PlatformException(code: code)),
          build: buildCubit,
          act: (cubit) => cubit.pick(ImageSource.camera),
          expect: () => const [
            RecipeCoverState(status: RecipeCoverStatus.picking),
            RecipeCoverState(failure: RecipeCoverFailure.accessDenied),
          ],
        );
      }

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'reports any other platform failure as other',
        setUp: () => stubPick(
          () async => throw PlatformException(code: 'no_available_camera'),
        ),
        build: buildCubit,
        act: (cubit) => cubit.pick(ImageSource.camera),
        expect: () => const [
          RecipeCoverState(status: RecipeCoverStatus.picking),
          RecipeCoverState(failure: RecipeCoverFailure.other),
        ],
      );

      blocTest<RecipeCoverCubit, RecipeCoverState>(
        'clears a failure once a pick succeeds',
        setUp: () => stubPick(() async => XFile('/tmp/picked.jpg')),
        build: buildCubit,
        seed: () => const RecipeCoverState(
          failure: RecipeCoverFailure.accessDenied,
        ),
        act: (cubit) => cubit.pick(ImageSource.camera),
        expect: () => const [
          RecipeCoverState(
            status: RecipeCoverStatus.picking,
            failure: RecipeCoverFailure.accessDenied,
          ),
          RecipeCoverState(pickedPath: '/tmp/picked.jpg'),
        ],
      );

      test('emits nothing once closed while the picker is open', () async {
        final picked = Completer<XFile?>();
        stubPick(() => picked.future);
        final cubit = buildCubit();
        final states = <RecipeCoverState>[];
        final subscription = cubit.stream.listen(states.add);
        addTearDown(subscription.cancel);

        final pick = cubit.pick(ImageSource.camera);
        await cubit.close();
        picked.complete(XFile('/tmp/picked.jpg'));
        await pick;

        expect(states, const [
          RecipeCoverState(status: RecipeCoverStatus.picking),
        ]);
      });

      test('emits nothing once closed when the picker then fails', () async {
        final picked = Completer<XFile?>();
        stubPick(() => picked.future);
        final cubit = buildCubit();

        final pick = cubit.pick(ImageSource.camera);
        await cubit.close();
        picked.completeError(PlatformException(code: 'camera_access_denied'));

        await expectLater(pick, completes);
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
