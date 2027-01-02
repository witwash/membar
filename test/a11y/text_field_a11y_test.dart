import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/recipes/recipes.dart';

import '../helpers/helpers.dart';

void main() {
  group('text fields', () {
    const nameError = 'Enter a name.';

    /// Every kind of text field Membar uses: a search field named only by its
    /// hint, a required field that validates as the user types, a multi-line
    /// field and a locked one.
    Widget buildSubject() {
      return FScaffold(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LuiSpacing.spacing200,
            children: [
              const FTextField(hint: 'Search'),
              FTextFormField(
                label: const RequiredFieldLabel('Name'),
                autofillHints: const [AutofillHints.name],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) => (value ?? '').isEmpty ? nameError : null,
              ),
              const FTextFormField(
                label: Text('Notes'),
                minLines: 3,
                maxLines: 5,
              ),
              const FTextFormField(label: Text('Unit'), enabled: false),
            ],
          ),
        ),
      );
    }

    const name = 'Name, required';
    const enabledLabels = ['Search', name, 'Notes'];

    void useTextScale(WidgetTester tester, double scale) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    void useBrightness(WidgetTester tester, Brightness brightness) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }

    void useAnnouncements(WidgetTester tester, {required bool supported}) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(supportsAnnounce: supported);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }

    /// Types a name and deletes it, which the field's validator refuses.
    Future<void> enterInvalidName(WidgetTester tester) async {
      await tester.enterText(findTextField(name), 'Negroni');
      await tester.enterText(findTextField(name), '');
      await tester.pumpAndSettle();
    }

    testWidgets('are announced once each, as enabled text fields', (
      tester,
    ) async {
      await tester.pumpApp(buildSubject());

      for (final label in enabledLabels) {
        expect(findTextField(label), findsOneWidget, reason: label);
        expect(
          tester.getSemantics(findTextField(label)),
          isSemantics(
            label: label,
            isTextField: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
            isMultiline: label == 'Notes',
            hasTapAction: true,
            hasFocusAction: true,
          ),
          reason: label,
        );
      }
    }, tags: TestTag.a11y);

    testWidgets('are announced as disabled when locked', (tester) async {
      await tester.pumpApp(buildSubject());

      expect(
        tester.getSemantics(findTextField('Unit')),
        isSemantics(
          label: 'Unit',
          isTextField: true,
          isReadOnly: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
          hasFocusAction: false,
        ),
      );
    }, tags: TestTag.a11y);

    testWidgets('announce what they hold', (tester) async {
      await tester.pumpApp(buildSubject());

      await tester.enterText(findTextField('Notes'), 'Equal parts.');
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(findTextField('Notes')),
        isSemantics(label: 'Notes', value: 'Equal parts.', isFocused: true),
      );
    }, tags: TestTag.a11y);

    // A hint is drawn only while the field is empty, but it is the only name
    // the field has.
    testWidgets(
      'keep a name given by the hint once they hold text',
      (tester) async {
        await tester.pumpApp(buildSubject());

        await tester.enterText(findTextField('Search'), 'neg');
        await tester.pumpAndSettle();

        expect(findTextField('Search'), findsOneWidget);
        expect(tester.textIn('Search'), 'neg');
      },
      tags: TestTag.a11y,
      skip: true,
    ); // $forUiDefect

    testWidgets('describe their error while they are invalid', (tester) async {
      await tester.pumpApp(buildSubject());

      await enterInvalidName(tester);

      expect(
        tester.getSemantics(findTextField(name)),
        isSemantics(
          hint: nameError,
          validationResult: SemanticsValidationResult.invalid,
        ),
      );

      await tester.enterText(findTextField(name), 'Martini');
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(findTextField(name)),
        isSemantics(
          hint: '',
          validationResult: SemanticsValidationResult.valid,
        ),
      );
      expect(find.text(nameError), findsNothing);
    }, tags: TestTag.a11y);

    // A live region is what a screen reader reads out when it changes. A form
    // announces an error itself only when it is saved, and only where the
    // platform supports announcements, so neither covers an error that
    // appears while typing.
    for (final supported in [false, true]) {
      testWidgets(
        'announce an error as it appears, on a platform with'
        '${supported ? '' : 'out'} announcements',
        (tester) async {
          useAnnouncements(tester, supported: supported);
          await tester.pumpApp(buildSubject());

          expect(find.bySemanticsLabel(nameError), findsNothing);
          await enterInvalidName(tester);

          expect(
            tester.getSemantics(find.bySemanticsLabel(nameError)),
            isSemantics(label: nameError, isLiveRegion: true),
          );
        },
        tags: TestTag.a11y,
        skip: supported, // forui defect — fixed by swap
      );
    }

    testWidgets('tell the platform what it can autofill', (tester) async {
      await tester.pumpApp(buildSubject());

      await tester.showKeyboard(findTextField(name));

      final autofill =
          tester.testTextInput.setClientArgs!['autofill']
              as Map<String, dynamic>;
      expect(autofill['hints'], [AutofillHints.name]);
    }, tags: TestTag.a11y);

    testWidgets('take the focus from a screen reader', (tester) async {
      await tester.pumpApp(buildSubject());

      for (final label in enabledLabels) {
        tester.semantics.tap(find.semantics.byLabel(label));
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(findTextField(label)),
          isSemantics(isFocused: true),
          reason: label,
        );
        expect(tester.testTextInput.isVisible, isTrue, reason: label);
      }
    }, tags: TestTag.a11y);

    testWidgets('are one Tab stop each, in reading order, skipping a locked '
        'field', (tester) async {
      await tester.pumpApp(buildSubject());

      for (final label in [...enabledLabels, enabledLabels.first]) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(findTextField(label)),
          isSemantics(isFocused: true),
          reason: label,
        );
      }
    }, tags: TestTag.a11y);

    testWidgets('have a 48dp labelled tap target', (tester) async {
      await tester.pumpApp(buildSubject());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }, tags: TestTag.a11y);

    for (final brightness in Brightness.values) {
      testWidgets('have readable text in the ${brightness.name} theme', (
        tester,
      ) async {
        useBrightness(tester, brightness);
        await tester.pumpApp(buildSubject());

        await tester.enterText(findTextField('Notes'), 'Equal parts.');
        await enterInvalidName(tester);

        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }, tags: TestTag.a11y);
    }

    testWidgets('fit a phone at 200% text', (tester) async {
      tester.view.physicalSize = const Size(360, 720) * 3;
      addTearDown(tester.view.reset);
      useTextScale(tester, 2);

      await tester.pumpApp(buildSubject());
      await enterInvalidName(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(nameError), findsOneWidget);
    }, tags: TestTag.a11y);
  });
}
