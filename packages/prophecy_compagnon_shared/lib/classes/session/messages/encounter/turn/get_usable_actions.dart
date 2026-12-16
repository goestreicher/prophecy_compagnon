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
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/session_encounter_turn.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';

part 'get_usable_actions.g.dart';

@JsonSerializable()
class SessionEncounterTurnGetUsableActions extends SessionEncounterTurnMessage {
  SessionEncounterTurnGetUsableActions({
    super.uuid,
    super.source,
    required super.destination,
    required this.entityId,
    this.excludedActionUuids = const <String>[],
  })
    : super(hasResponse: true, waitResponseTimeout: 5);

  final String entityId;
  final List<String> excludedActionUuids;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionEncounterTurnGetUsableActionsToJson(this);

  factory SessionEncounterTurnGetUsableActions.fromJson(Map<String, dynamic> json) =>
      _$SessionEncounterTurnGetUsableActionsFromJson(json);
}

@JsonSerializable()
class SessionEncounterTurnUsableActionEntry {
  SessionEncounterTurnUsableActionEntry({
    required this.entityId,
    required this.rank,
    required this.uuid,
  });

  final String entityId;
  final int rank;
  final String uuid;

  factory SessionEncounterTurnUsableActionEntry.fromJson(Map<String, dynamic> json) =>
      _$SessionEncounterTurnUsableActionEntryFromJson(json);

  Map<String, dynamic> toJson() =>
      _$SessionEncounterTurnUsableActionEntryToJson(this);
}

@JsonSerializable()
class SessionEncounterTurnGetUsableActionsResponse extends SessionMessageResponse {
  SessionEncounterTurnGetUsableActionsResponse({
    super.uuid,
    super.source,
    required super.destination,
    required super.ack,
    super.statusMessage,
    required this.actionUuids,
  })
    : super(status: SessionMessageResponseStatus.accepted);

  SessionEncounterTurnGetUsableActionsResponse.fromRequest({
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
      _$SessionEncounterTurnGetUsableActionsResponseToJson(this);

  factory SessionEncounterTurnGetUsableActionsResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionEncounterTurnGetUsableActionsResponseFromJson(json);
}