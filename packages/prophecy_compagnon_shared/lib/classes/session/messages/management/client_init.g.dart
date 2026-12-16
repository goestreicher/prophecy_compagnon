// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_init.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionClientInit _$SessionClientInitFromJson(Map<String, dynamic> json) =>
    SessionClientInit(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
      )
      ..destination = json['destination'] as String
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionClientInitToJson(SessionClientInit instance) =>
    <String, dynamic>{
      'uuid': instance.uuid,
      'source': instance.source,
      'destination': instance.destination,
      'has_response': instance.hasResponse,
      'wait_response_timeout': instance.waitResponseTimeout,
      'broadcast_includes_self': instance.broadcastIncludesSelf,
    };

SessionClientInitResponse _$SessionClientInitResponseFromJson(
  Map<String, dynamic> json,
) =>
    SessionClientInitResponse(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        ack: json['ack'] as String,
        statusMessage: json['status_message'] as String?,
        session: GameSession.fromJson(json['session'] as Map<String, dynamic>),
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionClientInitResponseToJson(
  SessionClientInitResponse instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'ack': instance.ack,
  'status_message': instance.statusMessage,
  'session': GameSession.toJsonFull(instance.session),
};
