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

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/connection_status.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/request_master.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_set_state.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_status_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/session_message_channel.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling_firebase.dart';
import 'package:prophecy_compagnon_shared/classes/settings/communication.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';


class SessionMessageBusConnectedClientInfo {
  const SessionMessageBusConnectedClientInfo({
    required this.uuid,
    required this.displayName,
  });

  final String uuid;
  final String displayName;
}


class SessionMessageBus {
  SessionMessageBus({
    required String sessionUuid,
    required this.onConnectionStateChanged,
  })
    : _sessionUuid = sessionUuid,
      _masterStreamController = StreamController<SessionMessage>.broadcast(),
      _connections = <String, WebRtcSessionMessageChannel>{};

  bool get connected => _signalingService?.connected ?? false;
  final void Function(bool) onConnectionStateChanged;

  String? get master => _master;

  final String _sessionUuid;
  SessionSignalingService? _signalingService;
  final StreamController<SessionMessage> _masterStreamController;
  String? _master;
  final Map<String, WebRtcSessionMessageChannel> _connections;

  Future<void> initialize() async {
    if(AppSettings.instance == null) {
      throw(ArgumentError(
        "Les réglages de l'application n'ont pas été initialisés"
      ));
    }

    switch(AppSettings.instance!.communication.signalingServerType) {
      case SettingsCommunicationSignalingServerType.none:
        // Nothing more to do here
        return;
      case SettingsCommunicationSignalingServerType.firebase:
        _signalingService = FirebaseSessionSignalingService(
          sessionUuid: _sessionUuid,
          onConnectionStateChanged: onConnectionStateChanged,
          onClientConnected: _newClientConnection,
        );
    }

    await _signalingService?.initialize();
  }

  Future<void> shutdown() async {
    await _signalingService?.shutdown();
    for(var c in _connections.values) {
      c.close();
    }
    onConnectionStateChanged(false);
  }

  void publish(SessionMessage message) {
    if(message.source == null) {
      return;
    }

    if(message.destination == SessionMessage.masterIdentifier) {
      if(_master == null) {
        if(message.hasResponse) {
          publish(
            SessionMessageResponse.fromRequest(
              request: message,
              source: SessionMessage.busIdentifier,
              status: SessionMessageResponseStatus.rejected,
              statusMessage: 'no master set on bus',
            )
          );
        }
        return;
      }
      message.destination = _master!;
    }

    if(!_canSend(message)) {
      if(message.hasResponse) {
        publish(
          SessionMessageResponse.fromRequest(
            request: message,
            source: SessionMessage.busIdentifier,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: 'unauthorized',
          )
        );
      }
      return;
    }

    if(message.destination == SessionMessage.busIdentifier) {
      _handleBusMessage(message);
      return;
    }

    if(
        message.destination != _master!
        && message.destination != SessionMessage.broadcast
        && !_connections.containsKey(message.destination)
    ) {
      if(message.hasResponse) {
        publish(
          SessionMessageResponse.fromRequest(
            request: message,
            source: SessionMessage.busIdentifier,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: 'unknown destination',
          ),
        );
      }
      return;
    }

    var destinations = <String>{};
    if(message.destination == SessionMessage.broadcast) {
      if(message.source != _master) {
        destinations.add(_master!);
      }
      for(var clientUuid in _connections.keys.where((String k) => k != message.source)) {
        destinations.add(clientUuid);
      }
    }
    else {
      destinations.add(message.destination);
    }

    for(var clientUuid in destinations) {
      if(clientUuid == _master) {
        _masterStreamController.add(message);
      }
      else {
        _connections[clientUuid]?.send(message);
      }
    }
  }

  // TODO: filter events
  Stream<SessionMessage> subscribe(String clientUuid) {
    return _masterStreamController.stream
      .where((SessionMessage m) {
          if(m.destination == clientUuid) return true;
          if(m.destination == SessionMessage.broadcast) {
            if(m.source == clientUuid) {
              return m.broadcastIncludesSelf;
            }
            return true;
          }
          return false;
        });
  }

  Iterable<SessionMessageBusConnectedClientInfo> connectedClients() =>
      _connections.values
        .map(
          (WebRtcSessionMessageChannel c) => SessionMessageBusConnectedClientInfo(
            uuid: c.connection.clientUuid,
            displayName: c.connection.displayName,
          )
        );

  void disconnectClient(String uuid) {
    if(_connections.containsKey(uuid)) {
      _connections[uuid]!.connection.connection.onConnectionState = null;
      _connections[uuid]!.close();

      _masterStreamController.add(
        SessionClientDisconnected(
          destination: _master!,
          clientUuid: _connections[uuid]!.connection.clientUuid,
          displayName: _connections[uuid]!.connection.displayName,
        )
      );

      // TODO: if this client controlled an entity, revert control back to master

      _connections.remove(uuid);
    }
  }

  bool _canSend(SessionMessage m) {
    if(m.source == null) return false;

    // Only master can change session state
    if(m is SessionSetStateMessage) {
      return m.source == _master;
    }

    // Only master can send session actions
    // TODO: also controlling clients can send actions about their entity
    if(m is SessionActionMessage) {
      return m.source == _master;
    }

    // Allow status messages
    // TODO: for entity status updates, allow master and the client controlling the entity
    if(m is SessionStatusMessage) {
      return true;
    }

    // Allow requests and responses
    return m.hasResponse || m is SessionMessageResponse;
  }

  Future<void> _newClientConnection(WebRtcEstablishedConnection result) async {
    if(_connections.containsKey(result.clientUuid)) {
      await _connections[result.clientUuid]!.close();
      _connections.remove(result.clientUuid);
    }

    result.connection.onConnectionState = (RTCPeerConnectionState state) {
      var disconnectStates = [
        RTCPeerConnectionState.RTCPeerConnectionStateClosed,
        RTCPeerConnectionState.RTCPeerConnectionStateDisconnected,
        RTCPeerConnectionState.RTCPeerConnectionStateFailed,
      ];

      if(disconnectStates.contains(state)) {
        disconnectClient(result.clientUuid);
      }
    };

    _connections[result.clientUuid] = WebRtcSessionMessageChannel(
      connection: result,
      onMessage: publish,
    );

    _masterStreamController.add(
      SessionClientJoined(
        destination: _master!,
        clientUuid: result.clientUuid,
        displayName: result.displayName
      )
    );
  }

  void _handleBusMessage(SessionMessage message) {
    if(message is SessionRequestMaster && message.source != null) {
      if(AppSettings.instance!.runUuid == message.runUuid) {
        _master = message.source;
        _signalingService?.declareMaster(_master!);
        _masterStreamController.add(
          SessionMessageResponse.fromRequest(
            request: message,
            source: SessionMessage.busIdentifier,
            status: SessionMessageResponseStatus.accepted,
          )
        );
      }
      else {
        _masterStreamController.add(
          SessionMessageResponse.fromRequest(
            request: message,
            source: SessionMessage.busIdentifier,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: 'Invalid "runUuid"',
          )
        );
      }

      return;
    }
  }
}