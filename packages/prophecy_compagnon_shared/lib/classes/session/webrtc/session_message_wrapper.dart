/*
 * Copyright (C) 2026 Grégory Oestreicher
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as
 * published by the Free Software Foundation, either version 3 of the
 * License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'dart:convert';
import 'dart:math';

import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';

part 'session_message_wrapper.g.dart';

// 16k with some room for the JSON encoding overhead
const _webRtcDataChannelMaxMessageSize = (1 << 14) - 512;

class WebRtcMessageReassemblyException implements Exception {
  WebRtcMessageReassemblyException({ required this.message });

  final String message;

  @override
  String toString() => message;
}

@JsonSerializable()
class WebRtcSessionMessageChunk {
  WebRtcSessionMessageChunk({
    required this.messageId,
    this.count = 1,
    this.index = 0,
    required this.chunk,
  });

  final String messageId;
  final int count;
  final int index;
  final String chunk;

  factory WebRtcSessionMessageChunk.fromJson(Map<String, dynamic> json) =>
      _$WebRtcSessionMessageChunkFromJson(json);

  Map<String, dynamic> toJson() =>
      _$WebRtcSessionMessageChunkToJson(this);
}

class WebRtcSessionMessageWrapper {
  WebRtcSessionMessageWrapper({
    SessionMessage? message,
    List<WebRtcSessionMessageChunk>? chunks,
  })
  {
    if(message == null && chunks == null) {
      throw(ArgumentError('One of "message" or "chunks" must be given'));
    }

    if(message != null) {
      this.message = message;
      _splitMessage();
    }
    else {
      this.chunks = chunks!;
      _assembleMessage();
    }
  }

  late SessionMessage message;
  late List<WebRtcSessionMessageChunk> chunks;

  void _splitMessage() {
    chunks = <WebRtcSessionMessageChunk>[];
    var fullPayload = base64Encode(utf8.encode(json.encode(message.toJson())));

    if(fullPayload.length < _webRtcDataChannelMaxMessageSize) {
      chunks.add(
        WebRtcSessionMessageChunk(
          messageId: message.uuid,
          chunk: fullPayload
        )
      );
    }
    else {
      var split = <String>[];
      for(var i = 0; i < fullPayload.length; i += _webRtcDataChannelMaxMessageSize) {
        split.add(
          fullPayload.substring(
            i,
            (i + _webRtcDataChannelMaxMessageSize).clamp(0, fullPayload.length)
          )
        );
      }
      for(var i = 0; i < split.length; ++i) {
        chunks.add(
          WebRtcSessionMessageChunk(
            messageId: message.uuid,
            count: split.length,
            index: i,
            chunk: split[i],
          )
        );
      }
    }
  }

  void _assembleMessage() {
    num minCount = pow(2, 32);
    int maxCount = 0;
    for(var chunk in chunks) {
      if(chunk.count < minCount) minCount = chunk.count;
      if(chunk.count > maxCount) maxCount = chunk.count;
    }

    if(minCount != maxCount) {
      throw(
        WebRtcMessageReassemblyException(
          message: "Le nombre de fragments du message ${chunks.first.messageId} a changé en cours d'envoi ($minCount, $maxCount)"
        )
      );
    }

    if(chunks.length != minCount) {
      throw(
        WebRtcMessageReassemblyException(
          message: "Des fragments sont manquants et le message ne peut pas être lu (${chunks.length} vs. $minCount)"
        )
      );
    }

    chunks.sort((a, b) => a.index - b.index);
    var fullPayload = "";
    for(var chunk in chunks) {
      fullPayload += chunk.chunk;
    }

    try {
      var decodedPayload = json.decode(utf8.decode(base64Decode(fullPayload)));
      message = SessionMessage.fromJson(decodedPayload);
    }
    on FormatException {
      throw(
        WebRtcMessageReassemblyException(
          message: "Erreur lors du décodage du message"
        )
      );
    }
    catch(e, bt) {
      throw(
        WebRtcMessageReassemblyException(
          message: "Erreur lors de la conversion du message : ${e.toString()}\n$bt"
        )
      );
    }
  }
}