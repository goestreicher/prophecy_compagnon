// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_map_visibility.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionEntityMapSetVisibility _$SessionEntityMapSetVisibilityFromJson(
  Map<String, dynamic> json,
) =>
    SessionEntityMapSetVisibility(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        broadcastIncludesSelf:
            json['broadcast_includes_self'] as bool? ?? false,
        entityId: json['entity_id'] as String,
        mapId: json['map_id'] as String,
        visibility: json['visibility'] as bool,
        clientUuid: json['client_uuid'] as String?,
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt();

Map<String, dynamic> _$SessionEntityMapSetVisibilityToJson(
  SessionEntityMapSetVisibility instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'entity_id': instance.entityId,
  'map_id': instance.mapId,
  'visibility': instance.visibility,
  'client_uuid': instance.clientUuid,
};
