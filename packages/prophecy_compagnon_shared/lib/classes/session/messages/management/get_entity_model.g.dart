// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_entity_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionGetEntityModel _$SessionGetEntityModelFromJson(
  Map<String, dynamic> json,
) =>
    SessionGetEntityModel(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        modelSpecification: json['model_specification'] as String,
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionGetEntityModelToJson(
  SessionGetEntityModel instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'model_specification': instance.modelSpecification,
};

SessionGetEntityModelResponse _$SessionGetEntityModelResponseFromJson(
  Map<String, dynamic> json,
) =>
    SessionGetEntityModelResponse(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        ack: json['ack'] as String,
        statusMessage: json['status_message'] as String?,
        type: $enumDecode(_$SessionEntityModelTypeEnumMap, json['type']),
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionGetEntityModelResponseToJson(
  SessionGetEntityModelResponse instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'ack': instance.ack,
  'status_message': instance.statusMessage,
  'type': _$SessionEntityModelTypeEnumMap[instance.type]!,
  'model': instance.model?.toJson(),
};

const _$SessionEntityModelTypeEnumMap = {
  SessionEntityModelType.none: 'none',
  SessionEntityModelType.creature: 'creature',
  SessionEntityModelType.npc: 'npc',
};
