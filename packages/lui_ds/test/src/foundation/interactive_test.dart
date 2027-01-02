import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../helpers/pump_lui.dart';

void main() {
  group(LuiInteractive, () {
    late int presses;
    late Set<WidgetState> states;

    setUp(() {
      presses = 0;
      states = {};
    });

    void press() => presses++;

    Widget buildSubject({
      bool enabled = true,
      bool busy = false,
      String? semanticLabel,
      FocusNode? focusNode,
      WidgetStatesController? statesController,
    }) => LuiInteractive(
      onPressed: enabled ? press : null,
      busy: busy,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      builder: (context, current) {
        states = {...current};
        return const SizedBox.square(dimension: 20, child: Text('Stir'));
      },
    );

    final subject = find.byType(LuiInteractive);

    testWidgets('activates on a tap at the edge of the 48dp hit area', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject());

      expect(tester.getSize(subject), equals(const Size(48, 48)));
      await tester.tapAt(tester.getTopLeft(subject) + const Offset(1, 1));
      await tester.tapAt(tester.getBottomRight(subject) - const Offset(1, 1));

      expect(presses, equals(2));
    });

    for (final key in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.numpadEnter,
      LogicalKeyboardKey.space,
    ]) {
      testWidgets('activates on ${key.debugName} when focused', (tester) async {
        await tester.pumpLui(buildSubject());

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(key);

        expect(presses, equals(1));
      });
    }

    testWidgets(
      'activates on $ButtonActivateIntent, which web sends for Enter',
      (tester) async {
        await tester.pumpLui(buildSubject());

        Actions.invoke(
          tester.element(find.text('Stir')),
          const ButtonActivateIntent(),
        );

        expect(presses, equals(1));
      },
    );

    testWidgets('is pressed while a pointer is down', (tester) async {
      await tester.pumpLui(buildSubject());

      final gesture = await tester.startGesture(tester.getCenter(subject));
      await tester.pump(kPressTimeout);
      expect(states, equals({WidgetState.pressed}));

      await gesture.up();
      await tester.pump();
      expect(states, isEmpty);
    });

    testWidgets('stops being pressed when the gesture is cancelled', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject());

      final gesture = await tester.startGesture(tester.getCenter(subject));
      await tester.pump(kPressTimeout);
      await gesture.cancel();
      await tester.pump();

      expect(states, isEmpty);
      expect(presses, equals(0));
    });

    testWidgets('stops being pressed when disabled mid-press', (tester) async {
      await tester.pumpLui(buildSubject());
      final gesture = await tester.startGesture(tester.getCenter(subject));
      await tester.pump(kPressTimeout);

      await tester.pumpLui(buildSubject(enabled: false));
      expect(states, equals({WidgetState.disabled}));

      await gesture.up();
      expect(presses, equals(0));
    });

    testWidgets('is hovered while a mouse is over it', (tester) async {
      tester.useKeyboardHighlight();
      await tester.pumpLui(buildSubject());

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(subject));
      await tester.pump();
      expect(states, equals({WidgetState.hovered}));

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(states, isEmpty);
    });

    group('focused', () {
      testWidgets('is reported in keyboard highlight mode', (tester) async {
        tester.useKeyboardHighlight();
        await tester.pumpLui(buildSubject());

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(states, equals({WidgetState.focused}));
      });

      testWidgets('is not reported in touch highlight mode', (tester) async {
        tester.useTouchHighlight();
        await tester.pumpLui(buildSubject());

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(
          Focus.of(tester.element(find.text('Stir'))).hasPrimaryFocus,
          isTrue,
        );
        expect(states, isEmpty);
      });
    });

    group('clicked with a mouse', () {
      testWidgets('takes the focus from another control, so Enter repeats the '
          'click', (tester) async {
        var otherPresses = 0;
        await tester.pumpLui(
          Column(
            children: [
              LuiInteractive(
                onPressed: () => otherPresses++,
                builder: (context, _) => const Text('Shake'),
              ),
              buildSubject(),
            ],
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);

        await tester.tap(find.text('Stir'), kind: PointerDeviceKind.mouse);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);

        expect(presses, equals(2));
        expect(otherPresses, equals(0));
      });

      testWidgets('shows no focus until the keyboard moves it there', (
        tester,
      ) async {
        tester.useKeyboardHighlight();
        await tester.pumpLui(buildSubject());

        await tester.tap(subject, kind: PointerDeviceKind.mouse);
        await tester.pump();
        expect(
          Focus.of(tester.element(find.text('Stir'))).hasPrimaryFocus,
          isTrue,
        );
        expect(states, isNot(contains(WidgetState.focused)));

        FocusManager.instance.primaryFocus!.unfocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(states, contains(WidgetState.focused));
      });

      testWidgets('leaves the focus where onPressed moves it', (tester) async {
        tester.useKeyboardHighlight();
        final next = FocusNode();
        addTearDown(next.dispose);
        await tester.pumpLui(
          Column(
            children: [
              LuiInteractive(
                onPressed: next.requestFocus,
                builder: (context, current) {
                  states = {...current};
                  return const Text('Stir');
                },
              ),
              Focus(focusNode: next, child: const Text('Notes')),
            ],
          ),
        );

        await tester.tap(subject, kind: PointerDeviceKind.mouse);
        await tester.pump();
        expect(next.hasPrimaryFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(states, contains(WidgetState.focused));
      });

      testWidgets('keeps showing the focus the keyboard gave it', (
        tester,
      ) async {
        tester.useKeyboardHighlight();
        await tester.pumpLui(buildSubject());
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);

        await tester.tap(subject, kind: PointerDeviceKind.mouse);
        await tester.pump();

        expect(states, contains(WidgetState.focused));
      });
    });

    testWidgets('leaves the focus where it is when touched', (tester) async {
      final field = FocusNode();
      addTearDown(field.dispose);
      await tester.pumpLui(
        Column(
          children: [
            Focus(focusNode: field, child: const Text('Notes')),
            buildSubject(),
          ],
        ),
      );
      field.requestFocus();
      await tester.pump();

      await tester.tap(find.text('Stir'));
      await tester.pump();

      expect(presses, equals(1));
      expect(field.hasPrimaryFocus, isTrue);
    });

    testWidgets('takes the focus through its focusNode', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpLui(buildSubject(focusNode: node));

      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(presses, equals(1));
    });

    testWidgets('leaves its focusNode usable once it is gone', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpLui(buildSubject(focusNode: node));

      await tester.pumpLui(const SizedBox());

      // A disposed node throws here.
      expect(() => node.addListener(() {}), returnsNormally);
    });

    group('disabled', () {
      testWidgets('ignores taps and the keyboard, and takes no focus', (
        tester,
      ) async {
        await tester.pumpLui(buildSubject(enabled: false));

        await tester.tap(subject);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);

        expect(presses, equals(0));
        expect(Focus.of(tester.element(find.text('Stir'))).hasFocus, isFalse);
        expect(states, equals({WidgetState.disabled}));
      });
    });

    group('busy', () {
      testWidgets('keeps the focus but ignores activation', (tester) async {
        await tester.pumpLui(buildSubject());
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);

        await tester.pumpLui(buildSubject(busy: true));
        await tester.pump();
        await tester.tap(subject);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        Actions.invoke(
          tester.element(find.text('Stir')),
          const ButtonActivateIntent(),
        );

        expect(presses, equals(0));
        expect(
          Focus.of(tester.element(find.text('Stir'))).hasPrimaryFocus,
          isTrue,
        );
        expect(states, isNot(contains(WidgetState.disabled)));
      });
    });

    testWidgets('is busy rather than disabled with no onPressed', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(enabled: false, busy: true));

      expect(states, isEmpty);
    });

    group('semantics', () {
      testWidgets('is one enabled button named by its text', (tester) async {
        await tester.pumpLui(buildSubject());

        expect(
          tester.getSemantics(subject),
          isSemantics(
            label: 'Stir',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            isLiveRegion: false,
            hasTapAction: true,
          ),
        );
      });

      testWidgets('activates on the screen reader tap action', (tester) async {
        await tester.pumpLui(buildSubject());

        tester.semantics.tap(find.semantics.byLabel('Stir'));

        expect(presses, equals(1));
      });

      testWidgets('semanticLabel replaces the text', (tester) async {
        await tester.pumpLui(buildSubject(semanticLabel: 'Stir for 30s'));

        expect(
          tester.getSemantics(subject),
          isSemantics(label: 'Stir for 30s', isButton: true),
        );
        expect(find.bySemanticsLabel('Stir'), findsNothing);
      });

      testWidgets('is disabled, with no tap action, when disabled', (
        tester,
      ) async {
        await tester.pumpLui(buildSubject(enabled: false));

        expect(
          tester.getSemantics(subject),
          isSemantics(
            label: 'Stir',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            isFocusable: false,
            hasTapAction: false,
          ),
        );
      });

      testWidgets('is a disabled but focusable live region when busy', (
        tester,
      ) async {
        await tester.pumpLui(buildSubject(busy: true));

        expect(
          tester.getSemantics(subject),
          isSemantics(
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            isFocusable: true,
            isLiveRegion: true,
            hasTapAction: false,
          ),
        );
      });
    });

    group('statesController', () {
      testWidgets('sets the states the builder sees', (tester) async {
        final controller = WidgetStatesController({WidgetState.hovered});
        addTearDown(controller.dispose);
        await tester.pumpLui(buildSubject(statesController: controller));
        expect(states, equals({WidgetState.hovered}));

        controller.update(WidgetState.pressed, true);
        await tester.pump();

        expect(states, equals({WidgetState.hovered, WidgetState.pressed}));
      });
    });
  });
}
