import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/recipes/recipes.dart';

import '../../helpers/helpers.dart';

void main() {
  group(RecipeImage, () {
    late Directory directory;

    final onePixelPng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
      '60e6kgAAAABJRU5ErkJggg==',
    );
    // Solid red, 40 by 20 and 20 by 40 pixels.
    final landscapePng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAACgAAAAUCAIAAABwJOjsAAAAJElEQVR4nO3NMQ0AAAwEofdv'
      'upVxCwk7uy3RrGKxWCwWi8WJB336HQ594lo5AAAAAElFTkSuQmCC',
    );
    final portraitPng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAABQAAAAoCAIAAABxU02MAAAAJElEQVR4nGP4z8BANiJf56jm'
      'Uc2jmkc1j2oe1TyqeVTziNcMAKCfHQ6SlAp5AAAAAElFTkSuQmCC',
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

    /// The pixel size the photo was decoded at.
    Size decodedSize(WidgetTester tester) {
      final image = tester.widget<RawImage>(find.byType(RawImage)).image!;
      return Size(image.width.toDouble(), image.height.toDouble());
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

    testWidgets('renders a readable file in the slot, labelled', (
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

      expect(
        tester.getSize(find.byType(Image)),
        equals(const Size.square(120)),
      );
      expect(find.byType(RecipePlaceholderImage), findsNothing);
      expect(find.bySemanticsLabel('Photo of Negroni'), findsOneWidget);
    });

    group('decodes so the shorter side fills the slot', () {
      // The test view's device pixel ratio is 3, so a 4-point slot needs 12
      // pixels on its shorter side.
      testWidgets('for a landscape photo', (tester) async {
        await pumpImage(
          tester,
          RecipeImage(
            path: writeFile('landscape.png', landscapePng),
            semanticLabel: 'Photo of Negroni',
            size: 4,
          ),
        );

        expect(decodedSize(tester), equals(const Size(24, 12)));
      });

      testWidgets('for a portrait photo', (tester) async {
        await pumpImage(
          tester,
          RecipeImage(
            path: writeFile('portrait.png', portraitPng),
            semanticLabel: 'Photo of Negroni',
            size: 4,
          ),
        );

        expect(decodedSize(tester), equals(const Size(12, 24)));
      });

      testWidgets('without upscaling a photo smaller than the slot', (
        tester,
      ) async {
        await pumpImage(
          tester,
          RecipeImage(
            path: writeFile('landscape.png', landscapePng),
            semanticLabel: 'Photo of Negroni',
            size: 120,
          ),
        );

        expect(decodedSize(tester), equals(const Size(40, 20)));
      });
    });

    testWidgets('paints a cached photo on its first frame', (tester) async {
      final path = writeFile('photo.png', onePixelPng);
      await pumpImage(
        tester,
        RecipeImage(path: path, semanticLabel: 'Photo of Negroni'),
      );

      await tester.pumpApp(
        Center(
          key: const ValueKey('rebuilt'),
          child: RecipeImage(path: path, semanticLabel: 'Photo of Negroni'),
        ),
      );

      expect(
        tester.widget<RawImage>(find.byType(RawImage)).image,
        isNotNull,
      );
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
      expect(
        find.bySemanticsLabel(tester.l10n.recipeImagePlaceholderLabel),
        findsOneWidget,
      );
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
      expect(
        find.bySemanticsLabel(tester.l10n.recipeImagePlaceholderLabel),
        findsOneWidget,
      );
    });

    unawaited(
      goldenTest(
        'renders a photo center-filled and clipped, or the placeholder',
        fileName: 'recipe_image',
        tags: [TestTag.golden],
        // Pumped outside the fake clock, so the photo's file load can finish:
        // a load started under it never completes.
        pumpWidget: (tester, widget) async {
          await tester.runAsync(() async {
            await tester.pumpWidget(widget);
            for (final element in find.byType(Image).evaluate()) {
              await precacheImage((element.widget as Image).image, element);
            }
          });
          await tester.pump();
        },
        builder: () {
          final directory = Directory.systemTemp.createTempSync('golden');
          final landscape = File('${directory.path}/landscape.png')
            ..writeAsBytesSync(landscapePng);
          return Localizations(
            locale: const Locale('en'),
            delegates: AppLocalizations.localizationsDelegates,
            child: FTheme(
              data: FTheme.neutral.light.touch,
              child: GoldenTestGroup(
                children: [
                  GoldenTestScenario(
                    name: 'landscape photo',
                    child: RecipeImage(
                      path: landscape.path,
                      semanticLabel: 'Photo of Negroni',
                      size: 120,
                    ),
                  ),
                  GoldenTestScenario(
                    name: 'no photo',
                    child: const RecipeImage(
                      path: null,
                      semanticLabel: 'Photo of Negroni',
                      size: 120,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  });
}
