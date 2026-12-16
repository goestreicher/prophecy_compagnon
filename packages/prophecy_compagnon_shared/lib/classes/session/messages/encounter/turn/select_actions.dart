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

import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action_type.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/session_encounter_turn.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';

part 'select_actions.g.dart';

@JsonSerializable()
class SessionEncounterTurnSelectActions extends SessionEncounterTurnMessage {
  SessionEncounterTurnSelectActions({
    super.uuid,
    super.source,
    required super.destination,
    required this.description,
    required this.entityId,
    this.excludedActionUuids = const <String>[],
    this.multiselect = false,
    this.selectRange = false,
    this.allowEmptySelection = false,
    this.usableOnly = true,
    this.showWeakHandAction = true,
    this.usage,
  })
    : super(hasResponse: true, waitResponseTimeout: 60);

  final String description;
  final String entityId;
  final List<String> excludedActionUuids;
  final bool multiselect;
  final bool selectRange;
  final bool allowEmptySelection;
  final bool usableOnly;
  final bool showWeakHandAction;
  final CombatActionType? usage;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionEncounterTurnSelectActionsToJson(this);

  factory SessionEncounterTurnSelectActions.fromJson(Map<String, dynamic> json) =>
      _$SessionEncounterTurnSelectActionsFromJson(json);
}

@JsonSerializable()
class SessionEncounterTurnSelectActionsResponse extends SessionMessageResponse {
  SessionEncounterTurnSelectActionsResponse({
    super.uuid,
    super.source,
    required super.destination,
    required super.ack,
    super.statusMessage,
    required this.actionUuids,
  })
    : super(status: SessionMessageResponseStatus.accepted);

  SessionEncounterTurnSelectActionsResponse.fromRequest({
    super.uuid,
    required super.request,
    super.source,
    super.statusMessage,
    required this.actionUuids,
  })
    : super.fromRequest(status: SessionMessageResponseStatus.accepted);

  final List<String> actionUuids;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionEncounterTurnSelectActionsResponseToJson(this);

  factory SessionEncounterTurnSelectActionsResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionEncounterTurnSelectActionsResponseFromJson(json);
}