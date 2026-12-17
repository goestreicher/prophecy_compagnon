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

import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_mj/classes/session/clients/session_message_bus_local_client.dart';
import 'package:prophecy_compagnon_mj/classes/session/session_message_bus.dart';
import 'package:prophecy_compagnon_mj/ui/session/pc_review_dialog.dart';
import 'package:prophecy_compagnon_shared/classes/character/tendencies.dart';
import 'package:prophecy_compagnon_shared/classes/dice/evaluate_dice_throw.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_result.dart';
import 'package:prophecy_compagnon_shared/classes/entity/effect.dart';
import 'package:prophecy_compagnon_shared/classes/human_character.dart';
import 'package:prophecy_compagnon_shared/classes/player_character.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/action/dice_throw_request.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/action/start_pc_review.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/client_init.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/connection_status.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/join_request.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_effect.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_property_status.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';
import 'package:prophecy_compagnon_shared/ui/session/entity_dice_throw_dialog.dart';

class SessionConnectionWidget extends StatefulWidget {
  const SessionConnectionWidget({
    super.key,
    required this.client,
  });

  final SessionMessageBusLocalClient client;

  @override
  State<SessionConnectionWidget> createState() => _SessionConnectionWidgetState();
}

class _SessionConnectionWidgetState extends State<SessionConnectionWidget> {
  late StreamSubscription<SessionMessage> subscription;
  final Logger logger = Logger('SessionConnectionWidget');
  OverlayEntry? infoOverlay;

  @override
  void initState() {
    super.initState();
    subscription = widget.client.stream.stream.listen((SessionMessage m) => _onMessage(m));
  }

  @override
  void dispose() {
    subscription.cancel();

    super.dispose();
  }

  void dismissInfoOverlay() {
    infoOverlay?.remove();
    infoOverlay?.dispose();
    infoOverlay = null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        var box = context.findRenderObject()! as RenderBox;
        var pos = box.localToGlobal(Offset(0, 0));
        var overlayState = Overlay.of(context);

        infoOverlay = OverlayEntry(
          builder: (BuildContext context) {
            return Stack(
              children: [
                ModalBarrier(
                  dismissible: true,
                  onDismiss: () {
                    dismissInfoOverlay();
                  },
                ),
                Positioned(
                  top: pos.dy,
                  left: pos.dx,
                  child: _SessionStateInfoWidget(
                    client: widget.client,
                    onClose: dismissInfoOverlay,
                  ),
                ),
              ],
            );
          }
        );

        overlayState.insert(infoOverlay!);
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: _SessionConnectionIcon(client: widget.client),
      ),
    );
  }

  void _onMessage(SessionMessage m) {
    try {
      if(m is SessionJoinRequest) {
        _manageJoinRequest(m);
      }
      else if(m is SessionClientJoined) {
        var snack = SnackBar(
          content: Text('Joueur ${m.displayName} connecté'),
          behavior: SnackBarBehavior.floating,
        );
        ScaffoldMessenger.of(context).showSnackBar(snack);
      }
      else if(m is SessionClientDisconnected) {
        var snack = SnackBar(
          content: Text('Joueur ${m.displayName} déconnecté'),
          behavior: SnackBarBehavior.floating,
        );
        ScaffoldMessenger.of(context).showSnackBar(snack);
      }
      else if(m is SessionClientInit) {
        widget.client.publish(
          SessionClientInitResponse.fromRequest(
            request: m,
            session: GameSession.instance!,
          )
        );
      }
      else if (m is SessionStartPlayerCharacterReview) {
        _startPCReview(m);
      }
      else if (m is SessionActionDiceThrowRequestMessage) {
        _doDiceThrow(m);
      }
      else if (m is SessionEntitySetPropertyMessage) {
        _doEntitySetProperty(m);
      }
      else if (m is SessionEntityEffectMessage) {
        _doEntityEffect(m);
      }
    }
    on SessionMessageBusClientException catch(e) {
      if(context.mounted) {
        displayErrorDialog(
          context,
          'SessionMessageBusClient exception',
          e.message
        );
      }
    }
    catch(e) {
      logger.warning(
        "Dropped message ${m.runtimeType}: $e"
      );
    }
  }

  Future<void> _manageJoinRequest(SessionJoinRequest m) async {
    var accepted = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => SimpleDialog(
        title: const Text('Demande pour rejoindre cette session'),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: m.displayName,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: ' demande à rejoindre cette session',
                  ),
                ],
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(true);
            },
            child: const Text('Accepter'),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(false);
            },
            child: const Text('Refuser'),
          ),
        ],
      )
    );

    if(accepted == null || !accepted) {
      widget.client.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.rejected,
        )
      );
    }
    else {
      widget.client.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.accepted
        )
      );
    }
  }

  Future<void> _startPCReview(SessionStartPlayerCharacterReview m) async {
    if(widget.client.session == null) return;

    List<PlayerCharacter> characters;
    if(m.playerCharacterIds.isEmpty) {
      characters = widget.client.session!.table.players;
    }
    else {
      characters = widget.client.session!.table.players
        .where((PlayerCharacter pc) => m.playerCharacterIds.contains(pc.id))
        .toList();
    }

    var result = await showDialog<List<String>?>(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => PlayerCharacterReviewDialog(
        characters: characters,
        canUnselect: m.canUnselect,
      ),
    );

    if(result == null || result.isEmpty) {
      widget.client.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.cancelled,
        )
      );
      return;
    }

    widget.client.publish(
      SessionPlayerCharacterReviewResponse.fromRequest(
        request: m,
        selected: result
      )
    );
  }

  Future<void> _doDiceThrow(SessionActionDiceThrowRequestMessage m) async {
    if(widget.client.session == null) return;

    var entity = widget.client.session!.entity(m.entityId);
    if(entity == null) {
      widget.client.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.error,
          statusMessage: "Personnage non trouvé",
        )
      );
      return;
    }

    if(!m.request.base.canThrow(entity)) {
      widget.client.publish(
        SessionActionDiceThrowResponse.fromRequest(
          request: m,
          diceThrowRequest: m.request,
          diceThrowResult: DiceThrowResult(throwImpossible: true)
        )
      );
      return;
    }

    var result = await showDialog<List<EntityThrowBundle>>(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => EntityDiceThrowDialog(
        entities: [entity],
        request: m.request,
      )
    );

    if(result == null || result.isEmpty) {
      widget.client.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.cancelled,
        )
      );
      return;
    }

    widget.client.publish(
      SessionActionDiceThrowResponse.fromRequest(
        request: m,
        diceThrowRequest: result.first.request,
        diceThrowResult: result.first.result,
      )
    );
  }

  void _doEntitySetProperty(SessionEntitySetPropertyMessage m) {
    var entity = widget.client.session?.entity(m.entityId);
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
    var entity = widget.client.session?.entity(m.entityId);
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

class _SessionConnectionIcon extends StatelessWidget {
  const _SessionConnectionIcon({
    required this.client,
  });

  final SessionMessageBusLocalClient client;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: client.connected,
      builder: (BuildContext context, bool connected, Widget? child) =>
          Icon(
            connected
              ? Icons.cloud_done_outlined
              : Icons.cloud_off_outlined,
          )
    );
  }
}

class _SessionConnectionStatusHeader extends StatelessWidget {
  const _SessionConnectionStatusHeader({
    required this.client,
  });

  final SessionMessageBusLocalClient client;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Row(
      spacing: 8.0,
      children: [
        _SessionConnectionIcon(client: client),
        ValueListenableBuilder(
          valueListenable: client.connected,
          builder: (BuildContext context, bool connected, Widget? child) {
            return Text(
              connected
                ? 'Connecté'
                : 'Déconnecté',
              style: theme.textTheme.bodyLarge!.copyWith(
                fontWeight: FontWeight.bold,
              )
            );
          }
        ),
      ],
    );
  }
}

class _SessionStateInfoWidget extends StatefulWidget {
  const _SessionStateInfoWidget({
    required this.client,
    required this.onClose,
  });

  final SessionMessageBusLocalClient client;
  final void Function() onClose;

  @override
  State<_SessionStateInfoWidget> createState() => _SessionStateInfoWidgetState();
}

class _SessionStateInfoWidgetState extends State<_SessionStateInfoWidget> {
  @override
  Widget build(BuildContext context) {
    var connectedClients = widget.client.connectedClients();

    return GestureDetector(
      onTap: widget.onClose,
      child: Card(
        elevation: 4.0,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            spacing: 8.0,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SessionConnectionStatusHeader(client: widget.client),
              Text(
                '${connectedClients.length} clients connectés'
              ),
              for(var ci in connectedClients)
                _SessionClientInfoWidget(
                  clientInfo: ci,
                  onDisconnect: () {
                    setState(() {
                      widget.client.disconnectClient(ci.uuid);
                    });
                  }
                )
            ],
          )
        ),
      ),
    );
  }
}

class _SessionClientInfoWidget extends StatelessWidget {
  const _SessionClientInfoWidget({
    required this.clientInfo,
    required this.onDisconnect,
  });

  final SessionMessageBusConnectedClientInfo clientInfo;
  final void Function() onDisconnect;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.0,
      children: [
        Text(clientInfo.displayName),
        Tooltip(
          message: 'Déconnecter',
          child: GestureDetector(
            onTap: onDisconnect,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Icon(Icons.cancel_outlined),
            ),
          )
        )
      ],
    );
  }
}