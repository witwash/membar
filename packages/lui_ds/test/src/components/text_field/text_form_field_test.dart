import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiTextFormField, () {
    const error = 'Enter a name.';
    String? validateName(String? value) =>
        (value ?? '').trim().isEmpty ? error : null;

    late GlobalKey<FormState> formKey;
    late GlobalKey<FormFieldState<String>> fieldKey;

    setUp(() {
      formKey = GlobalKey();
      fieldKey = GlobalKey();
    });

    Future<void> pumpSubject(
      WidgetTester tester, {
      TextEditingController? controller,
      String? initialValue,
      AutovalidateMode? autovalidateMode,
      bool enabled = true,
      ValueChanged<String>? onChanged,
      ValueChanged<String>? onSubmitted,
    }) => tester.pumpLui(
      Form(
        key: formKey,
        child: LuiTextFormField(
          key: fieldKey,
          label: 'Name',
          controller: controller,
          initialValue: initialValue,
          autovalidateMode: autovalidateMode,
          enabled: enabled,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          validator: validateName,
        ),
      ),
    );

    TextEditingController controllerWith(String text) {
      final controller = TextEditingController(text: text);
      addTearDown(controller.dispose);
      return controller;
    }

    final editable = find.byType(EditableText);
    String text(WidgetTester tester) =>
        tester.widget<EditableText>(editable).controller.text;

    test('takes a controller or an initial value, not both', () {
      expect(
        () => LuiTextFormField(
          label: 'Name',
          controller: controllerWith('Negroni'),
          initialValue: 'Martini',
        ),
        throwsAssertionError,
      );
    });

    testWidgets('starts from the initial value', (tester) async {
      await pumpSubject(tester, initialValue: 'Negroni');

      expect(text(tester), equals('Negroni'));
      expect(fieldKey.currentState!.value, equals('Negroni'));
    });

    testWidgets('passes edits and submission on', (tester) async {
      final calls = <String>[];
      await pumpSubject(
        tester,
        onChanged: (value) => calls.add('changed $value'),
        onSubmitted: (value) => calls.add('submitted $value'),
      );

      await tester.enterText(editable, 'Negroni');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(calls, equals(['changed Negroni', 'submitted Negroni']));
      expect(fieldKey.currentState!.value, equals('Negroni'));
    });

    testWidgets('hands the field its options', (tester) async {
      await tester.pumpLui(
        LuiTextFormField(
          label: 'Name *',
          semanticLabel: 'Name, required',
          variant: LuiTextFieldVariant.number,
          autofocus: true,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          minLines: 2,
          maxLines: 3,
        ),
      );

      final field = tester.widget<LuiTextField>(find.byType(LuiTextField));
      expect(field.label, equals('Name *'));
      expect(field.semanticLabel, equals('Name, required'));
      expect(field.variant, equals(LuiTextFieldVariant.number));
      expect(field.autofocus, isTrue);
      expect(field.keyboardType, equals(TextInputType.phone));
      expect(field.autofillHints, equals([AutofillHints.telephoneNumber]));
      expect(field.minLines, equals(2));
      expect(field.maxLines, equals(3));
    });

    testWidgets('stops listening to a given controller once removed', (
      tester,
    ) async {
      final controller = controllerWith('Negroni');
      await pumpSubject(tester, controller: controller);
      await tester.pumpLui(const SizedBox());

      controller.text = 'Martini';

      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the error when the form validates, in the next frame', (
      tester,
    ) async {
      await pumpSubject(tester);
      expect(find.text(error), findsNothing);

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();

      expect(find.text(error), findsOneWidget);
    });

    testWidgets('clears the error as it is corrected, keeping the focus', (
      tester,
    ) async {
      await pumpSubject(
        tester,
        autovalidateMode: AutovalidateMode.onUserInteraction,
      );
      await tester.enterText(editable, 'N');
      await tester.enterText(editable, '');
      await tester.pump();
      expect(find.text(error), findsOneWidget);

      await tester.enterText(editable, 'Negroni');
      await tester.pump();

      expect(find.text(error), findsNothing);
      expect(
        tester.getSemantics(editable),
        isSemantics(label: 'Name', isFocused: true),
      );
    });

    testWidgets('announces the field and its error apart', (tester) async {
      await pumpSubject(tester, autovalidateMode: AutovalidateMode.always);
      await tester.pump();

      expect(
        tester.getSemantics(editable),
        isSemantics(
          label: 'Name',
          isTextField: true,
          validationResult: SemanticsValidationResult.invalid,
        ),
      );
      expect(
        tester.getSemantics(find.text(error)),
        isSemantics(label: error, isLiveRegion: true),
      );
    });

    testWidgets('does not validate while disabled', (tester) async {
      await pumpSubject(
        tester,
        enabled: false,
        autovalidateMode: AutovalidateMode.always,
      );
      await tester.pump();

      expect(find.text(error), findsNothing);
      expect(
        tester.getSemantics(editable),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
    });

    testWidgets('validates text set through the controller', (tester) async {
      final controller = controllerWith('Negroni');
      await pumpSubject(
        tester,
        controller: controller,
        autovalidateMode: AutovalidateMode.onUserInteraction,
      );

      controller.clear();
      await tester.pump();

      expect(fieldKey.currentState!.value, isEmpty);
      expect(find.text(error), findsOneWidget);
    });

    testWidgets('does not validate when only the selection moves', (
      tester,
    ) async {
      final controller = controllerWith('');
      await pumpSubject(
        tester,
        controller: controller,
        autovalidateMode: AutovalidateMode.onUserInteraction,
      );

      await tester.showKeyboard(editable);
      await tester.pump();

      expect(find.text(error), findsNothing);
    });

    testWidgets('follows a replaced controller', (tester) async {
      final first = controllerWith('Negroni');
      final second = controllerWith('Martini');
      await pumpSubject(tester, controller: first);

      await pumpSubject(tester, controller: second);
      expect(text(tester), equals('Martini'));
      expect(fieldKey.currentState!.value, equals('Martini'));

      first.text = 'Ignored';
      expect(fieldKey.currentState!.value, equals('Martini'));
      second.text = 'Manhattan';
      expect(fieldKey.currentState!.value, equals('Manhattan'));
    });

    testWidgets('moves between its own controller and a given one', (
      tester,
    ) async {
      await pumpSubject(tester, initialValue: 'Negroni');
      await tester.enterText(editable, 'Boulevardier');
      await pumpSubject(tester, controller: controllerWith('Martini'));
      expect(text(tester), equals('Martini'));

      await pumpSubject(tester, initialValue: 'Negroni');

      expect(text(tester), equals('Boulevardier'));
      expect(fieldKey.currentState!.value, equals('Boulevardier'));
    });

    testWidgets('resets to the initial value and drops the error', (
      tester,
    ) async {
      await pumpSubject(tester, initialValue: 'Negroni');
      await tester.enterText(editable, '');
      formKey.currentState!.validate();
      await tester.pump();

      formKey.currentState!.reset();
      await tester.pump();

      expect(text(tester), equals('Negroni'));
      expect(find.text(error), findsNothing);
    });

    testWidgets('resets a given controller to the text it started with, though '
        'the field was rebuilt since', (tester) async {
      final controller = controllerWith('Negroni');
      await pumpSubject(tester, controller: controller);
      await tester.enterText(editable, 'Martini');
      await pumpSubject(tester, controller: controller);

      formKey.currentState!.reset();
      await tester.pump();

      expect(controller.text, equals('Negroni'));
      expect(fieldKey.currentState!.value, equals('Negroni'));
    });

    testWidgets('shows a value set through the field state', (tester) async {
      await pumpSubject(tester);

      fieldKey.currentState!.didChange('Negroni');
      await tester.pump();

      expect(text(tester), equals('Negroni'));
    });
  });
}
