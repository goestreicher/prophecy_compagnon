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

import 'dart:async';
import 'dart:convert';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/session_message_wrapper.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling.dart';
import 'package:synchronized/synchronized.dart';

const int _receiveBufferMessageTimeout = 300;

class WebRtcSessionMessageChannel {
  WebRtcSessionMessageChannel({
    required this.connection,
    required this.onMessage,
  })
    : _receiveBuffer = <String, _WebRtcMessageBuffer>{}
  {
    connection.sessionMessagesChannel.onMessage = _onRtcMessage;
    _bufferPurgeTimer = Timer.periodic(
      const Duration(minutes: 1),
      (Timer timer) => _purgeBuffer(),
    );
  }

  final WebRtcEstablishedConnection connection;
  final void Function(SessionMessage) onMessage;
  final Map<String, _WebRtcMessageBuffer> _receiveBuffer;
  // ignore:unused_field
  late final Timer _bufferPurgeTimer;
  final Lock _bufferLock = Lock();

  bool get connected =>
      connection.connection.connectionState == RTCPeerConnectionState.RTCPeerConnectionStateConnected;

  Future<void> send(SessionMessage m) async {
    if(!connected) {
      return;
    }

    var wrapper = WebRtcSessionMessageWrapper(message: m);

    for(var chunk in wrapper.chunks) {
      connection.sessionMessagesChannel.send(
        RTCDataChannelMessage(
          json.encode(chunk.toJson())
        )
      );
    }
  }

  Future<void> close() async {
    if(connected) {
      connection.sessionMessagesChannel.onMessage = null;
      await connection.connection.close();
    }
  }

  Future<void> _onRtcMessage(RTCDataChannelMessage m) async {
    if(m.isBinary) return;

    try {
      var chunk = WebRtcSessionMessageChunk.fromJson(
        json.decode(
          m.text
        )
      );

      await(_bufferLock.synchronized(() async {
        if(!_receiveBuffer.containsKey(chunk.messageId)) {
          _receiveBuffer[chunk.messageId] = _WebRtcMessageBuffer(
            count: chunk.count,
            onMessageComplete: onMessage,
            onBufferInvalid: () async {
              await(_bufferLock.synchronized(() async {
                _receiveBuffer.remove(chunk.messageId);
              }));
            }
          );
        }
        _receiveBuffer[chunk.messageId]!.append(chunk);
      }));
    }
    catch(e) {
      // no-op, silently ignore malformed messages
    }
  }

  Future<void> _purgeBuffer() async {
    await(_bufferLock.synchronized(() async {
      int now = DateTime.timestamp().millisecondsSinceEpoch ~/ 1000;
      int ts = now - _receiveBufferMessageTimeout;

      _receiveBuffer.removeWhere(
        (String k, _WebRtcMessageBuffer b) => b.firstMessageTimestamp < ts
      );
    }));
  }
}

class _WebRtcMessageBuffer {
  _WebRtcMessageBuffer({
    required this.count,
    required this.onMessageComplete,
    required this.onBufferInvalid,
  })
    : firstMessageTimestamp = DateTime.timestamp().millisecondsSinceEpoch ~/ 1000,
      _buffer = <WebRtcSessionMessageChunk>[];

  final int count;
  final void Function(SessionMessage) onMessageComplete;
  final void Function() onBufferInvalid;
  final int firstMessageTimestamp; // 1-second precision timestamp
  final List<WebRtcSessionMessageChunk> _buffer;

  void append(WebRtcSessionMessageChunk c) {
    _buffer.add(c);
    _checkMessageComplete();
  }

  void _checkMessageComplete() {
    if(_buffer.length < count) return;

    try {
      var wrapper = WebRtcSessionMessageWrapper(chunks: _buffer);
      onMessageComplete(wrapper.message);
    }
    catch(e) {
      onBufferInvalid();
    }
  }
}