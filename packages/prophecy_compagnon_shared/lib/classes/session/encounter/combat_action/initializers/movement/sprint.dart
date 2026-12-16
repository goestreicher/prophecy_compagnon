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

import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/dice/evaluate_dice_throw.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_entity_base/skill.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_request.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_result.dart';
import 'package:prophecy_compagnon_shared/classes/entity/abilities.dart';
import 'package:prophecy_compagnon_shared/classes/entity/attributes.dart';
import 'package:prophecy_compagnon_shared/classes/entity/combat_status.dart';
import 'package:prophecy_compagnon_shared/classes/entity/effect.dart';
import 'package:prophecy_compagnon_shared/classes/entity/effects/combat_status.dart';
import 'package:prophecy_compagnon_shared/classes/entity/skill.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/dice_throw_history_entry.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/descriptions/movement.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/implementations/effect.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/implementations/movement.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/initializers/action_initializer.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action_type.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/entity_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/action/dice_throw_request.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/assign_combat_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/get_usable_actions.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/set_combat_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/map/get_movement_path.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_effect.dart';

class ActionInitializerMovementSprint extends ActionInitializer {
  ActionInitializerMovementSprint();

  @override
  String get name => CombatActionMovementType.sprint.title;

  @override
  IconData get icon => CombatActionMovementType.sprint.icon;

  @override
  Future<void> plan(BuildContext context, SessionEncounterEntityAction action) async {
    await guardPlan(context, action, _doPlan);
  }

  Future<void> _doPlan(BuildContext context, SessionEncounterEntityAction action) async {
    var messageBus = SessionMessageBusClient.instance;
    if(messageBus == null) {
      throw(
        SessionMessageBusClientException(
          "Aucune instance du bus de message n'a été trouvée, impossible de planifier l'action",
        )
      );
    }

    var assignedActions = <SessionEncounterEntityAction>[];
    double distanceMultiplier;

    if(action.stage == SessionEncounterEntityActionStage.none) {
      var controllingClient = messageBus.clientControlling(action.entity.id);

      // TODO: request the difficulty from master
      var difficulty = 15;
      var request = DiceThrowRequest(
        type: DiceThrowRequestType.simple,
        context: DiceThrowRequestContext.none,
        difficulty: difficulty,
        base: DiceThrowEntityBaseSkill(
          attribute: Attribute.physique,
          ability: Ability.force,
          skill: Skill.athletisme,
        )
      );

      var diceThrowResponse = await messageBus.publishAndWaitForResponse(
        SessionActionDiceThrowRequestMessage(
          destination: controllingClient,
          entityId: action.entity.id,
          request: request,
        )
      );

      if(diceThrowResponse.status != SessionMessageResponseStatus.accepted) {
        throw(
          ActionInitializerException(
            title: "Demande de jet de dé non acceptée",
            message:
              "La demande de jet de dé n'a pas été acceptée (statut "
              "${diceThrowResponse.status}), impossible de planifier l'action"
          )
        );
      }

      if(diceThrowResponse is! SessionActionDiceThrowResponse) {
        throw(
          ActionInitializerException(
            title: "Réponse au jet invalide",
            message:
              "La réponse au jet n'est pas au format attendu "
              "(${diceThrowResponse.runtimeType} au lieu de EntityThrowBundle, "
              "impossible de planifier l'action"
          )
        );
      }

      var bundle = EntityThrowBundle(
          entity: action.entity,
          request: diceThrowResponse.diceThrowRequest,
          result: diceThrowResponse.diceThrowResult
      );

      // TODO: manage duration
      var evaluation = evaluateDiceThrow(bundle);

      GameSession.instance!.diceThrowHistory.add(
        DiceThrowHistoryEntry(
          actor: bundle.entity,
          request: bundle.request,
          evaluation: evaluation,
        )
      );

      if(evaluation.criticalType == DiceThrowResultType.criticalFail) {
        var setResponse = await messageBus.publishAndWaitForResponse(
          SessionEncounterTurnSetCombatActionMessage(
            destination: SessionMessage.masterIdentifier,
            actionUuid: action.uuid,
            combatAction: CombatActionEffect(
              entityId: action.entity.id,
              rank: action.rank,
              effects: [
                SessionEntityAddEffectMessage(
                  broadcastIncludesSelf: true,
                  entityId: action.entity.id,
                  effect: EntityEffectCombatStatus(
                    name: 'Au sol',
                    trigger: EntityEffectTrigger.once,
                    status: EntityCombatStatusFlag.onGround,
                  ),
                ),
              ]
            )
          )
        );

        if(setResponse.status != SessionMessageResponseStatus.accepted) {
          throw(
            ActionInitializerException(
              title: "Affectation de l'action non acceptée",
              message:
                "La demande d'affectation de l'action n'a pas été acceptée (statut "
                "${setResponse.status}), impossible de planifier l'action"
            )
          );
        }

        return;
      }
      else if(evaluation.resultType == DiceThrowResultType.fail) {
        distanceMultiplier = 3.0;
      }
      else {
        distanceMultiplier = 5.0;
      }

      var usableActionsResponse = await messageBus.publishAndWaitForResponse(
        SessionEncounterTurnGetUsableActions(
          destination: SessionMessage.masterIdentifier,
          entityId: action.entity.id,
          excludedActionUuids: [action.uuid],
        )
      );

      if(usableActionsResponse.status != SessionMessageResponseStatus.accepted) {
        throw(
          ActionInitializerException(
            title: "Demande d'actions utilisables non acceptée",
            message:
              "La demande d'actions utilisables n'a pas été acceptée (statut "
              "${usableActionsResponse.status}), impossible de planifier l'action"
          )
        );
      }

      if(usableActionsResponse is! SessionEncounterTurnGetUsableActionsResponse) {
        throw(
          ActionInitializerException(
            title: "Actions utilisable invalides",
            message:
              "La réponse à la demande d'actions utilisables est invalide ("
              "${usableActionsResponse.runtimeType}), impossible de "
              "planifier l'action"
          )
        );
      }

      var actions = GameSession
        .instance!
        .encounter
        .value!
        .currentTurn!
        .filteredActions(
          (SessionEncounterEntityAction a) =>
              usableActionsResponse.actionUuids.contains(a.uuid)
              && a.canBeUsedFor(CombatActionType.movement)
        );

      for(var a in actions) {
        var assignResponse = await messageBus.publishAndWaitForResponse(
          SessionEncounterTurnAssignCombatActionMessage(
            destination: SessionMessage.masterIdentifier,
            actionUuid: a.uuid,
            combatAction: CombatActionAssignedMovement(
              entityId: a.entity.id,
              rank: a.rank,
              movementType: CombatActionMovementType.run,
              distanceMultiplier: distanceMultiplier,
            ),
          )
        );

        if(assignResponse.status != SessionMessageResponseStatus.accepted) {
          for(var aa in assignedActions) {
            messageBus.publish(
              SessionEncounterTurnUnassignCombatActionMessage(
                destination: SessionMessage.masterIdentifier,
                actionUuid: aa.uuid,
              )
            );
          }

          throw(
            ActionInitializerException(
              title: "Demande d'assignation d'action non acceptée",
              message:
                "La demande d'assignation pour l'action de rang ${a.rank} n'a "
                "pas été acceptée (statut ${assignResponse.status}), "
                "impossible de planifier l'action"
            )
          );
        }

        assignedActions.add(a);
      }
    }
    else {
      distanceMultiplier = (action.combatAction! as CombatActionMovement).distanceMultiplier;
    }

    var controllingClient = messageBus.clientControlling(action.entity.id);

    var pathResponse = await messageBus.publishAndWaitForResponse(
      SessionMapGetMovementPath(
        destination: controllingClient,
        entityId: action.entity.id,
        distanceMultiplier: distanceMultiplier,
        waitResponseTimeout: 60,
      ),
    );

    var (cancelAction, cancelReason) = mustCancelAction(pathResponse);

    if(cancelAction) {
      messageBus.publish(
        SessionMapCancelGetMovementPath(
          destination: SessionMessage.masterIdentifier,
          entityId: action.entity.id,
          cancelReason: cancelReason,
        )
      );

      for(var a in assignedActions) {
        messageBus.publish(
          SessionEncounterTurnUnassignCombatActionMessage(
            destination: SessionMessage.masterIdentifier,
            actionUuid: a.uuid,
          )
        );
      }

      return;
    }

    if(pathResponse is! SessionMapGetMovementPathResponse) {
      for(var a in assignedActions) {
        messageBus.publish(
          SessionEncounterTurnUnassignCombatActionMessage(
            destination: SessionMessage.masterIdentifier,
            actionUuid: a.uuid,
          )
        );
      }

      throw(
        ActionInitializerException(
          title: "Déplacement invalide retourné",
          message:
            "Un chemin invalide ou vide a été retourné, "
            "impossible de planifier l'action"
        )
      );
    }

    var setResponse = await messageBus.publishAndWaitForResponse(
      SessionEncounterTurnSetCombatActionMessage(
        destination: SessionMessage.masterIdentifier,
        actionUuid: action.uuid,
        combatAction: CombatActionMovement(
          movementType: CombatActionMovementType.run,
          distanceMultiplier: distanceMultiplier,
          rank: action.rank,
          mapId: pathResponse.mapId,
          entityId: action.entity.id,
          path: pathResponse.path,
        )
      )
    );

    if(setResponse.status != SessionMessageResponseStatus.accepted) {
      for(var a in assignedActions) {
        messageBus.publish(
          SessionEncounterTurnUnassignCombatActionMessage(
            destination: SessionMessage.masterIdentifier,
            actionUuid: a.uuid,
          )
        );
      }

      throw(
        ActionInitializerException(
          title: "Affectation de l'action non acceptée",
          message:
            "La demande d'affectation de l'action n'a pas été acceptée (statut "
            "${setResponse.status}), impossible de planifier l'action"
        )
      );
    }
  }
}