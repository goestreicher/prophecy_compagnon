// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dice_throw_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionActionDiceThrowRequestMessage
_$SessionActionDiceThrowRequestMessageFromJson(Map<String, dynamic> json) =>
    SessionActionDiceThrowRequestMessage(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        entityId: json['entity_id'] as String,
        request: DiceThrowRequest.fromJson(
          json['request'] as Map<String, dynamic>,
        ),
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionActionDiceThrowRequestMessageToJson(
  SessionActionDiceThrowRequestMessage instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'entity_id': instance.entityId,
  'request': instance.request.toJson(),
};

SessionActionDiceThrowResponse _$SessionActionDiceThrowResponseFromJson(
  Map<String, dynamic> json,
) =>
    SessionActionDiceThrowResponse(
        uuid: json['uuid'] as String?,
        source: json['source'] as String?,
        destination: json['destination'] as String,
        ack: json['ack'] as String,
        statusMessage: json['status_message'] as String?,
        diceThrowRequest: DiceThrowRequest.fromJson(
          json['dice_throw_request'] as Map<String, dynamic>,
        ),
        diceThrowResult: DiceThrowResult.fromJson(
          json['dice_throw_result'] as Map<String, dynamic>,
        ),
      )
      ..hasResponse = json['has_response'] as bool
      ..waitResponseTimeout = (json['wait_response_timeout'] as num?)?.toInt()
      ..broadcastIncludesSelf = json['broadcast_includes_self'] as bool;

Map<String, dynamic> _$SessionActionDiceThrowResponseToJson(
  SessionActionDiceThrowResponse instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'source': instance.source,
  'destination': instance.destination,
  'has_response': instance.hasResponse,
  'wait_response_timeout': instance.waitResponseTimeout,
  'broadcast_includes_self': instance.broadcastIncludesSelf,
  'ack': instance.ack,
  'status_message': instance.statusMessage,
  'dice_throw_request': instance.diceThrowRequest.toJson(),
  'dice_throw_result': instance.diceThrowResult.toJson(),
};
