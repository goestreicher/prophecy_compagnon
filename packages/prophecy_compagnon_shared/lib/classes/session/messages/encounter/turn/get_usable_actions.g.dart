// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_usable_actions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionEncounterTurnGetUsableActions
_$SessionEncounterTurnGetUsableActionsFromJson(Map<String, dynamic> json) =>
    SessionEncounterTurnGetUsableActions(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        entityId: json['entity_id'] as String,
        excludedActionUuids:
            (json['excluded_action_uuids'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const <String>[],
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionEncounterTurnGetUsableActionsToJson(
  SessionEncounterTurnGetUsableActions instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'entity_id': instance.entityId,
  'excluded_action_uuids': instance.excludedActionUuids,
};

SessionEncounterTurnUsableActionEntry
_$SessionEncounterTurnUsableActionEntryFromJson(Map<String, dynamic> json) =>
    SessionEncounterTurnUsableActionEntry(
      entityId: json['entity_id'] as String,
      rank: (json['rank'] as num).toInt(),
      uuid: json['uuid'] as String,
    );

Map<String, dynamic> _$SessionEncounterTurnUsableActionEntryToJson(
  SessionEncounterTurnUsableActionEntry instance,
) => <String, dynamic>{
  'entity_id': instance.entityId,
  'rank': instance.rank,
  'uuid': instance.uuid,
};

SessionEncounterTurnGetUsableActionsResponse
_$SessionEncounterTurnGetUsableActionsResponseFromJson(
  Map<String, dynamic> json,
) =>
    SessionEncounterTurnGetUsableActionsResponse(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        ack: json['ack'] as String,
        statusMessage: json['status_message'] as String?,
        actionUuids: (json['action_uuids'] as List<dynamic>)
            .map((e) => e as String)
            .toList(),
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionEncounterTurnGetUsableActionsResponseToJson(
  SessionEncounterTurnGetUsableActionsResponse instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'ack': instance.ack,
  'status_message': instance.statusMessage,
  'action_uuids': instance.actionUuids,
};
