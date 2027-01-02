import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../helpers/helpers.dart';

void main() {
  group('display widgets', () {
    /// Every badge, card, banner and progress indicator Membar uses, where it
    /// uses it: on its own, and as part of a list item.
    Widget buildSubject() => FScaffold(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LuiSpacing.spacing100,
          children: [
            const FailureBanner('The recipe could not be saved.'),
            SelectableTile(
              title: 'Negroni',
              subtitle: 'Gin, Campari',
              badge: 'In library',
              selected: false,
              onPress: () {},
            ),
            RecipeTile(
              recipe: Recipe(libraryId: 'cocktails', name: 'Daiquiri'),
              problematic: true,
              onPress: () {},
            ),
            const Wrap(
              spacing: LuiSpacing.spacing100,
              children: [
                LuiTag(label: 'Rocks'),
                LuiTag(label: 'Stirred', variant: LuiTagVariant.accent),
                LuiTag(label: 'Bitter', variant: LuiTagVariant.outline),
              ],
            ),
            const LuiCard(child: Text('Say it out loud')),
            const LuiCard(sunken: true, child: Text('Negroni, front')),
            const Center(child: LuiSpinner(busyLabel: 'Loading')),
          ],
        ),
      ),
    );

    void useTextScale(WidgetTester tester, double scale) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    void useBrightness(WidgetTester tester, Brightness brightness) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }

    testWidgets('read their text once', (tester) async {
      await tester.pumpApp(buildSubject());

      for (final text in ['Rocks', 'Stirred', 'Say it out loud']) {
        expect(find.bySemanticsLabel(text), findsOneWidget, reason: text);
      }
    }, tags: TestTag.a11y);

    testWidgets('announce a failure as one live region', (tester) async {
      await tester.pumpApp(buildSubject());

      final failure = find.bySemanticsLabel('The recipe could not be saved.');
      expect(failure, findsOneWidget);
      expect(tester.getSemantics(failure), isSemantics(isLiveRegion: true));
    }, tags: TestTag.a11y);

    testWidgets('say that something is loading', (tester) async {
      await tester.pumpApp(buildSubject());

      expect(tester.findLoading(), findsOneWidget);
    }, tags: TestTag.a11y);

    testWidgets('are read as part of the list item that holds them', (
      tester,
    ) async {
      await tester.pumpApp(buildSubject());
      final practice = tester.l10n.recipeProblematicBadge;

      expect(
        find.bySemanticsLabel('Negroni, Gin, Campari, In library'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('Daiquiri.*$practice', dotAll: true)),
        findsOneWidget,
      );
      for (final badge in ['In library', practice]) {
        expect(find.bySemanticsLabel(badge), findsNothing, reason: badge);
      }
    }, tags: TestTag.a11y);

    for (final brightness in Brightness.values) {
      testWidgets('have readable text in the ${brightness.name} theme', (
        tester,
      ) async {
        useBrightness(tester, brightness);
        await tester.pumpApp(buildSubject());

        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }, tags: TestTag.a11y);
    }

    testWidgets('fit a phone at 200% text', (tester) async {
      tester.view.physicalSize = const Size(360, 720) * 3;
      addTearDown(tester.view.reset);
      useTextScale(tester, 2);

      await tester.pumpApp(buildSubject());

      expect(tester.takeException(), isNull);
    }, tags: TestTag.a11y);
  });
}
