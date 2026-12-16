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
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';

part 'connection_status.g.dart';

@JsonSerializable()
class SessionClientJoined extends SessionMessage {
  SessionClientJoined({
    super.uuid,
    required super.destination,
    required this.clientUuid,
    required this.displayName,
  })
    : super(
        source: SessionMessage.busIdentifier,
        hasResponse: false,
      );

  final String clientUuid;
  final String displayName;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionClientJoinedToJson(this);

  factory SessionClientJoined.fromJson(Map<String, dynamic> json) =>
      _$SessionClientJoinedFromJson(json);
}

@JsonSerializable()
class SessionClientDisconnected extends SessionMessage {
  SessionClientDisconnected({
    super.uuid,
    required super.destination,
    required this.clientUuid,
    required this.displayName,
  })
    : super(
        source: SessionMessage.busIdentifier,
        hasResponse: false,
      );

  final String clientUuid;
  final String displayName;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionClientDisconnectedToJson(this);

  factory SessionClientDisconnected.fromJson(Map<String, dynamic> json) =>
      _$SessionClientDisconnectedFromJson(json);
}