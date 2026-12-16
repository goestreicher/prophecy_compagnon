// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebRtcSignalingJoinAnswer _$WebRtcSignalingJoinAnswerFromJson(
  Map<String, dynamic> json,
) => WebRtcSignalingJoinAnswer(
  status: $enumDecode(_$WebRtcSignalingJoinAnswerStatusEnumMap, json['status']),
  message: json['message'] as String?,
  answer: json['answer'] == null
      ? null
      : createRTCSessionDescriptionFromJson(
          json['answer'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$WebRtcSignalingJoinAnswerToJson(
  WebRtcSignalingJoinAnswer instance,
) => <String, dynamic>{
  'status': _$WebRtcSignalingJoinAnswerStatusEnumMap[instance.status]!,
  'message': ?instance.message,
  'answer': convertRTCSessionDescriptionToJson(instance.answer),
};

const _$WebRtcSignalingJoinAnswerStatusEnumMap = {
  WebRtcSignalingJoinAnswerStatus.accepted: 'accepted',
  WebRtcSignalingJoinAnswerStatus.rejected: 'rejected',
  WebRtcSignalingJoinAnswerStatus.error: 'error',
};
