import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/ui/ui.dart';

import '../helpers/helpers.dart';

void main() {
  group('buttons', () {
    late List<String> pressed;

    setUp(() => pressed = []);

    /// Every kind of button Membar uses, where it uses it: in a header, on its
    /// own, and as the action of a list item.
    Widget buildSubject({bool enabled = true}) {
      VoidCallback? press(String label) =>
          enabled ? () => pressed.add(label) : null;

      return FScaffold(
        header: FHeader.nested(
          title: const Text('Title'),
          prefixes: [
            LuiIconButton(
              icon: LuiIcons.arrowLeft,
              semanticLabel: 'Back',
              onPressed: press('Back'),
            ),
          ],
          suffixes: [
            LuiIconButton(
              icon: LuiIcons.plus,
              semanticLabel: 'Add',
              onPressed: press('Add'),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LuiSpacing.spacing100,
            children: [
              LuiButton(label: 'Save', onPressed: press('Save')),
              LuiButton(
                label: 'Cancel',
                variant: LuiButtonVariant.secondary,
                icon: LuiIcons.camera,
                onPressed: press('Cancel'),
              ),
              LuiButton(
                label: 'Skip',
                variant: LuiButtonVariant.ghost,
                onPressed: press('Skip'),
              ),
              LuiButton(
                label: 'Discard',
                variant: LuiButtonVariant.destructive,
                onPressed: press('Discard'),
              ),
              FTileGroup(
                children: [
                  FTile(
                    title: const Text('Gin'),
                    suffix: TileIconButton(
                      icon: LuiIcons.trash,
                      semanticLabel: 'Delete Gin',
                      onPressed: press('Delete Gin'),
                    ),
                    onPress: () => pressed.add('Gin'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    /// The buttons in reading order. The list item that holds Delete Gin is a
    /// keyboard stop of its own, just before it.
    const labels = [
      'Back',
      'Add',
      'Save',
      'Cancel',
      'Skip',
      'Discard',
      'Delete Gin',
    ];
    final stops = [...labels]..insert(labels.length - 1, 'Gin');

    void useTextScale(WidgetTester tester, double scale) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    void useBrightness(WidgetTester tester, Brightness brightness) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }

    testWidgets('are announced once each, as enabled buttons', (tester) async {
      await tester.pumpApp(buildSubject());

      for (final label in labels) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
          reason: label,
        );
      }
    }, tags: TestTag.a11y);

    testWidgets('are announced as focusable', (tester) async {
      await tester.pumpApp(buildSubject());

      for (final label in labels) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(isFocusable: true),
          reason: label,
        );
      }
    }, tags: TestTag.a11y);

    testWidgets('are announced as disabled without a callback', (tester) async {
      await tester.pumpApp(buildSubject(enabled: false));

      for (final label in labels) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            hasTapAction: false,
          ),
          reason: label,
        );
      }
    }, tags: TestTag.a11y);

    testWidgets('activate from a tap', (tester) async {
      await tester.pumpApp(buildSubject());

      for (final label in labels) {
        await tester.tap(findButton(label));
        await tester.pumpAndSettle();
      }

      expect(pressed, equals(labels));
    }, tags: TestTag.a11y);

    testWidgets('activate from a screen reader', (tester) async {
      await tester.pumpApp(buildSubject());

      for (final label in labels) {
        tester.semantics.tap(find.semantics.byLabel(label));
        await tester.pumpAndSettle();
      }

      expect(pressed, equals(labels));
    }, tags: TestTag.a11y);

    testWidgets('activate once from a slow press, and never the list item '
        'behind them', (tester) async {
      await tester.pumpApp(buildSubject());

      for (final label in labels) {
        await tester.longPress(findButton(label));
        await tester.pumpAndSettle();
      }

      expect(pressed, equals(labels));
    }, tags: TestTag.a11y);

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('are one Tab stop each, in reading order, that '
          '${key.debugName} activates', (tester) async {
        await tester.pumpApp(buildSubject());

        for (final _ in stops) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
        }

        expect(pressed, equals(stops));
      }, tags: TestTag.a11y);
    }

    testWidgets('are skipped by Tab when disabled', (tester) async {
      await tester.pumpApp(buildSubject(enabled: false));

      for (final _ in stops) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        for (final label in labels) {
          expect(
            tester.getSemantics(find.bySemanticsLabel(label)),
            isSemantics(isFocused: false),
            reason: label,
          );
        }
      }
    }, tags: TestTag.a11y);

    testWidgets('have a 48dp labelled tap target', (tester) async {
      await tester.pumpApp(buildSubject());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }, tags: TestTag.a11y);

    for (final brightness in Brightness.values) {
      testWidgets('have readable labels in the ${brightness.name} theme', (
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
      for (final label in labels) {
        expect(findButton(label), findsOneWidget, reason: label);
      }
    }, tags: TestTag.a11y);
  });
}
