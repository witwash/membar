import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc {}

class _MockRecipeCoverCubit extends MockCubit<RecipeCoverState>
    implements RecipeCoverCubit {}

void main() {
  group(RecipeCoverField, () {
    late RecipesBloc recipesBloc;
    late RecipeCoverCubit coverCubit;
    late StreamController<RecipeCoverState> coverStates;

    const idleState = RecipesState(
      status: RecipesStatus.success,
      imageDirectory: '/support/images',
    );

    setUpAll(() => registerFallbackValue(CoverPhotoSource.camera));

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      coverCubit = _MockRecipeCoverCubit();
      coverStates = StreamController<RecipeCoverState>.broadcast();
      addTearDown(coverStates.close);
      when(() => coverCubit.pick(any())).thenAnswer((_) async {});
    });

    Future<void> pumpField(
      WidgetTester tester,
      RecipeCoverState cover, {
      RecipesState recipes = idleState,
    }) {
      whenListen(coverCubit, coverStates.stream, initialState: cover);
      when(() => recipesBloc.state).thenReturn(recipes);
      return tester.pumpApp(
        BlocProvider.value(
          value: coverCubit,
          child: const SingleChildScrollView(child: RecipeCoverField()),
        ),
        recipesBloc: recipesBloc,
      );
    }

    Finder button(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(FButton));

    bool isEnabled(WidgetTester tester, String label) =>
        tester.widget<FButton>(button(label)).onPress != null;

    String? previewPath(WidgetTester tester) =>
        tester.widget<RecipeImage>(find.byType(RecipeImage)).path;

    testWidgets('offers Add photo over the placeholder without a photo', (
      tester,
    ) async {
      await pumpField(tester, const RecipeCoverState());
      final l10n = tester.l10n;

      expect(find.byType(RecipePlaceholderImage), findsOneWidget);
      expect(find.text(l10n.recipeEditorPhotoAdd), findsOneWidget);
      expect(find.text(l10n.recipeEditorPhotoChange), findsNothing);
      expect(find.text(l10n.recipeEditorPhotoRemove), findsNothing);
    });

    testWidgets('previews the kept photo, offering Change and Remove', (
      tester,
    ) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));
      final l10n = tester.l10n;

      expect(previewPath(tester), equals('/support/images/kept.jpg'));
      expect(find.text(l10n.recipeEditorPhotoChange), findsOneWidget);
      expect(find.text(l10n.recipeEditorPhotoRemove), findsOneWidget);
      expect(find.text(l10n.recipeEditorPhotoAdd), findsNothing);
    });

    testWidgets('labels the preview as the cover photo', (tester) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      expect(
        find.bySemanticsLabel(tester.l10n.recipeEditorPhotoPreviewLabel),
        findsOneWidget,
      );
    });

    testWidgets('previews a picked photo over the kept one', (tester) async {
      await pumpField(
        tester,
        const RecipeCoverState(
          keptFileName: 'kept.jpg',
          pickedPath: '/tmp/picked.jpg',
        ),
      );

      expect(previewPath(tester), equals('/tmp/picked.jpg'));
    });

    testWidgets('picks from the source chosen in the sheet', (tester) async {
      await pumpField(tester, const RecipeCoverState());

      await tester.tap(find.text(tester.l10n.recipeEditorPhotoAdd));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tester.l10n.recipePhotoSourceGallery));
      await tester.pumpAndSettle();

      verify(() => coverCubit.pick(CoverPhotoSource.gallery)).called(1);
    });

    testWidgets('picks nothing when the sheet is dismissed', (tester) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      await tester.tap(find.text(tester.l10n.recipeEditorPhotoChange));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      verifyNever(() => coverCubit.pick(any()));
    });

    testWidgets('Remove photo removes it', (tester) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      await tester.tap(find.text(tester.l10n.recipeEditorPhotoRemove));
      await tester.pumpAndSettle();

      verify(() => coverCubit.remove()).called(1);
    });

    testWidgets('moves focus to Add photo once the photo is removed', (
      tester,
    ) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      await tester.tap(find.text(tester.l10n.recipeEditorPhotoRemove));
      coverStates.add(const RecipeCoverState());
      await tester.pumpAndSettle();

      final addPhoto = tester.widget<FButton>(
        button(tester.l10n.recipeEditorPhotoAdd),
      );
      expect(addPhoto.focusNode!.hasFocus, isTrue);
    });

    testWidgets('announces a newly picked photo', (tester) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      coverStates.add(
        const RecipeCoverState(
          keptFileName: 'kept.jpg',
          pickedPath: '/tmp/picked.jpg',
        ),
      );
      await tester.pump();

      expect(
        tester.takeAnnouncements().map((announcement) => announcement.message),
        equals([tester.l10n.recipeEditorPhotoAdded]),
      );
    });

    testWidgets('announces nothing when the photo is removed', (tester) async {
      await pumpField(
        tester,
        const RecipeCoverState(pickedPath: '/tmp/picked.jpg'),
      );

      coverStates.add(const RecipeCoverState());
      await tester.pump();

      expect(tester.takeAnnouncements(), isEmpty);
    });

    testWidgets('stacks the buttons on a phone at a large text size', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 720) * 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(button(tester.l10n.recipeEditorPhotoRemove)).dy,
        greaterThan(
          tester.getTopLeft(button(tester.l10n.recipeEditorPhotoChange)).dy,
        ),
      );
    });

    testWidgets('shows progress and disables the buttons while picking', (
      tester,
    ) async {
      await pumpField(
        tester,
        const RecipeCoverState(
          keptFileName: 'kept.jpg',
          status: RecipeCoverStatus.picking,
        ),
      );

      expect(find.byType(FProgress), findsOneWidget);
      expect(find.byType(RecipeImage), findsNothing);
      expect(isEnabled(tester, tester.l10n.recipeEditorPhotoChange), isFalse);
      expect(isEnabled(tester, tester.l10n.recipeEditorPhotoRemove), isFalse);
    });

    testWidgets('disables the buttons while the recipe saves', (tester) async {
      await pumpField(
        tester,
        const RecipeCoverState(keptFileName: 'kept.jpg'),
        recipes: idleState.copyWith(
          mutation: RecipesMutation.recipeSaved,
          mutationStatus: RecipesMutationStatus.loading,
        ),
      );

      expect(isEnabled(tester, tester.l10n.recipeEditorPhotoChange), isFalse);
      expect(isEnabled(tester, tester.l10n.recipeEditorPhotoRemove), isFalse);
    });

    testWidgets('keeps the buttons enabled while another mutation runs', (
      tester,
    ) async {
      await pumpField(
        tester,
        const RecipeCoverState(keptFileName: 'kept.jpg'),
        recipes: idleState.copyWith(
          mutation: RecipesMutation.recipeDeleted,
          mutationStatus: RecipesMutationStatus.loading,
        ),
      );

      expect(isEnabled(tester, tester.l10n.recipeEditorPhotoChange), isTrue);
      expect(isEnabled(tester, tester.l10n.recipeEditorPhotoRemove), isTrue);
    });

    testWidgets('explains refused access', (tester) async {
      await pumpField(
        tester,
        const RecipeCoverState(failure: RecipeCoverFailure.accessDenied),
      );

      expect(
        find.text(tester.l10n.recipeEditorPhotoAccessDenied),
        findsOneWidget,
      );
      expect(isEnabled(tester, tester.l10n.recipeEditorPhotoAdd), isTrue);
    });

    testWidgets('reports any other failure', (tester) async {
      await pumpField(
        tester,
        const RecipeCoverState(failure: RecipeCoverFailure.other),
      );

      expect(find.text(tester.l10n.recipeEditorPhotoFailure), findsOneWidget);
    });
  });
}
