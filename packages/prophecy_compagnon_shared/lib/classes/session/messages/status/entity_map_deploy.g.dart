// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_map_deploy.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionEntityMapDeployMessage _$SessionEntityMapDeployMessageFromJson(
  Map<String, dynamic> json,
) =>
    SessionEntityMapDeployMessage(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        broadcastIncludesSelf:
            json['broadcast_includes_self'] as bool? ?? false,
        entityId: json['entity_id'] as String,
        mapId: json['map_id'] as String,
        item: SessionMapItem.fromJson(json['item'] as Map<String, dynamic>),
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt();

Map<String, dynamic> _$SessionEntityMapDeployMessageToJson(
  SessionEntityMapDeployMessage instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'entity_id': instance.entityId,
  'map_id': instance.mapId,
  'item': instance.item.toJson(),
};
