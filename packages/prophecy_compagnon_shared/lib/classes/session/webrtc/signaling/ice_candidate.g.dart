// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ice_candidate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebRtcSignalingIceCandidate _$WebRtcSignalingIceCandidateFromJson(
  Map<String, dynamic> json,
) => WebRtcSignalingIceCandidate(
  uuid: json['uuid'] as String?,
  candidate: json['candidate'] as String?,
  sdpMid: json['sdp_mid'] as String?,
  sdpMLineIndex: (json['sdp_m_line_index'] as num?)?.toInt(),
  usernameFragment: json['username_fragment'] as String?,
);

Map<String, dynamic> _$WebRtcSignalingIceCandidateToJson(
  WebRtcSignalingIceCandidate instance,
) => <String, dynamic>{
  'uuid': instance.uuid,
  'candidate': ?instance.candidate,
  'sdp_mid': ?instance.sdpMid,
  'sdp_m_line_index': ?instance.sdpMLineIndex,
  'username_fragment': ?instance.usernameFragment,
};
