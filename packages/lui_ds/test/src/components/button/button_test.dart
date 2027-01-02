import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds/src/components/button/button_spinner.dart';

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
      WidgetStatesController? statesController,
    }) => LuiButton(
      label: 'Save',
      variant: variant,
      onPressed: enabled ? onPressed ?? () {} : null,
      block: block,
      icon: icon,
      busyLabel: busyLabel,
      statesController: statesController,
    );

    final subject = find.byType(LuiButton);
    final visual = find.descendant(
      of: subject,
      matching: find.byType(Container),
    );

    testWidgets('calls onPressed on a tap, Enter and Space', (tester) async {
      var presses = 0;
      await tester.pumpLui(buildSubject(onPressed: () => presses++));

      await tester.tap(subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);

      expect(presses, 3);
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

    testWidgets('a ghost button is hit 48dp high around a 36dp visual', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpLui(
        buildSubject(
          variant: LuiButtonVariant.ghost,
          onPressed: () => presses++,
        ),
      );

      expect(tester.getSize(visual).height, 36);
      expect(tester.getSize(subject).height, 48);
      await tester.tapAt(tester.getRect(subject).topCenter);
      expect(presses, 1);
    });

    testWidgets('shows an icon before the label', (tester) async {
      await tester.pumpLui(buildSubject(icon: LuiIcons.plus));

      expect(
        tester.getCenter(find.byIcon(LuiIcons.plus)).dx,
        lessThan(tester.getTopLeft(find.text('Save')).dx),
      );
    });

    testWidgets('fills the width only as a block', (tester) async {
      await tester.pumpLui(
        SizedBox(width: 300, child: Center(child: buildSubject())),
      );
      expect(tester.getSize(visual).width, lessThan(300));

      await tester.pumpLui(
        SizedBox(width: 300, child: Center(child: buildSubject(block: true))),
      );
      expect(tester.getSize(visual).width, 300);
    });

    testWidgets('a disabled button is dimmed and reads as disabled', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(enabled: false));

      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.45);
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

        expect(presses, 0);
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

        expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
      });
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      for (final variant in LuiButtonVariant.values) {
        group('${variant.name} in $themeName', () {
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

              final fill =
                  (tester.widget<Container>(visual).decoration!
                          as BoxDecoration)
                      .color;
              expect(fill, state == null ? isNull : isNotNull);
              final foreground = tester
                  .widget<Text>(find.text('Save'))
                  .style!
                  .color!;
              for (final ground in [
                theme.colors.background,
                theme.colors.surface,
              ]) {
                final behind = fill == null
                    ? ground
                    : Color.alphaBlend(fill, ground);
                expect(
                  _contrast(foreground, behind),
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
            expect(tester.getSize(subject).height, greaterThan(48));
          });
        });
      }
    }
  });
}

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}
