// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_message_wrapper.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebRtcSessionMessageChunk _$WebRtcSessionMessageChunkFromJson(
  Map<String, dynamic> json,
) => WebRtcSessionMessageChunk(
  messageId: json['message_id'] as String,
  count: (json['count'] as num?)?.toInt() ?? 1,
  index: (json['index'] as num?)?.toInt() ?? 0,
  chunk: json['chunk'] as String,
);

Map<String, dynamic> _$WebRtcSessionMessageChunkToJson(
  WebRtcSessionMessageChunk instance,
) => <String, dynamic>{
  'message_id': instance.messageId,
  'count': instance.count,
  'index': instance.index,
  'chunk': instance.chunk,
};
