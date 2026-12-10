import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc {}

class _MockRecipeCoverCubit extends MockCubit<RecipeCoverState>
    implements RecipeCoverCubit {}

void main() {
  group('RecipeCoverField', () {
    late RecipesBloc recipesBloc;
    late RecipeCoverCubit coverCubit;

    const idleState = RecipesState(
      status: RecipesStatus.success,
      imageDirectory: '/support/images',
    );

    setUpAll(() => registerFallbackValue(ImageSource.camera));

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      coverCubit = _MockRecipeCoverCubit();
      when(() => recipesBloc.state).thenReturn(idleState);
      when(() => coverCubit.pick(any())).thenAnswer((_) async {});
    });

    Future<void> pumpField(
      WidgetTester tester,
      RecipeCoverState cover, {
      RecipesState recipes = idleState,
    }) {
      when(() => coverCubit.state).thenReturn(cover);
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

      expect(find.byType(RecipePlaceholderImage), findsOneWidget);
      expect(find.text('Add photo'), findsOneWidget);
      expect(find.text('Change photo'), findsNothing);
      expect(find.text('Remove photo'), findsNothing);
    });

    testWidgets('previews the kept photo, offering Change and Remove', (
      tester,
    ) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      expect(previewPath(tester), '/support/images/kept.jpg');
      expect(
        tester.widget<RecipeImage>(find.byType(RecipeImage)).semanticLabel,
        'Cover photo',
      );
      expect(find.text('Change photo'), findsOneWidget);
      expect(find.text('Remove photo'), findsOneWidget);
      expect(find.text('Add photo'), findsNothing);
    });

    testWidgets('previews a picked photo over the kept one', (tester) async {
      await pumpField(
        tester,
        const RecipeCoverState(
          keptFileName: 'kept.jpg',
          pickedPath: '/tmp/picked.jpg',
        ),
      );

      expect(previewPath(tester), '/tmp/picked.jpg');
    });

    testWidgets('picks from the source chosen in the sheet', (tester) async {
      await pumpField(tester, const RecipeCoverState());

      await tester.tap(find.text('Add photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose from library'));
      await tester.pumpAndSettle();

      verify(() => coverCubit.pick(ImageSource.gallery)).called(1);
    });

    testWidgets('picks nothing when the sheet is dismissed', (tester) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      await tester.tap(find.text('Change photo'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      verifyNever(() => coverCubit.pick(any()));
    });

    testWidgets('Remove photo removes it', (tester) async {
      await pumpField(tester, const RecipeCoverState(keptFileName: 'kept.jpg'));

      await tester.tap(find.text('Remove photo'));
      await tester.pumpAndSettle();

      verify(() => coverCubit.remove()).called(1);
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
      expect(isEnabled(tester, 'Change photo'), isFalse);
      expect(isEnabled(tester, 'Remove photo'), isFalse);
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

      expect(isEnabled(tester, 'Change photo'), isFalse);
      expect(isEnabled(tester, 'Remove photo'), isFalse);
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

      expect(isEnabled(tester, 'Change photo'), isTrue);
      expect(isEnabled(tester, 'Remove photo'), isTrue);
    });

    testWidgets('explains refused access', (tester) async {
      await pumpField(
        tester,
        const RecipeCoverState(failure: RecipeCoverFailure.accessDenied),
      );

      expect(
        find.text('Allow access in Settings to add a photo.'),
        findsOneWidget,
      );
      expect(isEnabled(tester, 'Add photo'), isTrue);
    });

    testWidgets('reports any other failure', (tester) async {
      await pumpField(
        tester,
        const RecipeCoverState(failure: RecipeCoverFailure.other),
      );

      expect(find.text("Couldn't get that photo. Try again."), findsOneWidget);
    });
  });
}
