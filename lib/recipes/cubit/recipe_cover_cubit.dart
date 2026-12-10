import 'package:bloc/bloc.dart';
import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:equatable/equatable.dart';

part 'recipe_cover_state.dart';

/// {@template recipe_cover_cubit}
/// Holds the cover photo the recipe editor will save: the stored file it keeps,
/// or a newly picked one.
///
/// It never knows where stored photos live; the editor resolves
/// [RecipeCoverState.keptFileName] through `RecipesState.imagePath`.
/// {@endtemplate}
class RecipeCoverCubit extends Cubit<RecipeCoverState> {
  /// {@macro recipe_cover_cubit}
  RecipeCoverCubit({required this._picker, String? keptFileName})
    : super(RecipeCoverState(keptFileName: keptFileName));

  final CoverPhotoPicker _picker;

  /// Asks the user for a photo from [source].
  ///
  /// Cancelling changes nothing. Refused access, or any other failure, is
  /// reported through [RecipeCoverState.failure].
  Future<void> pick(CoverPhotoSource source) async {
    emit(state.copyWith(status: RecipeCoverStatus.picking));

    final String? path;
    try {
      path = await _picker.pick(source);
    } on CoverPhotoAccessDeniedException {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RecipeCoverStatus.idle,
          failure: RecipeCoverFailure.accessDenied,
        ),
      );
      return;
    } on Object catch (error, stackTrace) {
      // Left uncaught, the status would stay at picking and keep Save locked.
      if (isClosed) return;
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: RecipeCoverStatus.idle,
          failure: RecipeCoverFailure.other,
        ),
      );
      return;
    }

    // The editor can be closed while the system picker is up.
    if (isClosed) return;
    if (path == null) {
      emit(state.copyWith(status: RecipeCoverStatus.idle));
      return;
    }
    emit(RecipeCoverState(keptFileName: state.keptFileName, pickedPath: path));
  }

  /// Drops the photo, kept or picked, so the recipe saves without one.
  void remove() => emit(const RecipeCoverState());
}
