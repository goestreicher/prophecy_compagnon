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

import 'package:flutter/foundation.dart';
import 'package:prophecy_compagnon_shared/classes/character/tendencies.dart';
import 'package:prophecy_compagnon_shared/classes/entity/effect.dart';
import 'package:prophecy_compagnon_shared/classes/human_character.dart';
import 'package:prophecy_compagnon_shared/classes/player_character.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/client_init.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_set_state.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_effect.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_property_status.dart';
import 'package:uuid/uuid.dart';

class SessionMessageBusClientException implements Exception {
  SessionMessageBusClientException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class SessionMessageBusClient {
  SessionMessageBusClient({
    this.onDisconnected,
  })
    : uuid = Uuid().v4().toString(),
      stream = StreamController<SessionMessage>.broadcast(),
      connected = ValueNotifier<bool>(false),
      _responses = <String, SessionMessageResponse?>{},
      _responseCallbacks = <String, SessionMessageResponseCallback>{};

  static SessionMessageBusClient? instance;

  Future<GameSession?> connect(Map<String, dynamic> configuration);
  Future<void> disconnect();
  void publishToPeers(SessionMessage m);

  final String uuid;
  final StreamController<SessionMessage> stream;
  final ValueNotifier<bool> connected;
  final void Function()? onDisconnected;
  final Map<String, SessionMessageResponse?> _responses;
  final Map<String, SessionMessageResponseCallback> _responseCallbacks;

  bool get isMaster => _session?.master == uuid;

  GameSession? get session => _session;
  set session(GameSession? s) {
    if(_session != null) {
      throw(
        SessionMessageBusClientException(
          'Une session est déjà connectée'
        )
      );
    }

    if(s != null) {
      _session = s;
    }
  }
  GameSession? _session;

  // TODO: implement entities control
  String clientControlling(String entityId) => SessionMessage.masterIdentifier;

  bool controlling(String entityId) =>
      clientControlling(entityId) == uuid;

  void publish(SessionMessage m) {
    if(session == null && m is! SessionClientInit) {
      throw SessionMessageBusClientException('Pas de session en cours');
    }

    m.source = uuid;

    // Shortcut for internal process communications: do not go back to the
    // central message bus
    if(m.destination == uuid) {
      onSessionMessageReceived(m);
    }
    else {
      if(m.destination == SessionMessage.broadcast && m.broadcastIncludesSelf) {
        onSessionMessageReceived(SessionMessage.fromJson(m.toJson()));
      }
      publishToPeers(SessionMessage.fromJson(m.toJson()));
    }
  }

  Future<SessionMessageResponse> publishAndWaitForResponse(SessionMessage m) async {
    if(!m.hasResponse) {
      throw ArgumentError("Session message ${m.runtimeType} does not expect a response");
    }

    _responses[m.uuid] = null;

    var waitDone = false;
    var waitFuture = Future.doWhile(() async {
      if(waitDone) return false;
      await Future.delayed(Duration(milliseconds: 200));
      return _responses[m.uuid] == null;
    });
    if(m.waitResponseTimeout != null) {
      waitFuture = waitFuture
        .timeout(
          Duration(seconds: m.waitResponseTimeout!),
        )
        .catchError((Object e) {
          waitDone = true;
          if(e is TimeoutException) {
            _responses[m.uuid] = SessionMessageResponse.fromRequest(
              request: m,
              status: SessionMessageResponseStatus.timeout,
            );
          }
          else {
            throw e;
          }
        });
    }
    publish(m);
    await waitFuture;

    return _responses.remove(m.uuid)!;
  }

  void publishWithResponseCallback(SessionMessage m, SessionMessageResponseCallback cb) {
    if(!m.hasResponse) {
      throw ArgumentError("Session message ${m.runtimeType} does not expect a response");
    }

    if(_responseCallbacks.containsKey(m.uuid)) {
      throw ArgumentError("Callback already registered for ${m.uuid}");
    }

    _responseCallbacks[m.uuid] = cb;
    publishAndWaitForResponse(m);
  }

  @protected
  void onSessionMessageReceived(SessionMessage m) {
    if(m is SessionSetStateMessage) {
      m.apply(_session!);
    }
    else if (m is SessionEntitySetPropertyMessage) {
      _doEntitySetProperty(m);
    }
    else if (m is SessionEntityEffectMessage) {
      _doEntityEffect(m);
    }
    else if(m is SessionMessageResponse) {
      if(_responseCallbacks.containsKey(m.ack)) {
        var cb = _responseCallbacks.remove(m.ack);
        cb!(m);
      }
      else if(_responses.containsKey(m.ack)) {
        _responses[m.ack] = m;
      }
    }
    else {
      stream.add(m);
    }
  }

  void _doEntitySetProperty(SessionEntitySetPropertyMessage m) {
    var entity = session?.entity(m.entityId);
    if(entity == null || entity is! HumanCharacter) return;

    switch(m.property) {
      case EntityMessageProperty.useLuckPoints:
        entity.usedLuck += m.value as int;
      case EntityMessageProperty.gainLuckPoints:
        entity.gainLuckPoints(m.value as int);
      case EntityMessageProperty.useProficiencyPoints:
        entity.usedProficiency += m.value as int;
      case EntityMessageProperty.gainProficiencyPoints:
        entity.gainProficiencyPoints(m.value as int);
      case EntityMessageProperty.updateTendency:
        entity.tendencies.update(m.value as CharacterTendencyUpdate);
      case EntityMessageProperty.addCumulativeAttackMalus:
        entity.cumulativeAttackMalus += (m.value as int);
      case EntityMessageProperty.setCumulativeAttackMalus:
        entity.cumulativeAttackMalus = (m.value as int);
      case EntityMessageProperty.addCumulativeDefenseMalus:
        entity.cumulativeDefenseMalus += (m.value as int);
      case EntityMessageProperty.setCumulativeDefenseMalus:
        entity.cumulativeDefenseMalus = (m.value as int);
      case EntityMessageProperty.gainExperience:
        if(entity is PlayerCharacter) {
          entity.experience += (m.value as int);
        }
    }
  }

  void _doEntityEffect(SessionEntityEffectMessage m) {
    var entity = session?.entity(m.entityId);
    if(entity == null) return;

    if(m is SessionEntityAddEffectMessage) {
      entity.effects.add(m.effect);
      if(m.effect.canApply(target: entity, activationDiceThrowEvaluation: m.activationDiceThrowEvaluation)) {
        m.effect.apply(
            target: entity,
            activationDiceThrowEvaluation: m.activationDiceThrowEvaluation
        );
      }
    }
    else if(m is SessionEntityUnapplyEffectMessage) {
      var candidates = entity.effects.where((EntityEffect e) => e.id == m.effectId);
      if(candidates.isNotEmpty) {
        candidates.first.unapply(target: entity);
        if(candidates.first.removeOnUnapply) {
          entity.effects.remove(candidates.first);
        }
      }
    }
  }
}