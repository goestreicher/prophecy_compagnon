// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionJoinRequest _$SessionJoinRequestFromJson(Map<String, dynamic> json) =>
    SessionJoinRequest(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        clientUuid: json['client_uuid'] as String,
        displayName: json['display_name'] as String,
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionJoinRequestToJson(SessionJoinRequest instance) =>
    <String, dynamic>{
      'uuid': instance.uuid,
      'source': instance.source,
      'destination': instance.destination,
      'has_response': instance.hasResponse,
      'wait_response_timeout': instance.waitResponseTimeout,
      'broadcast_includes_self': instance.broadcastIncludesSelf,
      'client_uuid': instance.clientUuid,
      'display_name': instance.displayName,
    };
