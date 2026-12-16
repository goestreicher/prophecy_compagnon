// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_action_rank.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionEncounterTurnSetActionRankMessage
_$SessionEncounterTurnSetActionRankMessageFromJson(Map<String, dynamic> json) =>
    SessionEncounterTurnSetActionRankMessage(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        actionUuid: json['action_uuid'] as String,
        rank: (json['rank'] as num).toInt(),
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionEncounterTurnSetActionRankMessageToJson(
  SessionEncounterTurnSetActionRankMessage instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'action_uuid': instance.actionUuid,
  'rank': instance.rank,
};
