// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file

part of 'recipe_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeStats _$RecipeStatsFromJson(Map<String, dynamic> json) => RecipeStats(
  recipeId: json['recipeId'] as String,
  recent:
      (json['recent'] as List<dynamic>?)
          ?.map((e) => RecentAnswer.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  attempts: (json['attempts'] as num?)?.toInt() ?? 0,
  misses: (json['misses'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$RecipeStatsToJson(RecipeStats instance) =>
    <String, dynamic>{
      'recipeId': instance.recipeId,
      'recent': instance.recent.map((e) => e.toJson()).toList(),
      'attempts': instance.attempts,
      'misses': instance.misses,
    };
