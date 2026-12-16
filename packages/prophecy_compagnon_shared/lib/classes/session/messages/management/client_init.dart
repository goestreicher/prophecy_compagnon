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
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';

part 'client_init.g.dart';

@JsonSerializable()
class SessionClientInit extends SessionMessage {
  SessionClientInit({
    super.uuid,
    super.source,
  })
    : super(
        destination: SessionMessage.masterIdentifier,
        waitResponseTimeout: 10,
      );

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionClientInitToJson(this);

  factory SessionClientInit.fromJson(Map<String, dynamic> json) =>
      _$SessionClientInitFromJson(json);
}

@JsonSerializable()
class SessionClientInitResponse extends SessionMessageResponse {
  SessionClientInitResponse({
    super.uuid,
    super.source,
    required super.destination,
    required super.ack,
    super.statusMessage,
    required this.session,
  })
    : super(status: SessionMessageResponseStatus.accepted);

  SessionClientInitResponse.fromRequest({
    super.uuid,
    required super.request,
    super.source,
    super.statusMessage,
    required this.session,
  })
    : super.fromRequest(status: SessionMessageResponseStatus.accepted);

  @JsonKey(toJson: GameSession.toJsonFull)
    GameSession session;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionClientInitResponseToJson(this);

  factory SessionClientInitResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionClientInitResponseFromJson(json);
}