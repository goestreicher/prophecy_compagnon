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

import 'package:flutter_webrtc/flutter_webrtc.dart';

enum WebRtcNegotiationStatus {
  pending,
  success,
  error,
  timeout,
  rejected,
  ;
}

class WebRtcNegotiationResult {
  WebRtcNegotiationResult({
    required this.clientUuid,
    required this.displayName,
    required this.connection,
    this.sessionMessagesChannel,
    this.status = WebRtcNegotiationStatus.pending,
    this.message,
  });

  final String clientUuid;
  final String displayName;
  RTCPeerConnection connection;
  RTCDataChannel? sessionMessagesChannel;
  WebRtcNegotiationStatus status;
  String? message;
}

class WebRtcEstablishedConnection {
  WebRtcEstablishedConnection(WebRtcNegotiationResult negotiationResult)
    : clientUuid = negotiationResult.clientUuid,
      displayName = negotiationResult.displayName,
      connection = negotiationResult.connection,
      sessionMessagesChannel = negotiationResult.sessionMessagesChannel!;

  final String clientUuid;
  final String displayName;
  RTCPeerConnection connection;
  RTCDataChannel sessionMessagesChannel;
}

abstract class SessionSignalingService {
  SessionSignalingService({
    required this.sessionUuid,
    this.onConnectionStateChanged,
    this.onClientConnected,
  });

  final String sessionUuid;
  final void Function(bool)? onConnectionStateChanged;
  final Function(WebRtcEstablishedConnection)? onClientConnected;

  bool get connected;
  Future<void> initialize();
  Future<void> declareMaster(String uuid);
  Future<WebRtcNegotiationResult> connectToRemoteSession({ required String clientUuid, required String displayName });
  Future<void> shutdown();
}