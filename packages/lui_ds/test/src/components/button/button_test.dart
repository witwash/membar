import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds/src/components/button/button_spinner.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiButton, () {
    Widget buildSubject({
      LuiButtonVariant variant = LuiButtonVariant.primary,
      VoidCallback? onPressed,
      bool enabled = true,
      bool block = false,
      IconData? icon,
      String? busyLabel,
      FocusNode? focusNode,
      WidgetStatesController? statesController,
    }) => LuiButton(
      label: 'Save',
      variant: variant,
      onPressed: enabled ? onPressed ?? () {} : null,
      block: block,
      icon: icon,
      busyLabel: busyLabel,
      focusNode: focusNode,
      statesController: statesController,
    );

    final subject = find.byType(LuiButton);
    final visual = find.descendant(
      of: subject,
      matching: find.byType(Container),
    );

    BoxDecoration decoration(WidgetTester tester) =>
        tester.widget<Container>(visual).decoration! as BoxDecoration;

    Color foreground(WidgetTester tester) =>
        tester.widget<Text>(find.text('Save')).style!.color!;

    testWidgets('calls onPressed on a tap', (tester) async {
      var presses = 0;
      await tester.pumpLui(buildSubject(onPressed: () => presses++));

      await tester.tap(subject);

      expect(presses, equals(1));
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('calls onPressed on ${key.debugName} when focused', (
        tester,
      ) async {
        var presses = 0;
        await tester.pumpLui(buildSubject(onPressed: () => presses++));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(key);

        expect(presses, equals(1));
      });
    }

    testWidgets('takes the focus through its focusNode', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpLui(buildSubject(focusNode: node));

      node.requestFocus();
      await tester.pump();

      expect(
        tester.getSemantics(subject),
        isSemantics(label: 'Save', isFocused: true),
      );
    });

    testWidgets('shows the focus ring only in keyboard highlight mode', (
      tester,
    ) async {
      bool ringVisible() =>
          tester.widget<LuiFocusRing>(find.byType(LuiFocusRing)).visible;

      tester.useTouchHighlight();
      await tester.pumpLui(buildSubject());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringVisible(), isFalse);

      tester.useKeyboardHighlight();
      await tester.pump();
      expect(ringVisible(), isTrue);
    });

    testWidgets('keeps a 48dp hit area around the 36dp ghost visual', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpLui(
        buildSubject(
          variant: LuiButtonVariant.ghost,
          onPressed: () => presses++,
        ),
      );

      expect(tester.getSize(visual).height, equals(36));
      expect(tester.getSize(subject).height, equals(48));
      await tester.tapAt(tester.getRect(subject).topCenter);
      expect(presses, equals(1));
    });

    testWidgets('shows an icon before the label', (tester) async {
      await tester.pumpLui(buildSubject(icon: LuiIcons.plus));

      expect(
        tester.getCenter(find.byIcon(LuiIcons.plus)).dx,
        lessThan(tester.getTopLeft(find.text('Save')).dx),
      );
    });

    testWidgets('is as wide as its content by default', (tester) async {
      await tester.pumpLui(
        SizedBox(width: 300, child: Center(child: buildSubject())),
      );

      expect(tester.getSize(visual).width, lessThan(300));
    });

    testWidgets('fills the width as a block', (tester) async {
      await tester.pumpLui(
        SizedBox(width: 300, child: Center(child: buildSubject(block: true))),
      );

      expect(tester.getSize(visual).width, equals(300));
    });

    testWidgets('draws the press wash over the hover wash', (tester) async {
      final controller = WidgetStatesController({WidgetState.hovered});
      addTearDown(controller.dispose);
      await tester.pumpLui(buildSubject(statesController: controller));
      final hovered = decoration(tester).color!;

      controller.update(WidgetState.pressed, true);
      await tester.pump();

      expect(decoration(tester).color!.a, greaterThan(hovered.a));
    });

    testWidgets('is dimmed and reads as disabled when onPressed is null', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(enabled: false));

      expect(
        tester.widget<Opacity>(find.byType(Opacity)).opacity,
        equals(0.45),
      );
      expect(
        tester.getSemantics(find.byType(LuiInteractive)),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          isFocusable: false,
          hasTapAction: false,
        ),
      );
    });

    group('with a busyLabel', () {
      testWidgets('swaps icon and label for a spinner and the busy label', (
        tester,
      ) async {
        var presses = 0;
        await tester.pumpLui(
          buildSubject(
            icon: LuiIcons.plus,
            busyLabel: 'Saving',
            onPressed: () => presses++,
          ),
        );
        await tester.tap(subject);

        expect(presses, equals(0));
        expect(find.byType(ButtonSpinner), findsOneWidget);
        expect(find.byIcon(LuiIcons.plus), findsNothing);
        expect(find.text('Save'), findsNothing);
        expect(
          tester.getSemantics(find.byType(LuiInteractive)),
          isSemantics(label: 'Saving', isLiveRegion: true, isEnabled: false),
        );
      });

      testWidgets('is not dimmed, even with no onPressed', (tester) async {
        await tester.pumpLui(buildSubject(enabled: false, busyLabel: 'Saving'));

        expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, equals(1));
      });
    });

    testWidgets('scales its icon with the text', (tester) async {
      await tester.pumpLui(buildSubject(icon: LuiIcons.plus), textScale: 2);

      expect(tester.getSize(find.byIcon(LuiIcons.plus)).width, equals(36));
    });

    testWidgets('scales its spinner with the text', (tester) async {
      await tester.pumpLui(buildSubject(busyLabel: 'Saving'), textScale: 2);

      expect(tester.getSize(find.byType(ButtonSpinner)).width, equals(36));
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      for (final variant in LuiButtonVariant.values) {
        group('${variant.name} in $themeName', () {
          testWidgets('has its own label and outline colors', (tester) async {
            await tester.pumpLui(buildSubject(variant: variant), theme: theme);

            final colors = theme.colors;
            final (label, outline) = switch (variant) {
              LuiButtonVariant.primary => (
                colors.accentText,
                colors.accentBorder,
              ),
              LuiButtonVariant.secondary => (colors.text, colors.border),
              LuiButtonVariant.ghost => (colors.accentText, null),
              LuiButtonVariant.destructive => (
                colors.dangerText,
                colors.danger,
              ),
            };
            expect(foreground(tester), equals(label));
            expect(decoration(tester).border?.top.color, equals(outline));
          });

          testWidgets('meets the tap target and label guidelines', (
            tester,
          ) async {
            await tester.pumpLui(buildSubject(variant: variant), theme: theme);

            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          });

          // Computed rather than left to textContrastGuideline, which samples
          // antialiased pixels and cannot tell a wash from the background.
          for (final state in [
            null,
            WidgetState.hovered,
            WidgetState.pressed,
          ]) {
            testWidgets('has 4.5:1 text when ${state?.name ?? 'at rest'}', (
              tester,
            ) async {
              final controller = WidgetStatesController({?state});
              addTearDown(controller.dispose);
              await tester.pumpLui(
                buildSubject(variant: variant, statesController: controller),
                theme: theme,
              );

              final fill = decoration(tester).color;
              expect(fill, state == null ? isNull : isNotNull);
              for (final ground in [
                theme.colors.background,
                theme.colors.surface,
                theme.colors.surfaceSunken,
              ]) {
                final behind = fill == null
                    ? ground
                    : Color.alphaBlend(fill, ground);
                expect(
                  contrast(foreground(tester), behind),
                  greaterThanOrEqualTo(4.5),
                );
              }
            });
          }

          testWidgets('wraps its label at 2× text scale', (tester) async {
            await tester.pumpLui(
              SizedBox(
                width: 120,
                child: LuiButton(
                  label: 'Browse the starter catalog',
                  icon: LuiIcons.bookOpen,
                  variant: variant,
                  onPressed: () {},
                ),
              ),
              theme: theme,
              textScale: 2,
            );

            expect(tester.takeException(), isNull);
            // One line is 15 × 1.35 × 2 = 40.5 high.
            expect(
              tester.getSize(find.text('Browse the starter catalog')).height,
              greaterThanOrEqualTo(81),
            );
          });
        });
      }
    }
  });
}
