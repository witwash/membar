import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds/src/components/text_field/selection_handles.dart';
import 'package:lui_ds/src/components/text_field/selection_magnifier.dart';
import 'package:lui_ds/src/components/text_field/selection_menu.dart';

import '../../../helpers/clipboard.dart';
import '../../../helpers/pump_lui.dart';

/// The handles, menu and loupe working together in a field, through gestures.
void main() {
  group('text selection', () {
    const touchPlatforms = TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    });
    // Long enough for a menu to appear. An iOS caret fades in and out for as
    // long as it has the focus, so these tests cannot wait for a still frame.
    const settle = Duration(milliseconds: 500);

    late TextEditingController controller;

    setUp(() => controller = TextEditingController(text: 'Negroni sbagliato'));
    tearDown(() => controller.dispose());

    Widget buildSubject() =>
        LuiTextField(label: 'Name', controller: controller);

    final handles = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          widget.child is SizedBox &&
          (widget.child! as SizedBox).width == SelectionHandles.dimension,
      description: 'selection handles',
    );

    /// A point on the first word.
    Offset firstWord(WidgetTester tester) =>
        tester.getTopLeft(find.byType(EditableText)) + const Offset(20, 10);

    Future<void> longPressFirstWord(WidgetTester tester) async {
      await tester.longPressAt(firstWord(tester));
      await tester.pump(settle);
    }

    testWidgets('a long press selects a word, with handles and a menu', (
      tester,
    ) async {
      FakeClipboard(tester, text: 'Campari');
      await tester.pumpLui(buildSubject());

      await longPressFirstWord(tester);

      expect(
        controller.selection.textInside(controller.text),
        equals('Negroni'),
      );
      expect(handles, findsNWidgets(2));
      for (final action in ['Cut', 'Copy', 'Paste']) {
        expect(find.text(action), findsOneWidget, reason: action);
      }
    }, variant: touchPlatforms);

    testWidgets('Copy puts the selection on the clipboard', (tester) async {
      final clipboard = FakeClipboard(tester);
      await tester.pumpLui(buildSubject());

      await longPressFirstWord(tester);
      await tester.tap(find.text('Copy'));
      await tester.pump(settle);

      expect(clipboard.text, equals('Negroni'));
      expect(find.byType(SelectionMenu), findsNothing);
    }, variant: touchPlatforms);

    testWidgets('Paste replaces the selection', (tester) async {
      FakeClipboard(tester, text: 'Martini');
      await tester.pumpLui(buildSubject());

      await longPressFirstWord(tester);
      await tester.tap(find.text('Paste'));
      await tester.pump(settle);

      expect(controller.text, equals('Martini sbagliato'));
      expect(find.byType(SelectionMenu), findsNothing);
    }, variant: touchPlatforms);

    testWidgets('dragging a handle extends the selection under a loupe', (
      tester,
    ) async {
      FakeClipboard(tester);
      await tester.pumpLui(buildSubject());
      await longPressFirstWord(tester);

      final drag = await tester.startGesture(tester.getCenter(handles.last));
      await tester.pump(kPressTimeout);
      await drag.moveBy(const Offset(40, 0));
      await tester.pump();
      await drag.moveBy(const Offset(40, 0));
      await tester.pump();

      expect(find.byType(SelectionMagnifier), findsOneWidget);
      expect(find.byType(SelectionMenu), findsNothing);

      await drag.up();
      await tester.pump(settle);

      expect(find.byType(SelectionMagnifier), findsNothing);
      expect(
        controller.selection.textInside(controller.text).length,
        greaterThan('Negroni'.length),
      );
    }, variant: touchPlatforms);

    testWidgets('tapping the caret handle toggles the menu', (tester) async {
      FakeClipboard(tester, text: 'Campari');
      await tester.pumpLui(buildSubject());

      await tester.tapAt(firstWord(tester));
      await tester.pump(settle);
      expect(handles, findsOneWidget);
      expect(find.text('Paste'), findsNothing);

      await tester.tap(handles);
      await tester.pump(settle);
      expect(find.text('Paste'), findsOneWidget);

      await tester.tap(handles);
      await tester.pump(settle);
      expect(find.text('Paste'), findsNothing);
    });

    testWidgets('a long press offers Paste in an empty field, which a tap '
        'leaves without a handle', (tester) async {
      FakeClipboard(tester, text: 'Campari');
      controller.clear();
      await tester.pumpLui(buildSubject());

      await tester.tapAt(firstWord(tester));
      await tester.pump(settle);
      expect(handles, findsNothing);

      await longPressFirstWord(tester);
      expect(handles, findsOneWidget);
      await tester.tap(find.text('Paste'));
      await tester.pump(settle);

      expect(controller.text, equals('Campari'));
    });

    testWidgets('selecting with the keyboard drops the handles', (
      tester,
    ) async {
      FakeClipboard(tester);
      await tester.pumpLui(buildSubject());
      // A hidden handle stays in the tree, faded out.
      Iterable<double> opacities() => tester
          .widgetList<FadeTransition>(
            find.ancestor(of: handles, matching: find.byType(FadeTransition)),
          )
          .map((fade) => fade.opacity.value);
      await longPressFirstWord(tester);
      expect(opacities(), equals([1, 1]));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
      await tester.pump(settle);

      expect(
        controller.selection.textInside(controller.text),
        equals('Negroni '),
      );
      expect(opacities(), equals([0, 0]));
    });

    testWidgets('marks the word iOS is about to autocorrect', (tester) async {
      await tester.pumpLui(buildSubject());

      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .autocorrectionTextRectColor,
        defaultTargetPlatform == TargetPlatform.iOS ? isNotNull : isNull,
      );
    }, variant: touchPlatforms);

    testWidgets('iOS shows no handle under the caret', (tester) async {
      FakeClipboard(tester);
      await tester.pumpLui(buildSubject());

      await tester.tapAt(firstWord(tester));
      await tester.pump(settle);

      expect(controller.selection.isCollapsed, isTrue);
      expect(handles, findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets("iOS shows the system's own menu where it has one", (
      tester,
    ) async {
      FakeClipboard(tester);
      await tester.pumpLui(buildSubject(), systemContextMenu: true);

      await longPressFirstWord(tester);

      expect(find.byType(SystemContextMenu), findsOneWidget);
      expect(find.byType(SelectionMenu), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a mouse selects without handles, and the menu leaves the '
        'focus in the field', (tester) async {
      final clipboard = FakeClipboard(tester);
      await tester.pumpLui(buildSubject());

      await tester.tapAt(
        firstWord(tester),
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(settle);
      expect(handles, findsNothing);

      await tester.tap(find.text('Copy'), kind: PointerDeviceKind.mouse);
      await tester.pump(settle);

      expect(clipboard.text, equals('Negroni'));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}
