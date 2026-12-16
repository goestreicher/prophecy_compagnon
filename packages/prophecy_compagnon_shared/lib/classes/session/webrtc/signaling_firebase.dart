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

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/join_request.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling/ice_candidate.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling/join_answer.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling/join_request.dart';
import 'package:prophecy_compagnon_shared/classes/settings/communication.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';

const String _joinRequestsCollection = 'join-requests';
const String _joinAnswersCollection  = 'join-answers';
const String _iceCandidatesCollection = 'ice-candidates';
const int _globalWebRtcNegotiationTimeout = 60;
const int _webRtcNegotiationAnswerWaitTimeout = 30;
const String _sessionMessagesDataChannelLabel = '_SessionMessages';

class FirebaseSessionSignalingService extends SessionSignalingService {
  FirebaseSessionSignalingService({
    required super.sessionUuid,
    super.onConnectionStateChanged,
    super.onClientConnected,
  })
    : db = FirebaseFirestore.instance
  {
    session = db.collection('sessions').doc(sessionUuid);
  }

  final FirebaseFirestore db;
  late final DocumentReference session;
  bool _connected = false;
  bool _isDeclaredMaster = false;

  @override
  bool get connected => _connected;

  @override
  Future<void> initialize() async {
  }

  @override
  Future<void> declareMaster(String uuid) async {
    await session.set({
      'master': uuid,
    });
    _connected = true;
    onConnectionStateChanged?.call(_connected);
    _isDeclaredMaster = true;

    var joinRoom = session.collection(_joinRequestsCollection);

    joinRoom.snapshots()
      .listen((QuerySnapshot<Map<String, dynamic>> event) {
        for(var change in event.docChanges) {
          if(change.type == DocumentChangeType.added) {
            _handleJoinRequest(change.doc);
          }
        }
      });
  }

  @override
  Future<WebRtcNegotiationResult> connectToRemoteSession({
    required String clientUuid,
    required String displayName,
  }) async {
    if(_isDeclaredMaster) {
      throw(
        ArgumentError(
          "Le client maître ne peut pas se connecter à une session distante"
        )
      );
    }

    var requestDoc = session
      .collection(_joinRequestsCollection)
      .doc(clientUuid);
    var answerDoc = session
      .collection(_joinAnswersCollection)
      .doc(clientUuid);
    var localIceCandidatesCollection = session
      .collection(_iceCandidatesCollection)
      .doc(clientUuid)
      .collection('caller');
    var peerIceCandidatesCollection = session
      .collection(_iceCandidatesCollection)
      .doc(clientUuid)
      .collection('callee');

    var result = WebRtcNegotiationResult(
      clientUuid: clientUuid,
      displayName: displayName,
      connection: await createPeerConnection(_appSettingsToRTCPeerConnectionConfiguration()),
    );
    var offer = await result.connection.createOffer();
    await result.connection.setLocalDescription(offer);

    result.sessionMessagesChannel = await result.connection.createDataChannel(
        _sessionMessagesDataChannelLabel,
        RTCDataChannelInit()
    );

    result.connection.onIceCandidate = (RTCIceCandidate candidate) {
      if(candidate.candidate != null) {
        var c = WebRtcSignalingIceCandidate.fromRTCIceCandidate(candidate);
        localIceCandidatesCollection.doc(c.uuid).set(c.toJson());
      }
    };

    var iceCandidatesBacklog = <RTCIceCandidate>[];
    peerIceCandidatesCollection.snapshots()
      .listen((QuerySnapshot<Map<String, dynamic>> event) async {
        for(var change in event.docChanges) {
          if(change.type == DocumentChangeType.added) {
            try {
              var c = WebRtcSignalingIceCandidate.fromJson(change.doc.data()!);
              if((await result.connection.getRemoteDescription()) == null) {
                iceCandidatesBacklog.add(c.toRTCIceCandidate());
              }
              else {
                result.connection.addCandidate(c.toRTCIceCandidate());
              }
              peerIceCandidatesCollection.doc(change.doc.id).delete();
            }
            catch(e) {
              // just ignore decoding errors
            }
          }
        }
      });

    result.connection.onConnectionState = (RTCPeerConnectionState state) {
      if(state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
        result.status = WebRtcNegotiationStatus.success;
      }
    };

    var negotiationDone = false;
    var negotiationFuture = Future.doWhile(() async {
        if(negotiationDone) return false;
        await Future.delayed(Duration(milliseconds: 200));

        if(result.status == WebRtcNegotiationStatus.success) {
          return result.sessionMessagesChannel == null;
        }
        else {
          return result.status == WebRtcNegotiationStatus.pending;
        }
      })
      .timeout(Duration(seconds: _globalWebRtcNegotiationTimeout))
      .catchError((Object e) {
        negotiationDone = true;
        if(e is TimeoutException) {
          result.status = WebRtcNegotiationStatus.timeout;
        }
        else {
          result.status = WebRtcNegotiationStatus.error;
          result.message = e.toString();
        }
      });

    var joinRequest = WebRtcSignalingJoinRequest(
      clientUuid: clientUuid,
      displayName: displayName,
      offer: offer
    );

    WebRtcSignalingJoinAnswer? joinAnswer;

    var waitAnswerDone = false;
    var waitAnswerFuture = Future.doWhile(() async {
        if(waitAnswerDone) return false;
        await Future.delayed(Duration(milliseconds: 200));
        return joinAnswer == null;
      })
      .timeout(Duration(seconds: _webRtcNegotiationAnswerWaitTimeout))
      .catchError((Object e) {
        waitAnswerDone = true;
        if(e is TimeoutException) {
          result.status = WebRtcNegotiationStatus.timeout;
        }
        else {
          result.status = WebRtcNegotiationStatus.error;
          result.message = e.toString();
        }
      });
    answerDoc.snapshots().listen((DocumentSnapshot<Map<String, dynamic>> event) {
      var data = event.data();
      if(event.exists && data != null) {
        waitAnswerDone = true;
        try {
          joinAnswer = WebRtcSignalingJoinAnswer.fromJson(data);
        }
        catch(e) {
          result.status = WebRtcNegotiationStatus.error;
          result.message = e.toString();
        }
      }
    });

    await requestDoc.set(joinRequest.toJson());
    await waitAnswerFuture;
    await answerDoc.delete();

    if(joinAnswer == null) {
      result.status = WebRtcNegotiationStatus.error;
      result.message = "Pas de réponse reçue ou réponse invalide";
    }
    else {
      switch (joinAnswer?.status) {
        case null:
          result.status = WebRtcNegotiationStatus.error;
          result.message = "Pas de réponse reçue ou réponse invalide";
        case WebRtcSignalingJoinAnswerStatus.rejected:
          result.status = WebRtcNegotiationStatus.rejected;
          result.message = "Demande de connexion rejetée";
        case WebRtcSignalingJoinAnswerStatus.error:
          result.status = WebRtcNegotiationStatus.error;
          result.message = "Erreur lors du traitement de la demande";
        case WebRtcSignalingJoinAnswerStatus.accepted:
          break;
      }
    }
    if(result.status != WebRtcNegotiationStatus.pending) {
      return result;
    }

    await result.connection.setRemoteDescription(joinAnswer!.answer!);
    for(var c in iceCandidatesBacklog) {
      result.connection.addCandidate(c);
    }

    await negotiationFuture;
    return result;
  }

  @override
  Future<void> shutdown() async {
    await db.collection('sessions').doc(sessionUuid).delete();
  }

  Future<void> _handleJoinRequest(DocumentSnapshot<Map<String, dynamic>> requestDoc) async {
    WebRtcSignalingJoinRequest joinRequest;
    DocumentReference<Map<String, dynamic>> answerDoc;

    try {
      joinRequest = WebRtcSignalingJoinRequest.fromJson(requestDoc.data()!);
      answerDoc = session
          .collection(_joinAnswersCollection)
          .doc(joinRequest.clientUuid);

      var messageBus = SessionMessageBusClient.instance;
      if(messageBus == null) {
        return;
      }

      var joinResponse = await messageBus.publishAndWaitForResponse(
        SessionJoinRequest(
          source: SessionMessage.busIdentifier,
          clientUuid: joinRequest.clientUuid,
          displayName: joinRequest.displayName
        )
      );

      if(joinResponse.status != SessionMessageResponseStatus.accepted) {
        answerDoc.set(
          WebRtcSignalingJoinAnswer(
            status: WebRtcSignalingJoinAnswerStatus.rejected,
            message: "Demande de connexion refusée",
          )
          .toJson()
        );
        return;
      }
    }
    catch(e) {
      return;
    }
    finally {
      await session.collection(_joinRequestsCollection).doc(requestDoc.id).delete();
    }

    var localIceCandidatesCollection = session
        .collection(_iceCandidatesCollection)
        .doc(joinRequest.clientUuid)
        .collection('callee');
    var peerIceCandidatesCollection = session
        .collection(_iceCandidatesCollection)
        .doc(joinRequest.clientUuid)
        .collection('caller');

    if(onClientConnected == null) {
      answerDoc.set(
        WebRtcSignalingJoinAnswer(
          status: WebRtcSignalingJoinAnswerStatus.error,
          message: "Cette session n'accepte pas les connexions",
        )
        .toJson()
      );
    }

    var result = WebRtcNegotiationResult(
      clientUuid: joinRequest.clientUuid,
      displayName: joinRequest.displayName,
      connection: await createPeerConnection(_appSettingsToRTCPeerConnectionConfiguration()),
    );

    result.connection.onIceCandidate = (RTCIceCandidate candidate) {
      if(candidate.candidate != null) {
        var c = WebRtcSignalingIceCandidate.fromRTCIceCandidate(candidate);
        localIceCandidatesCollection.doc(c.uuid).set(c.toJson());
      }
    };

    var iceCandidatesBacklog = <RTCIceCandidate>[];
    peerIceCandidatesCollection.snapshots()
      .listen((QuerySnapshot<Map<String, dynamic>> event) async {
        for(var change in event.docChanges) {
          if(change.type == DocumentChangeType.added) {
            try {
              var c = WebRtcSignalingIceCandidate.fromJson(change.doc.data()!);
              if((await result.connection.getRemoteDescription()) == null) {
                iceCandidatesBacklog.add(c.toRTCIceCandidate());
              }
              else {
                result.connection.addCandidate(c.toRTCIceCandidate());
              }
              peerIceCandidatesCollection.doc(change.doc.id).delete();
            }
            catch(e) {
              // Ignore decoding errors
            }
          }
        }
      });

    result.connection.onConnectionState = (RTCPeerConnectionState state) {
      if(state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
        result.status = WebRtcNegotiationStatus.success;
      }
    };

    result.connection.onDataChannel = (RTCDataChannel channel) {
      if(channel.label == _sessionMessagesDataChannelLabel) {
        result.sessionMessagesChannel = channel;
      }
    };

    var endNegotiation = false;
    var negotiationFuture = Future.doWhile(() async {
        if(endNegotiation) return false;
        await Future.delayed(Duration(milliseconds: 200));

        if(result.status == WebRtcNegotiationStatus.success) {
          return result.sessionMessagesChannel == null;
        }
        else {
          return result.status == WebRtcNegotiationStatus.pending;
        }
      })
      .timeout(Duration(seconds: _globalWebRtcNegotiationTimeout))
      .catchError((Object e) {
        endNegotiation = true;
        if(e is TimeoutException) {
          result.status = WebRtcNegotiationStatus.timeout;
        }
        else {
          result.status = WebRtcNegotiationStatus.error;
          result.message = e.toString();
        }
      });

    await result.connection.setRemoteDescription(joinRequest.offer);
    var answer = await result.connection.createAnswer();
    await result.connection.setLocalDescription(answer);
    var joinAnswer = WebRtcSignalingJoinAnswer(
      status: WebRtcSignalingJoinAnswerStatus.accepted,
      answer: answer,
    );

    await answerDoc.set(joinAnswer.toJson());
    if(joinAnswer.status != WebRtcSignalingJoinAnswerStatus.accepted) {
      return;
    }

    for(var c in iceCandidatesBacklog) {
      result.connection.addCandidate(c);
    }

    await negotiationFuture;
    if(result.status == WebRtcNegotiationStatus.success && result.sessionMessagesChannel != null) {
      result.connection.onConnectionState = null;
      result.connection.onIceCandidate = null;
      result.connection.onDataChannel = null;
      onClientConnected!(WebRtcEstablishedConnection(result));
    }
  }
}

Map<String, dynamic> _appSettingsToRTCPeerConnectionConfiguration() {
  var ret = <String, dynamic>{};

  ret['alwaysNegotiateDataChannels'] = true;

  ret['iceServers'] = (AppSettings.instance?.communication.iceServers ?? <SettingsCommunicationIceServer>[])
    .map(
      (SettingsCommunicationIceServer s) => {
        'urls': s.url,
        'username': ?s.username,
        'credential': ?s.credential,
      }
    )
    .toList();

  return ret;
}