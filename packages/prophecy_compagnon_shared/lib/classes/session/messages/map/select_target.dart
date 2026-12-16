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
import 'package:prophecy_compagnon_shared/classes/session/messages/map/session_action_map.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';

part 'select_target.g.dart';

@JsonSerializable()
class SessionMapSelectTarget extends SessionActionMapMessage {
  SessionMapSelectTarget({
    super.uuid,
    super.source,
    required super.destination,
    super.waitResponseTimeout,
    required this.entityId,
    required this.distance,
  });

  final String entityId;
  final double distance;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionMapSelectTargetToJson(this);

  factory SessionMapSelectTarget.fromJson(Map<String, dynamic> json) =>
      _$SessionMapSelectTargetFromJson(json);
}

@JsonSerializable()
class SessionMapCancelSelectTarget extends SessionActionMapMessage {
  SessionMapCancelSelectTarget({
    super.uuid,
    super.source,
    required super.destination,
    required this.entityId,
    this.cancelReason,
  })
    : super(hasResponse: false);

  final String entityId;
  final String? cancelReason;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionMapCancelSelectTargetToJson(this);

  factory SessionMapCancelSelectTarget.fromJson(Map<String, dynamic> json) =>
      _$SessionMapCancelSelectTargetFromJson(json);
}

@JsonSerializable()
class SessionMapSelectTargetResponse extends SessionMessageResponse {
  SessionMapSelectTargetResponse({
    super.uuid,
    super.source,
    required super.destination,
    required super.ack,
    super.statusMessage,
    required this.entityId,
    required this.distance,
  })
    : super(status: SessionMessageResponseStatus.accepted);

  SessionMapSelectTargetResponse.fromRequest({
    super.uuid,
    required super.request,
    super.source,
    super.statusMessage,
    required this.entityId,
    required this.distance,
  })
    : super.fromRequest(status: SessionMessageResponseStatus.accepted);

  final String entityId;
  final double distance;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionMapSelectTargetResponseToJson(this);

  factory SessionMapSelectTargetResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionMapSelectTargetResponseFromJson(json);
}