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

import 'package:prophecy_compagnon_mj/classes/session/session_message_bus.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/request_master.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';

class SessionMessageBusLocalClient extends SessionMessageBusClient {
  SessionMessageBusLocalClient({
    required this.sessionUuid,
  })
  {
    _bus = SessionMessageBus(
      sessionUuid: sessionUuid,
      onConnectionStateChanged: (bool v) {
        connected.value = v;
      },
    );
    SessionMessageBusClient.instance = this;
  }

  final String sessionUuid;
  late final SessionMessageBus _bus;

  @override
  Future<GameSession?> connect(Map<String, dynamic> configuration) async {
    if(AppSettings.instance == null) {
      throw(SessionMessageBusClientException(
        "Les réglages de l'application n'ont pas été initialisés"
      ));
    }

    session = await GameSessionStore().get(sessionUuid);
    if(session == null) {
      throw(SessionMessageBusClientException(
        'Impossible de charger la session depuis le store'
      ));
    }
    session!.master = uuid;

    await _bus.initialize();
    _bus
      .subscribe(uuid)
      .listen((SessionMessage m) => onSessionMessageReceived(m));

    var response = await publishAndWaitForResponse(
      SessionRequestMaster(
        source: uuid,
        runUuid: AppSettings.instance!.runUuid,
        waitResponseTimeout: 2,
      )
    );

    if(response.status != SessionMessageResponseStatus.accepted) {
      throw(
        SessionMessageBusClientException(
          'Demande de contrôle du bus rejetée (status ${response.status})'
        )
      );
    }

    return session;
  }

  @override
  Future<void> disconnect() async {
    await _bus.shutdown();
  }

  @override
  void publishToPeers(SessionMessage m) {
    _bus.publish(m);
  }

  Iterable<SessionMessageBusConnectedClientInfo> connectedClients() =>
      _bus.connectedClients();

  void disconnectClient(String uuid) =>
      _bus.disconnectClient(uuid);
}