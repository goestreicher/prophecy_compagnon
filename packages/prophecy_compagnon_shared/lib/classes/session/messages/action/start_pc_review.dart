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
import 'package:prophecy_compagnon_shared/classes/session/messages/session_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';

part 'start_pc_review.g.dart';

@JsonSerializable()
class SessionStartPlayerCharacterReview extends SessionActionMessage {
  SessionStartPlayerCharacterReview({
    super.uuid,
    super.source,
    required super.destination,
    List<String>? playerCharacterIds,
    this.canUnselect = true,
  })
    : playerCharacterIds = playerCharacterIds ?? <String>[];

  final List<String> playerCharacterIds;
  final bool canUnselect;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionStartPlayerCharacterReviewToJson(this);

  factory SessionStartPlayerCharacterReview.fromJson(Map<String, dynamic> json) =>
      _$SessionStartPlayerCharacterReviewFromJson(json);
}

@JsonSerializable()
class SessionPlayerCharacterReviewResponse extends SessionMessageResponse {
  SessionPlayerCharacterReviewResponse({
    super.uuid,
    super.source,
    required super.destination,
    required super.ack,
    super.statusMessage,
    required this.selected,
  })
    : super(status: SessionMessageResponseStatus.accepted);

  SessionPlayerCharacterReviewResponse.fromRequest({
    super.uuid,
    required super.request,
    super.source,
    super.statusMessage,
    required this.selected,
  })
    : super.fromRequest(status: SessionMessageResponseStatus.accepted);

  final List<String> selected;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionPlayerCharacterReviewResponseToJson(this);

  factory SessionPlayerCharacterReviewResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionPlayerCharacterReviewResponseFromJson(json);
}