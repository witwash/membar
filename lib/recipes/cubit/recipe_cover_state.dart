part of 'recipe_cover_cubit.dart';

/// Whether the system picker is open.
enum RecipeCoverStatus { idle, picking }

/// Why the last pick produced no photo, when it failed rather than being
/// cancelled.
enum RecipeCoverFailure { none, accessDenied, other }

final class RecipeCoverState extends Equatable {
  const RecipeCoverState({
    this.keptFileName,
    this.pickedPath,
    this.status = RecipeCoverStatus.idle,
    this.failure = RecipeCoverFailure.none,
  });

  /// The stored photo the recipe keeps, or null when it has none or the user
  /// removed it.
  final String? keptFileName;

  /// The photo just picked, which replaces [keptFileName] on save.
  final String? pickedPath;

  final RecipeCoverStatus status;

  final RecipeCoverFailure failure;

  bool get hasPhoto => pickedPath != null || keptFileName != null;

  RecipeCoverState copyWith({
    RecipeCoverStatus? status,
    RecipeCoverFailure? failure,
  }) {
    return RecipeCoverState(
      keptFileName: keptFileName,
      pickedPath: pickedPath,
      status: status ?? this.status,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [keptFileName, pickedPath, status, failure];
}
