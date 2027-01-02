import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';

void main() {
  group(ForcedStates, () {
    late Set<WidgetState> states;

    Widget buildSubject(Set<WidgetState> forced) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: ForcedStates(
          states: forced,
          builder: (controller) => LuiInteractive(
            onPressed: () {},
            statesController: controller,
            builder: (context, current) {
              states = {...current};
              return const SizedBox.square(dimension: 48);
            },
          ),
        ),
      ),
    );

    // Chrome on a desktop runs in this mode, where hovering is reported.
    setUp(() {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
    });

    Future<TestGesture> hover(WidgetTester tester) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(LuiInteractive)));
      await tester.pump();
      return mouse;
    }

    testWidgets('keeps a forced hover after the mouse leaves', (tester) async {
      await tester.pumpWidget(buildSubject({WidgetState.hovered}));

      final mouse = await hover(tester);
      await mouse.moveTo(Offset.zero);
      await tester.pump();

      expect(states, equals({WidgetState.hovered}));
    });

    testWidgets('keeps a forced press after a click', (tester) async {
      await tester.pumpWidget(buildSubject({WidgetState.pressed}));

      await tester.tap(find.byType(LuiInteractive));
      await tester.pump();

      expect(states, equals({WidgetState.pressed}));
    });

    testWidgets('still follows the mouse for states it does not force', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject({}));

      final mouse = await hover(tester);
      expect(states, equals({WidgetState.hovered}));

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(states, isEmpty);
    });
  });
}
