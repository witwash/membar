import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';

import '../../helpers/helpers.dart';

void main() {
  group('showPhotoSourceSheet', () {
    /// Opens the sheet and returns a function reading what it resolved to
    /// once it has closed.
    Future<CoverPhotoSource? Function()> openSheet(WidgetTester tester) async {
      CoverPhotoSource? result;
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
      final l10n = tester.l10n;

      expect(find.text(l10n.recipePhotoSourceTitle), findsOneWidget);
      expect(find.text(l10n.recipePhotoSourceCamera), findsOneWidget);
      expect(find.text(l10n.recipePhotoSourceGallery), findsOneWidget);
    });

    testWidgets('marks its title as a heading', (tester) async {
      final semantics = tester.ensureSemantics();
      await openSheet(tester);

      expect(
        tester.getSemantics(find.text(tester.l10n.recipePhotoSourceTitle)),
        isSemantics(isHeader: true),
      );
      semantics.dispose();
    });

    testWidgets('resolves to the camera from Take photo', (tester) async {
      final result = await openSheet(tester);

      await tester.tap(find.text(tester.l10n.recipePhotoSourceCamera));
      await tester.pumpAndSettle();

      expect(result(), equals(CoverPhotoSource.camera));
      expect(find.text(tester.l10n.recipePhotoSourceCamera), findsNothing);
    });

    testWidgets('resolves to the gallery from Choose from library', (
      tester,
    ) async {
      final result = await openSheet(tester);

      await tester.tap(find.text(tester.l10n.recipePhotoSourceGallery));
      await tester.pumpAndSettle();

      expect(result(), equals(CoverPhotoSource.gallery));
    });

    testWidgets('resolves to null when dismissed', (tester) async {
      final result = await openSheet(tester);

      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.text(tester.l10n.recipePhotoSourceCamera), findsNothing);
      expect(result(), isNull);
    });
  });
}
