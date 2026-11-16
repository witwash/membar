// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file

part of 'recent_answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecentAnswer _$RecentAnswerFromJson(Map<String, dynamic> json) => RecentAnswer(
  remembered: json['remembered'] as bool,
  answeredAt: DateTime.parse(json['answeredAt'] as String),
);

Map<String, dynamic> _$RecentAnswerToJson(RecentAnswer instance) =>
    <String, dynamic>{
      'remembered': instance.remembered,
      'answeredAt': instance.answeredAt.toIso8601String(),
    };
