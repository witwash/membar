import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
// image_picker reports refused access only as a PlatformException, which it
// does not re-export; nothing UI-related comes through this import.
// ignore: avoid_flutter_imports
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';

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
  RecipeCoverCubit({required this._imagePicker, String? keptFileName})
    : super(RecipeCoverState(keptFileName: keptFileName));

  final ImagePicker _imagePicker;

  /// Asks the user for a photo from [source].
  ///
  /// Cancelling changes nothing. A refused permission or a platform failure is
  /// reported through [RecipeCoverState.failure].
  Future<void> pick(ImageSource source) async {
    emit(state.copyWith(status: RecipeCoverStatus.picking));

    final XFile? file;
    try {
      file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
    } on PlatformException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RecipeCoverStatus.idle,
          failure: switch (error.code) {
            'camera_access_denied' ||
            'photo_access_denied' => RecipeCoverFailure.accessDenied,
            _ => RecipeCoverFailure.other,
          },
        ),
      );
      return;
    }

    // The editor can be closed while the system picker is up.
    if (isClosed) return;
    if (file == null) {
      emit(state.copyWith(status: RecipeCoverStatus.idle));
      return;
    }
    emit(
      RecipeCoverState(keptFileName: state.keptFileName, pickedPath: file.path),
    );
  }

  /// Drops the photo, kept or picked, so the recipe saves without one.
  void remove() => emit(const RecipeCoverState());
}
