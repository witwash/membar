import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

class _MockImagePicker extends Mock implements ImagePicker {}

void main() {
  group(CoverPhotoPicker, () {
    late ImagePicker imagePicker;
    late CoverPhotoPicker picker;

    setUpAll(() => registerFallbackValue(ImageSource.camera));

    setUp(() {
      imagePicker = _MockImagePicker();
      picker = CoverPhotoPicker(imagePicker: imagePicker);
    });

    void stubPick(Future<XFile?> Function() answer) => when(
      () => imagePicker.pickImage(
        source: any(named: 'source'),
        maxWidth: any(named: 'maxWidth'),
        maxHeight: any(named: 'maxHeight'),
        imageQuality: any(named: 'imageQuality'),
      ),
    ).thenAnswer((_) => answer());

    test('can be built with the plugin by default', () {
      expect(CoverPhotoPicker(), isA<CoverPhotoPicker>());
    });

    for (final (source, imageSource) in [
      (CoverPhotoSource.camera, ImageSource.camera),
      (CoverPhotoSource.gallery, ImageSource.gallery),
    ]) {
      test('asks the ${imageSource.name} for a downscaled photo', () async {
        stubPick(() async => XFile('/tmp/picked.jpg'));

        await picker.pick(source);

        verify(
          () => imagePicker.pickImage(
            source: imageSource,
            maxWidth: 1600,
            maxHeight: 1600,
            imageQuality: 85,
          ),
        ).called(1);
      });
    }

    test('returns the path of the picked photo', () async {
      stubPick(() async => XFile('/tmp/picked.jpg'));

      expect(
        await picker.pick(CoverPhotoSource.camera),
        equals('/tmp/picked.jpg'),
      );
    });

    test('returns null when the user cancels', () async {
      stubPick(() async => null);

      expect(await picker.pick(CoverPhotoSource.camera), isNull);
    });

    for (final code in ['camera_access_denied', 'photo_access_denied']) {
      test('throws $CoverPhotoAccessDeniedException on $code', () async {
        stubPick(() async => throw PlatformException(code: code));

        await expectLater(
          picker.pick(CoverPhotoSource.camera),
          throwsA(isA<CoverPhotoAccessDeniedException>()),
        );
      });
    }

    test(
      'throws $CoverPhotoPickException on any other platform failure',
      () async {
        final failure = PlatformException(code: 'no_available_camera');
        stubPick(() async => throw failure);

        await expectLater(
          picker.pick(CoverPhotoSource.camera),
          throwsA(
            isA<CoverPhotoPickException>().having(
              (exception) => exception.cause,
              'cause',
              same(failure),
            ),
          ),
        );
      },
    );

    test('$CoverPhotoPickException names its cause', () {
      expect(
        const CoverPhotoPickException('boom').toString(),
        equals('CoverPhotoPickException: boom'),
      );
    });
  });
}
