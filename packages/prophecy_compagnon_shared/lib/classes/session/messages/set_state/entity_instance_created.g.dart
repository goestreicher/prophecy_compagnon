// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_instance_created.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionEntityInstanceCreated _$SessionEntityInstanceCreatedFromJson(
  Map<String, dynamic> json,
) =>
    SessionEntityInstanceCreated(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        entity: EntityInstance.fromJson(json['entity'] as Map<String, dynamic>),
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionEntityInstanceCreatedToJson(
  SessionEntityInstanceCreated instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'entity': instance.entity.toJson(),
};
