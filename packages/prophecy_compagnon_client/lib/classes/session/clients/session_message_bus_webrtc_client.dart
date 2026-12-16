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
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/client_init.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/session_message_channel.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling_firebase.dart';
import 'package:prophecy_compagnon_shared/classes/settings/communication.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';

class SessionMessageBusWebRtcClient extends SessionMessageBusClient {
  SessionMessageBusWebRtcClient({
    required this.sessionUuid,
    required this.displayName,
    super.onDisconnected,
  })
  {
    SessionMessageBusClient.instance = this;
  }

  final String sessionUuid;
  final String displayName;
  SessionSignalingService? _signalingService;
  WebRtcSessionMessageChannel? connection;

  @override
  Future<GameSession?> connect(Map<String, dynamic> configuration) async {
    if(AppSettings.instance == null) {
      throw(ArgumentError(
        "Les réglages de l'application n'ont pas été initialisés"
      ));
    }

    switch(AppSettings.instance!.communication.signalingServerType) {
      case SettingsCommunicationSignalingServerType.none:
        // Nothing possible here
        throw(
          SessionMessageBusClientException(
            'Pas de service de signalisation configuré'
          )
        );
      case SettingsCommunicationSignalingServerType.firebase:
        _signalingService = FirebaseSessionSignalingService(
          sessionUuid: sessionUuid,
        );
    }

    await _signalingService!.initialize();

    var pc = await createPeerConnection({});
    var offer = await pc.createOffer();
    await pc.setLocalDescription(offer);

    var result = await _signalingService!.connectToRemoteSession(
      clientUuid: uuid,
      displayName: displayName,
    );

    if(result.status != WebRtcNegotiationStatus.success) {
      throw(
        SessionMessageBusClientException(
          "Échec de la négotiation RTC${result.message != null ? ' :\n${result.message!}' : ''}"
        )
      );
    }
    if(result.sessionMessagesChannel == null) {
      throw(
        SessionMessageBusClientException(
          "Canal de données non établi"
        )
      );
    }

    connection = WebRtcSessionMessageChannel(
      connection: WebRtcEstablishedConnection(result),
      onMessage: onSessionMessageReceived,
    );
    connection!.connection.connection.onConnectionState = (_) {
      connected.value = connection!.connected;
      if(!connection!.connected) onDisconnected?.call();
    };

    var response = await publishAndWaitForResponse(SessionClientInit());
    if(response is! SessionClientInitResponse) {
      return null;
    }

    session = response.session;
    return session;
  }

  @override
  Future<void> disconnect() async {
    connection?.close();
    onDisconnected?.call();
  }

  @override
  void publishToPeers(SessionMessage m) {
    if(connection == null) {
      return;
    }

    connection!.send(m);
  }
}