// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_pc_review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionStartPlayerCharacterReview _$SessionStartPlayerCharacterReviewFromJson(
  Map<String, dynamic> json,
) =>
    SessionStartPlayerCharacterReview(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        playerCharacterIds: (json['player_character_ids'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList(),
        canUnselect: json['can_unselect'] as bool? ?? true,
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionStartPlayerCharacterReviewToJson(
  SessionStartPlayerCharacterReview instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'player_character_ids': instance.playerCharacterIds,
  'can_unselect': instance.canUnselect,
};

SessionPlayerCharacterReviewResponse
_$SessionPlayerCharacterReviewResponseFromJson(Map<String, dynamic> json) =>
    SessionPlayerCharacterReviewResponse(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        ack: json['ack'] as String,
        statusMessage: json['status_message'] as String?,
        selected: (json['selected'] as List<dynamic>)
            .map((e) => e as String)
            .toList(),
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionPlayerCharacterReviewResponseToJson(
  SessionPlayerCharacterReviewResponse instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'ack': instance.ack,
  'status_message': instance.statusMessage,
  'selected': instance.selected,
};
