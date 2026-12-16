// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'throw_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DiceThrowResult _$DiceThrowResultFromJson(
  Map<String, dynamic> json,
) => DiceThrowResult(
  throwImpossible: json['throw_impossible'] as bool? ?? false,
  mainDie: (json['main_die'] as num?)?.toInt(),
  neutralDice:
      (json['neutral_dice'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  usedTendencies: json['used_tendencies'] as bool? ?? false,
  announcedTendency: $enumDecodeNullable(
    _$TendencyEnumMap,
    json['announced_tendency'],
  ),
  keptTendency: $enumDecodeNullable(_$TendencyEnumMap, json['kept_tendency']),
  dragonDie: (json['dragon_die'] as num?)?.toInt(),
  fatalityDie: (json['fatality_die'] as num?)?.toInt(),
  humanDie: (json['human_die'] as num?)?.toInt(),
  proficiency: (json['proficiency'] as num?)?.toInt(),
  luck: (json['luck'] as num?)?.toInt(),
  criticalDie: (json['critical_die'] as num?)?.toInt(),
  modifiers:
      (json['modifiers'] as List<dynamic>?)
          ?.map((e) => DiceThrowModifier.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DiceThrowModifier>[],
);

Map<String, dynamic> _$DiceThrowResultToJson(DiceThrowResult instance) =>
    <String, dynamic>{
      'throw_impossible': instance.throwImpossible,
      'main_die': instance.mainDie,
      'neutral_dice': instance.neutralDice,
      'used_tendencies': instance.usedTendencies,
      'announced_tendency': _$TendencyEnumMap[instance.announcedTendency],
      'kept_tendency': _$TendencyEnumMap[instance.keptTendency],
      'dragon_die': instance.dragonDie,
      'fatality_die': instance.fatalityDie,
      'human_die': instance.humanDie,
      'proficiency': instance.proficiency,
      'luck': instance.luck,
      'critical_die': instance.criticalDie,
      'modifiers': instance.modifiers.map((e) => e.toJson()).toList(),
    };

const _$TendencyEnumMap = {
  Tendency.dragon: 'dragon',
  Tendency.human: 'human',
  Tendency.fatality: 'fatality',
};
