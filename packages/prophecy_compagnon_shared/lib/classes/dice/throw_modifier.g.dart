// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'throw_modifier.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GenericDiceThrowModifier _$GenericDiceThrowModifierFromJson(
  Map<String, dynamic> json,
) => GenericDiceThrowModifier(
  target:
      $enumDecodeNullable(_$DiceThrowModifierTargetEnumMap, json['target']) ??
      DiceThrowModifierTarget.self,
  type: $enumDecode(_$DiceThrowModifierTypeEnumMap, json['type']),
  family: $enumDecode(_$DiceThrowModifierFamilyEnumMap, json['family']),
  label: json['label'] as String,
  value: (json['value'] as num).toInt(),
  singleUse: json['single_use'] as bool? ?? false,
  alwaysApply: json['always_apply'] as bool? ?? true,
  valueOverrideDiceThrowRequest:
      json['value_override_dice_throw_request'] == null
      ? null
      : DiceThrowRequest.fromJson(
          json['value_override_dice_throw_request'] as Map<String, dynamic>,
        ),
  valueOverrideValidResults:
      (json['value_override_valid_results'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$DiceThrowResultTypeEnumMap, e))
          .toList() ??
      const [DiceThrowResultType.success],
  valueOverride: (json['value_override'] as num?)?.toInt(),
  name: json['name'] as String,
);

Map<String, dynamic> _$GenericDiceThrowModifierToJson(
  GenericDiceThrowModifier instance,
) => <String, dynamic>{
  'target': _$DiceThrowModifierTargetEnumMap[instance.target]!,
  'type': _$DiceThrowModifierTypeEnumMap[instance.type]!,
  'family': _$DiceThrowModifierFamilyEnumMap[instance.family]!,
  'label': instance.label,
  'value': instance.value,
  'single_use': instance.singleUse,
  'always_apply': instance.alwaysApply,
  'value_override_dice_throw_request': instance.valueOverrideDiceThrowRequest
      ?.toJson(),
  'value_override_valid_results': instance.valueOverrideValidResults
      .map((e) => _$DiceThrowResultTypeEnumMap[e]!)
      .toList(),
  'value_override': instance.valueOverride,
  'name': instance.name,
};

const _$DiceThrowModifierTargetEnumMap = {
  DiceThrowModifierTarget.self: 'self',
  DiceThrowModifierTarget.other: 'other',
};

const _$DiceThrowModifierTypeEnumMap = {
  DiceThrowModifierType.bonus: 'bonus',
  DiceThrowModifierType.malus: 'malus',
  DiceThrowModifierType.difficulty: 'difficulty',
};

const _$DiceThrowModifierFamilyEnumMap = {
  DiceThrowModifierFamily.advantage: 'advantage',
  DiceThrowModifierFamily.attackEffect: 'attackEffect',
  DiceThrowModifierFamily.context: 'context',
  DiceThrowModifierFamily.criticalDiceThrow: 'criticalDiceThrow',
  DiceThrowModifierFamily.damage: 'damage',
  DiceThrowModifierFamily.disadvantage: 'disadvantage',
  DiceThrowModifierFamily.healthStatus: 'healthStatus',
  DiceThrowModifierFamily.movementPenalty: 'movementPenalty',
};

const _$DiceThrowResultTypeEnumMap = {
  DiceThrowResultType.none: 'none',
  DiceThrowResultType.criticalFail: 'criticalFail',
  DiceThrowResultType.fail: 'fail',
  DiceThrowResultType.success: 'success',
  DiceThrowResultType.criticalSuccess: 'criticalSuccess',
};

EquipmentDiceThrowModifier _$EquipmentDiceThrowModifierFromJson(
  Map<String, dynamic> json,
) => EquipmentDiceThrowModifier(
  target:
      $enumDecodeNullable(_$DiceThrowModifierTargetEnumMap, json['target']) ??
      DiceThrowModifierTarget.self,
  type: $enumDecode(_$DiceThrowModifierTypeEnumMap, json['type']),
  family: $enumDecode(_$DiceThrowModifierFamilyEnumMap, json['family']),
  label: json['label'] as String,
  value: (json['value'] as num).toInt(),
  matcher: json['matcher'] == null
      ? null
      : DiceThrowMatcher.fromJson(json['matcher'] as Map<String, dynamic>),
  alwaysApply: json['always_apply'] as bool? ?? true,
  valueOverrideDiceThrowRequest:
      json['value_override_dice_throw_request'] == null
      ? null
      : DiceThrowRequest.fromJson(
          json['value_override_dice_throw_request'] as Map<String, dynamic>,
        ),
  valueOverrideValidResults:
      (json['value_override_valid_results'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$DiceThrowResultTypeEnumMap, e))
          .toList() ??
      const [DiceThrowResultType.success],
  valueOverride: (json['value_override'] as num?)?.toInt(),
  equipmentIdentifier: json['equipment_identifier'] as String,
);

Map<String, dynamic> _$EquipmentDiceThrowModifierToJson(
  EquipmentDiceThrowModifier instance,
) => <String, dynamic>{
  'target': _$DiceThrowModifierTargetEnumMap[instance.target]!,
  'type': _$DiceThrowModifierTypeEnumMap[instance.type]!,
  'family': _$DiceThrowModifierFamilyEnumMap[instance.family]!,
  'label': instance.label,
  'value': instance.value,
  'matcher': instance.matcher?.toJson(),
  'always_apply': instance.alwaysApply,
  'value_override_dice_throw_request': instance.valueOverrideDiceThrowRequest
      ?.toJson(),
  'value_override_valid_results': instance.valueOverrideValidResults
      .map((e) => _$DiceThrowResultTypeEnumMap[e]!)
      .toList(),
  'value_override': instance.valueOverride,
  'equipment_identifier': instance.equipmentIdentifier,
};

AdvantageDiceThrowModifier _$AdvantageDiceThrowModifierFromJson(
  Map<String, dynamic> json,
) => AdvantageDiceThrowModifier(
  target:
      $enumDecodeNullable(_$DiceThrowModifierTargetEnumMap, json['target']) ??
      DiceThrowModifierTarget.self,
  type: $enumDecode(_$DiceThrowModifierTypeEnumMap, json['type']),
  label: json['label'] as String,
  value: (json['value'] as num).toInt(),
  matcher: json['matcher'] == null
      ? null
      : DiceThrowMatcher.fromJson(json['matcher'] as Map<String, dynamic>),
  alwaysApply: json['always_apply'] as bool? ?? true,
  valueOverrideDiceThrowRequest:
      json['value_override_dice_throw_request'] == null
      ? null
      : DiceThrowRequest.fromJson(
          json['value_override_dice_throw_request'] as Map<String, dynamic>,
        ),
  valueOverrideValidResults:
      (json['value_override_valid_results'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$DiceThrowResultTypeEnumMap, e))
          .toList() ??
      const [DiceThrowResultType.success],
  valueOverride: (json['value_override'] as num?)?.toInt(),
  advantageSuffix: json['advantage_suffix'] as String,
);

Map<String, dynamic> _$AdvantageDiceThrowModifierToJson(
  AdvantageDiceThrowModifier instance,
) => <String, dynamic>{
  'target': _$DiceThrowModifierTargetEnumMap[instance.target]!,
  'type': _$DiceThrowModifierTypeEnumMap[instance.type]!,
  'label': instance.label,
  'value': instance.value,
  'matcher': instance.matcher?.toJson(),
  'always_apply': instance.alwaysApply,
  'value_override_dice_throw_request': instance.valueOverrideDiceThrowRequest
      ?.toJson(),
  'value_override_valid_results': instance.valueOverrideValidResults
      .map((e) => _$DiceThrowResultTypeEnumMap[e]!)
      .toList(),
  'value_override': instance.valueOverride,
  'advantage_suffix': instance.advantageSuffix,
};

DisadvantageDiceThrowModifier _$DisadvantageDiceThrowModifierFromJson(
  Map<String, dynamic> json,
) => DisadvantageDiceThrowModifier(
  target:
      $enumDecodeNullable(_$DiceThrowModifierTargetEnumMap, json['target']) ??
      DiceThrowModifierTarget.self,
  type: $enumDecode(_$DiceThrowModifierTypeEnumMap, json['type']),
  label: json['label'] as String,
  value: (json['value'] as num).toInt(),
  matcher: json['matcher'] == null
      ? null
      : DiceThrowMatcher.fromJson(json['matcher'] as Map<String, dynamic>),
  alwaysApply: json['always_apply'] as bool? ?? true,
  valueOverrideDiceThrowRequest:
      json['value_override_dice_throw_request'] == null
      ? null
      : DiceThrowRequest.fromJson(
          json['value_override_dice_throw_request'] as Map<String, dynamic>,
        ),
  valueOverrideValidResults:
      (json['value_override_valid_results'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$DiceThrowResultTypeEnumMap, e))
          .toList() ??
      const [DiceThrowResultType.success],
  valueOverride: (json['value_override'] as num?)?.toInt(),
  disadvantageSuffix: json['disadvantage_suffix'] as String,
);

Map<String, dynamic> _$DisadvantageDiceThrowModifierToJson(
  DisadvantageDiceThrowModifier instance,
) => <String, dynamic>{
  'target': _$DiceThrowModifierTargetEnumMap[instance.target]!,
  'type': _$DiceThrowModifierTypeEnumMap[instance.type]!,
  'label': instance.label,
  'value': instance.value,
  'matcher': instance.matcher?.toJson(),
  'always_apply': instance.alwaysApply,
  'value_override_dice_throw_request': instance.valueOverrideDiceThrowRequest
      ?.toJson(),
  'value_override_valid_results': instance.valueOverrideValidResults
      .map((e) => _$DiceThrowResultTypeEnumMap[e]!)
      .toList(),
  'value_override': instance.valueOverride,
  'disadvantage_suffix': instance.disadvantageSuffix,
};
