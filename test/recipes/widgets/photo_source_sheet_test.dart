import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';

import '../../helpers/helpers.dart';

void main() {
  group('showPhotoSourceSheet', () {
    /// Opens the sheet and returns a function reading what it resolved to
    /// once it has closed.
    Future<ImageSource? Function()> openSheet(WidgetTester tester) async {
      ImageSource? result;
      await tester.pumpApp(
        Builder(
          builder: (context) => FButton(
            onPress: () async => result = await showPhotoSourceSheet(context),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      return () => result;
    }

    testWidgets('offers the camera and the photo library', (tester) async {
      await openSheet(tester);

      expect(find.text('Add a cover photo'), findsOneWidget);
      expect(find.text('Take photo'), findsOneWidget);
      expect(find.text('Choose from library'), findsOneWidget);
    });

    testWidgets('resolves to the camera from Take photo', (tester) async {
      final result = await openSheet(tester);

      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();

      expect(result(), ImageSource.camera);
      expect(find.text('Take photo'), findsNothing);
    });

    testWidgets('resolves to the gallery from Choose from library', (
      tester,
    ) async {
      final result = await openSheet(tester);

      await tester.tap(find.text('Choose from library'));
      await tester.pumpAndSettle();

      expect(result(), ImageSource.gallery);
    });

    testWidgets('resolves to null when dismissed', (tester) async {
      final result = await openSheet(tester);

      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.text('Take photo'), findsNothing);
      expect(result(), isNull);
    });
  });
}
