// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_effect.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionEntityAddEffectMessage _$SessionEntityAddEffectMessageFromJson(
  Map<String, dynamic> json,
) =>
    SessionEntityAddEffectMessage(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        broadcastIncludesSelf:
            json['broadcast_includes_self'] as bool? ?? false,
        entityId: json['entity_id'] as String,
        effect: EntityEffect.fromJson(json['effect'] as Map<String, dynamic>),
        activationDiceThrowEvaluation:
            json['activation_dice_throw_evaluation'] == null
            ? null
            : DiceThrowEvaluation.fromJson(
                json['activation_dice_throw_evaluation']
                    as Map<String, dynamic>,
              ),
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt();

Map<String, dynamic> _$SessionEntityAddEffectMessageToJson(
  SessionEntityAddEffectMessage instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'entity_id': instance.entityId,
  'effect': instance.effect.toJson(),
  'activation_dice_throw_evaluation': instance.activationDiceThrowEvaluation
      ?.toJson(),
};

SessionEntityUnapplyEffectMessage _$SessionEntityUnapplyEffectMessageFromJson(
  Map<String, dynamic> json,
) =>
    SessionEntityUnapplyEffectMessage(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        broadcastIncludesSelf:
            json['broadcast_includes_self'] as bool? ?? false,
        entityId: json['entity_id'] as String,
        effectId: json['effect_id'] as String,
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt();

Map<String, dynamic> _$SessionEntityUnapplyEffectMessageToJson(
  SessionEntityUnapplyEffectMessage instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'entity_id': instance.entityId,
  'effect_id': instance.effectId,
};
