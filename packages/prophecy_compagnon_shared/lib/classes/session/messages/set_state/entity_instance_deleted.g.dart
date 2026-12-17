// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_instance_deleted.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionEntityInstanceDeleted _$SessionEntityInstanceDeletedFromJson(
  Map<String, dynamic> json,
) =>
    SessionEntityInstanceDeleted(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        entityId: json['entity_id'] as String,
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionEntityInstanceDeletedToJson(
  SessionEntityInstanceDeleted instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'entity_id': instance.entityId,
};
