import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recent_answer.g.dart';

/// {@template recent_answer}
/// One graded answer kept in a recipe's recent window.
/// {@endtemplate}
@JsonSerializable()
class RecentAnswer extends Equatable {
  /// {@macro recent_answer}
  const RecentAnswer({required this.remembered, required this.answeredAt});

  /// Converts a JSON [Map] into a [RecentAnswer].
  factory RecentAnswer.fromJson(Map<String, dynamic> json) =>
      _$RecentAnswerFromJson(json);

  /// Whether the user said they remembered the recipe.
  final bool remembered;

  /// When the user graded the card, in UTC.
  final DateTime answeredAt;

  /// Converts this [RecentAnswer] into a JSON [Map].
  Map<String, dynamic> toJson() => _$RecentAnswerToJson(this);

  @override
  List<Object?> get props => [remembered, answeredAt];
}
