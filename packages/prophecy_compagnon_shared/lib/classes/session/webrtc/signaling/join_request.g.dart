// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebRtcSignalingJoinRequest _$WebRtcSignalingJoinRequestFromJson(
  Map<String, dynamic> json,
) => WebRtcSignalingJoinRequest(
  clientUuid: json['client_uuid'] as String,
  displayName: json['display_name'] as String,
  offer: createRTCSessionDescriptionFromJson(
    json['offer'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$WebRtcSignalingJoinRequestToJson(
  WebRtcSignalingJoinRequest instance,
) => <String, dynamic>{
  'client_uuid': instance.clientUuid,
  'display_name': instance.displayName,
  'offer': convertRTCSessionDescriptionToJson(instance.offer),
};
