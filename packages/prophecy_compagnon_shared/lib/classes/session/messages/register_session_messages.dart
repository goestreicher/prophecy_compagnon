// GENERATED CODE - DO NOT EDIT

import "package:prophecy_compagnon_shared/classes/session/messages/session_message.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/action/dice_throw_request.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/action/start_pc_review.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/action_planning.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/assign_combat_action.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/delay_action.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/get_usable_actions.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/mark_action_executed.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/select_actions.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/set_action_rank.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/set_combat_action.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/management/client_init.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/management/connection_status.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/management/get_entity_model.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/management/join_request.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/management/request_master.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/map/get_movement_path.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/map/select_target.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/set_state/board.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/set_state/entity_instance_created.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/set_state/entity_instance_deleted.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/set_state/ticker.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/status/entity_effect.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_deploy.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_remove.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_visibility.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/status/entity_position_status.dart";
import "package:prophecy_compagnon_shared/classes/session/messages/status/entity_property_status.dart";

void registerSessionMessages() {
  SessionMessage.registerSessionMessageJsonFactory(
    "SessionActionDiceThrowRequestMessage",
    (Map<String, dynamic> json) => SessionActionDiceThrowRequestMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionActionDiceThrowResponse",
    (Map<String, dynamic> json) => SessionActionDiceThrowResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionStartPlayerCharacterReview",
    (Map<String, dynamic> json) => SessionStartPlayerCharacterReview.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionPlayerCharacterReviewResponse",
    (Map<String, dynamic> json) => SessionPlayerCharacterReviewResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnActionPlanningStart",
    (Map<String, dynamic> json) => SessionEncounterTurnActionPlanningStart.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnActionPlanningEnd",
    (Map<String, dynamic> json) => SessionEncounterTurnActionPlanningEnd.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnAssignCombatActionMessage",
    (Map<String, dynamic> json) => SessionEncounterTurnAssignCombatActionMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnUnassignCombatActionMessage",
    (Map<String, dynamic> json) => SessionEncounterTurnUnassignCombatActionMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnDelayActionMessage",
    (Map<String, dynamic> json) => SessionEncounterTurnDelayActionMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnGetUsableActions",
    (Map<String, dynamic> json) => SessionEncounterTurnGetUsableActions.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnGetUsableActionsResponse",
    (Map<String, dynamic> json) => SessionEncounterTurnGetUsableActionsResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnMarkActionExecuted",
    (Map<String, dynamic> json) => SessionEncounterTurnMarkActionExecuted.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnSelectActions",
    (Map<String, dynamic> json) => SessionEncounterTurnSelectActions.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnSelectActionsResponse",
    (Map<String, dynamic> json) => SessionEncounterTurnSelectActionsResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnSetActionRankMessage",
    (Map<String, dynamic> json) => SessionEncounterTurnSetActionRankMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEncounterTurnSetCombatActionMessage",
    (Map<String, dynamic> json) => SessionEncounterTurnSetCombatActionMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionClientInit",
    (Map<String, dynamic> json) => SessionClientInit.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionClientInitResponse",
    (Map<String, dynamic> json) => SessionClientInitResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionClientJoined",
    (Map<String, dynamic> json) => SessionClientJoined.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionClientDisconnected",
    (Map<String, dynamic> json) => SessionClientDisconnected.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionGetEntityModel",
    (Map<String, dynamic> json) => SessionGetEntityModel.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionGetEntityModelResponse",
    (Map<String, dynamic> json) => SessionGetEntityModelResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionJoinRequest",
    (Map<String, dynamic> json) => SessionJoinRequest.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionRequestMaster",
    (Map<String, dynamic> json) => SessionRequestMaster.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionMapGetMovementPath",
    (Map<String, dynamic> json) => SessionMapGetMovementPath.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionMapCancelGetMovementPath",
    (Map<String, dynamic> json) => SessionMapCancelGetMovementPath.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionMapGetMovementPathResponse",
    (Map<String, dynamic> json) => SessionMapGetMovementPathResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionMapSelectTarget",
    (Map<String, dynamic> json) => SessionMapSelectTarget.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionMapCancelSelectTarget",
    (Map<String, dynamic> json) => SessionMapCancelSelectTarget.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionMapSelectTargetResponse",
    (Map<String, dynamic> json) => SessionMapSelectTargetResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionMessageResponse",
    (Map<String, dynamic> json) => SessionMessageResponse.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionSetStateBoardPush",
    (Map<String, dynamic> json) => SessionSetStateBoardPush.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionSetStateBoardSelect",
    (Map<String, dynamic> json) => SessionSetStateBoardSelect.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionSetStateBoardRemove",
    (Map<String, dynamic> json) => SessionSetStateBoardRemove.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntityInstanceCreated",
    (Map<String, dynamic> json) => SessionEntityInstanceCreated.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntityInstanceDeleted",
    (Map<String, dynamic> json) => SessionEntityInstanceDeleted.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionTickerEventMessage",
    (Map<String, dynamic> json) => SessionTickerEventMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntityAddEffectMessage",
    (Map<String, dynamic> json) => SessionEntityAddEffectMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntityUnapplyEffectMessage",
    (Map<String, dynamic> json) => SessionEntityUnapplyEffectMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntityMapDeployMessage",
    (Map<String, dynamic> json) => SessionEntityMapDeployMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntityMapRemoveMessage",
    (Map<String, dynamic> json) => SessionEntityMapRemoveMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntityMapSetVisibility",
    (Map<String, dynamic> json) => SessionEntityMapSetVisibility.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntityPositionStatusMessage",
    (Map<String, dynamic> json) => SessionEntityPositionStatusMessage.fromJson(json),
  );

  SessionMessage.registerSessionMessageJsonFactory(
    "SessionEntitySetPropertyMessage",
    (Map<String, dynamic> json) => SessionEntitySetPropertyMessage.fromJson(json),
  );

}
