import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:membar/recipes/recipes.dart';

import '../../helpers/helpers.dart';

void main() {
  group('RecipeImage', () {
    late Directory directory;

    final onePixelPng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
      '60e6kgAAAABJRU5ErkJggg==',
    );

    setUp(() {
      directory = Directory.systemTemp.createTempSync('recipe_image_test');
      addTearDown(() => directory.deleteSync(recursive: true));
    });

    String writeFile(String name, List<int> bytes) {
      final file = File('${directory.path}/$name')..writeAsBytesSync(bytes);
      return file.path;
    }

    // Image.file decodes on real I/O, which the test's fake clock never
    // advances, so the load is awaited outside it.
    Future<void> pumpImage(WidgetTester tester, RecipeImage image) async {
      await tester.runAsync(() async {
        await tester.pumpApp(Center(child: image));
        final element = tester.element(find.byType(Image));
        await precacheImage(
          tester.widget<Image>(find.byType(Image)).image,
          element,
          // The fallback cases load a file that fails on purpose.
          onError: (_, _) {},
        );
      });
      await tester.pump();
    }

    testWidgets('renders the placeholder without a path', (tester) async {
      await tester.pumpApp(
        const Center(
          child: RecipeImage(path: null, semanticLabel: 'Photo of Negroni'),
        ),
      );

      expect(find.byType(RecipePlaceholderImage), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('renders a readable file clipped and center-filled', (
      tester,
    ) async {
      await pumpImage(
        tester,
        RecipeImage(
          path: writeFile('photo.png', onePixelPng),
          semanticLabel: 'Photo of Negroni',
          size: 120,
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.fit, BoxFit.cover);
      expect(
        find.ancestor(of: find.byType(Image), matching: find.byType(ClipRRect)),
        findsOneWidget,
      );
      expect(tester.getSize(find.byType(Image)), const Size.square(120));
      expect(find.byType(RecipePlaceholderImage), findsNothing);
      expect(find.bySemanticsLabel('Photo of Negroni'), findsOneWidget);
    });

    testWidgets('contributes no label when excluded from semantics', (
      tester,
    ) async {
      await pumpImage(
        tester,
        RecipeImage(
          path: writeFile('photo.png', onePixelPng),
          semanticLabel: 'Photo of Negroni',
          excludeFromSemantics: true,
        ),
      );

      expect(find.byType(RecipePlaceholderImage), findsNothing);
      expect(find.bySemanticsLabel('Photo of Negroni'), findsNothing);
    });

    testWidgets('falls back to the placeholder for a missing file', (
      tester,
    ) async {
      await pumpImage(
        tester,
        RecipeImage(
          path: '${directory.path}/gone.png',
          semanticLabel: 'Photo of Negroni',
        ),
      );

      expect(find.byType(RecipePlaceholderImage), findsOneWidget);
      expect(find.bySemanticsLabel('No photo yet'), findsOneWidget);
      expect(find.bySemanticsLabel('Photo of Negroni'), findsNothing);
    });

    testWidgets('falls back to the placeholder for a corrupt file', (
      tester,
    ) async {
      await pumpImage(
        tester,
        RecipeImage(
          path: writeFile('corrupt.png', utf8.encode('not an image')),
          semanticLabel: 'Photo of Negroni',
        ),
      );

      expect(find.byType(RecipePlaceholderImage), findsOneWidget);
      expect(find.bySemanticsLabel('No photo yet'), findsOneWidget);
    });
  });
}
