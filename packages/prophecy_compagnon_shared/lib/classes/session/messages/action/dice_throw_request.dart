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
import 'package:prophecy_compagnon_shared/classes/dice/throw_request.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_result.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';

part 'dice_throw_request.g.dart';

@JsonSerializable()
class SessionActionDiceThrowRequestMessage extends SessionActionMessage {
  SessionActionDiceThrowRequestMessage({
    super.uuid,
    super.source,
    required super.destination,
    required this.entityId,
    required this.request,
  })
    : super(waitResponseTimeout: 60);

  final String entityId;
  final DiceThrowRequest request;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionActionDiceThrowRequestMessageToJson(this);

  factory SessionActionDiceThrowRequestMessage.fromJson(Map<String, dynamic> json) =>
      _$SessionActionDiceThrowRequestMessageFromJson(json);
}

@JsonSerializable()
class SessionActionDiceThrowResponse extends SessionMessageResponse {
  SessionActionDiceThrowResponse({
    super.uuid,
    super.source,
    required super.destination,
    required super.ack,
    super.statusMessage,
    required this.diceThrowRequest,
    required this.diceThrowResult,
  })
    : super(status: SessionMessageResponseStatus.accepted);

  SessionActionDiceThrowResponse.fromRequest({
    super.uuid,
    required super.request,
    super.source,
    super.statusMessage,
    required this.diceThrowRequest,
    required this.diceThrowResult,
  })
    : super.fromRequest(status: SessionMessageResponseStatus.accepted);

  final DiceThrowRequest diceThrowRequest;
  final DiceThrowResult diceThrowResult;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionActionDiceThrowResponseToJson(this);

  factory SessionActionDiceThrowResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionActionDiceThrowResponseFromJson(json);
}