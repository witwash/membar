import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiTextField, () {
    final editable = find.byType(EditableText);

    /// The box around the text, which carries the fill and the border.
    final box = find
        .ancestor(of: editable, matching: find.byType(DecoratedBox))
        .first;

    BoxDecoration decoration(WidgetTester tester) =>
        tester.widget<DecoratedBox>(box).decoration as BoxDecoration;

    BorderSide bottomBorder(WidgetTester tester) =>
        decoration(tester).border!.bottom;

    SemanticsNode node(WidgetTester tester) => tester.getSemantics(editable);

    test('needs something to name the field by', () {
      expect(LuiTextField.new, throwsAssertionError);
    });

    testWidgets('reports edits and submission', (tester) async {
      final changes = <String>[];
      final submissions = <String>[];
      await tester.pumpLui(
        LuiTextField(
          label: 'Name',
          onChanged: changes.add,
          onSubmitted: submissions.add,
        ),
      );

      await tester.enterText(editable, 'Negroni');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(changes, equals(['Negroni']));
      expect(submissions, equals(['Negroni']));
    });

    testWidgets('edits the text of a given controller', (tester) async {
      final controller = TextEditingController(text: 'Negroni');
      addTearDown(controller.dispose);
      await tester.pumpLui(LuiTextField(label: 'Name', controller: controller));
      expect(find.text('Negroni'), findsOneWidget);

      await tester.enterText(editable, 'Martini');

      expect(controller.text, equals('Martini'));
    });

    testWidgets('takes the focus through a given node or autofocus', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpLui(
        LuiTextField(label: 'Name', focusNode: focusNode, autofocus: true),
      );
      await tester.pump();

      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('takes the focus from a tap on its padding', (tester) async {
      await tester.pumpLui(const LuiTextField(label: 'Name'));

      await tester.tapAt(tester.getTopLeft(box) + const Offset(2, 2));
      await tester.pump();

      expect(node(tester), isSemantics(isFocused: true));
    });

    testWidgets('shows the hint only while it is empty', (tester) async {
      await tester.pumpLui(const LuiTextField(hint: 'Search recipes'));
      expect(find.text('Search recipes'), findsOneWidget);

      await tester.enterText(editable, 'neg');
      await tester.pump();
      expect(find.text('Search recipes'), findsNothing);

      await tester.enterText(editable, '');
      await tester.pump();
      expect(find.text('Search recipes'), findsOneWidget);
    });

    testWidgets('grows from minLines to maxLines', (tester) async {
      await tester.pumpLui(
        const LuiTextField(label: 'Notes', minLines: 2, maxLines: 3),
      );
      final twoLines = tester.getSize(box).height;

      await tester.enterText(editable, '1\n2\n3');
      await tester.pump();
      final threeLines = tester.getSize(box).height;
      await tester.enterText(editable, '1\n2\n3\n4\n5');
      await tester.pump();

      expect(threeLines, greaterThan(twoLines));
      expect(tester.getSize(box).height, equals(threeLines));
    });

    testWidgets('tells the platform which keyboard and autofill it needs', (
      tester,
    ) async {
      await tester.pumpLui(
        const LuiTextField(
          label: 'Email',
          keyboardType: TextInputType.emailAddress,
          autofillHints: [AutofillHints.email],
        ),
      );

      await tester.showKeyboard(editable);

      final client = tester.testTextInput.setClientArgs!;
      expect(
        (client['inputType'] as Map<String, dynamic>)['name'],
        equals(TextInputType.emailAddress.toJson()['name']),
      );
      expect(
        (client['autofill'] as Map<String, dynamic>)['hints'],
        equals([AutofillHints.email]),
      );
      expect(client['keyboardAppearance'], equals('Brightness.dark'));
    });

    testWidgets("asks for the light theme's keyboard", (tester) async {
      await tester.pumpLui(
        const LuiTextField(label: 'Name'),
        theme: const LuiThemeData.light(),
      );

      await tester.showKeyboard(editable);

      expect(
        tester.testTextInput.setClientArgs!['keyboardAppearance'],
        equals('Brightness.light'),
      );
    });

    group('semantics', () {
      testWidgets('announces one text field named by its label', (
        tester,
      ) async {
        await tester.pumpLui(
          const LuiTextField(label: 'Notes', hint: 'Optional', maxLines: 3),
        );

        expect(find.bySemanticsLabel('Notes'), findsOneWidget);
        expect(
          node(tester),
          isSemantics(
            label: 'Notes',
            hint: 'Optional',
            isTextField: true,
            isMultiline: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
            hasFocusAction: true,
            validationResult: SemanticsValidationResult.valid,
          ),
        );
      });

      testWidgets('prefers semanticLabel to the visible label', (tester) async {
        await tester.pumpLui(
          const LuiTextField(label: 'Name *', semanticLabel: 'Name, required'),
        );

        expect(find.text('Name *'), findsOneWidget);
        expect(node(tester).label, equals('Name, required'));
      });

      testWidgets('keeps a name given by the hint once it holds text', (
        tester,
      ) async {
        await tester.pumpLui(const LuiTextField(hint: 'Search recipes'));
        expect(node(tester), isSemantics(label: 'Search recipes', hint: ''));

        await tester.enterText(editable, 'neg');
        await tester.pump();

        expect(
          node(tester),
          isSemantics(label: 'Search recipes', value: 'neg'),
        );
      });

      testWidgets('announces an error and describes the field by it', (
        tester,
      ) async {
        await tester.pumpLui(
          const LuiTextField(
            label: 'Name',
            hint: 'Negroni',
            errorText: 'Enter a name.',
          ),
        );

        expect(
          node(tester),
          isSemantics(
            label: 'Name',
            hint: 'Enter a name.',
            validationResult: SemanticsValidationResult.invalid,
          ),
        );
        expect(
          tester.getSemantics(find.text('Enter a name.')),
          isSemantics(label: 'Enter a name.', isLiveRegion: true),
        );
      });

      for (final (name, act) in <(String, void Function(WidgetTester))>[
        (
          'tap',
          (tester) => tester.semantics.tap(find.semantics.byLabel('Name')),
        ),
        (
          'focus request',
          (tester) => tester.semantics.performAction(
            find.semantics.byLabel('Name'),
            SemanticsAction.focus,
          ),
        ),
      ]) {
        testWidgets("a screen reader's $name puts the caret at the end and "
            'opens the keyboard', (tester) async {
          final controller = TextEditingController(text: 'Negroni');
          addTearDown(controller.dispose);
          await tester.pumpLui(
            LuiTextField(label: 'Name', controller: controller),
          );

          act(tester);
          await tester.pump();

          expect(node(tester), isSemantics(isFocused: true));
          expect(tester.testTextInput.isVisible, isTrue);
          expect(
            controller.selection,
            equals(const TextSelection.collapsed(offset: 7)),
          );
        });
      }

      testWidgets('has a 48dp labelled tap target', (tester) async {
        await tester.pumpLui(const LuiTextField(hint: 'Search'));

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });

    group('disabled', () {
      testWidgets('is dimmed, and cannot be focused or edited', (tester) async {
        await tester.pumpLui(const LuiTextField(label: 'Unit', enabled: false));

        await tester.tap(editable, warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(
          node(tester),
          isSemantics(
            label: 'Unit',
            isTextField: true,
            isReadOnly: true,
            hasEnabledState: true,
            isEnabled: false,
            isFocused: false,
            hasTapAction: false,
            hasFocusAction: false,
          ),
        );
        expect(tester.testTextInput.isVisible, isFalse);
        expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.45);
      });

      testWidgets('drops the focus it had', (tester) async {
        await tester.pumpLui(const LuiTextField(label: 'Unit'));
        await tester.showKeyboard(editable);

        await tester.pumpLui(const LuiTextField(label: 'Unit', enabled: false));
        await tester.pump();

        expect(node(tester), isSemantics(isFocused: false));
        expect(tester.testTextInput.isVisible, isFalse);
      });
    });

    group('border', () {
      const colors = LuiColors.dark;

      testWidgets('thickens into the accent while focused', (tester) async {
        await tester.pumpLui(const LuiTextField(label: 'Name'));
        final size = tester.getSize(box);
        expect(bottomBorder(tester).color, equals(colors.border));

        await tester.showKeyboard(editable);
        await tester.pump();

        expect(bottomBorder(tester).color, equals(colors.accentBorder));
        expect(bottomBorder(tester).width, equals(2));
        expect(tester.getSize(box), equals(size));
      });

      testWidgets('is stronger while a mouse is over it', (tester) async {
        await tester.pumpLui(const LuiTextField(label: 'Name'));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(box));
        await tester.pump();
        expect(bottomBorder(tester).color, equals(colors.borderStrong));

        await mouse.moveTo(Offset.zero);
        await tester.pump();
        expect(bottomBorder(tester).color, equals(colors.border));
      });

      testWidgets('warns while there is an error, focused or not', (
        tester,
      ) async {
        await tester.pumpLui(
          const LuiTextField(label: 'Name', errorText: 'Enter a name.'),
        );
        expect(bottomBorder(tester).color, equals(colors.danger));
        expect(bottomBorder(tester).width, equals(1));

        await tester.showKeyboard(editable);
        await tester.pump();
        expect(bottomBorder(tester).color, equals(colors.danger));
        expect(bottomBorder(tester).width, equals(2));
      });

      testWidgets('reads states from a given controller', (tester) async {
        final states = WidgetStatesController({WidgetState.hovered});
        addTearDown(states.dispose);
        await tester.pumpLui(
          LuiTextField(label: 'Name', statesController: states),
        );

        expect(bottomBorder(tester).color, equals(colors.borderStrong));
      });
    });

    group('variant', () {
      Future<void> pumpVariant(
        WidgetTester tester,
        LuiTextFieldVariant variant,
      ) => tester.pumpLui(LuiTextField(hint: 'Hint', variant: variant));

      testWidgets('search leads with an icon', (tester) async {
        await pumpVariant(tester, LuiTextFieldVariant.search);

        final icon = find.byIcon(LuiIcons.magnifyingGlass);
        expect(
          tester.getRect(icon).right,
          lessThan(tester.getRect(editable).left),
        );
      });

      testWidgets('title has no box at rest and underlines the focus', (
        tester,
      ) async {
        await pumpVariant(tester, LuiTextFieldVariant.title);

        expect(decoration(tester).color, isNull);
        expect(bottomBorder(tester), equals(BorderSide.none));
        expect(
          tester.widget<EditableText>(editable).style.fontSize,
          equals(LuiTypography.inter.headline.fontSize),
        );

        await tester.showKeyboard(editable);
        await tester.pump();

        expect(bottomBorder(tester).color, equals(LuiColors.dark.accentBorder));
        expect(decoration(tester).border!.top, equals(BorderSide.none));
      });

      testWidgets('number centers its text over a decimal keyboard', (
        tester,
      ) async {
        await pumpVariant(tester, LuiTextFieldVariant.number);

        await tester.showKeyboard(editable);

        expect(
          tester.widget<EditableText>(editable).textAlign,
          equals(TextAlign.center),
        );
        expect(
          tester.widget<Text>(find.text('Hint')).textAlign,
          equals(TextAlign.center),
        );
        expect(
          tester.testTextInput.setClientArgs!['inputType'],
          equals(const TextInputType.numberWithOptions(decimal: true).toJson()),
        );
      });
    });

    for (final MapEntry(key: name, value: theme) in luiThemes.entries) {
      final colors = theme.colors;

      test('has readable text and visible borders in the $name theme', () {
        for (final text in [colors.text, colors.textMuted]) {
          expect(contrast(text, colors.surface), greaterThanOrEqualTo(4.5));
        }
        for (final text in [
          colors.text,
          colors.textMuted,
          colors.textSecondary,
          colors.dangerText,
        ]) {
          expect(contrast(text, colors.background), greaterThanOrEqualTo(4.5));
        }
        for (final border in [colors.accentBorder, colors.danger]) {
          expect(contrast(border, colors.surface), greaterThanOrEqualTo(3));
        }
      });

      testWidgets('keeps selected text readable in the $name theme', (
        tester,
      ) async {
        await tester.pumpLui(const LuiTextField(label: 'Name'), theme: theme);
        expect(tester.widget<EditableText>(editable).selectionColor, isNull);

        await tester.showKeyboard(editable);
        await tester.pump();

        final highlight = tester.widget<EditableText>(editable).selectionColor!;
        expect(
          contrast(colors.text, Color.alphaBlend(highlight, colors.surface)),
          greaterThanOrEqualTo(4.5),
        );
      });
    }

    testWidgets('grows with the text at 200% without overflowing', (
      tester,
    ) async {
      const subject = LuiTextField(
        label: 'Name',
        hint: 'A hint that is far too long for one line of a narrow field',
        errorText: 'Enter a name.',
        variant: LuiTextFieldVariant.search,
      );
      await tester.pumpLui(const SizedBox(width: 200, child: subject));
      final height = tester.getSize(box).height;

      await tester.pumpLui(
        const SizedBox(width: 200, child: subject),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(box).height, greaterThan(height));
    });
  });
}
