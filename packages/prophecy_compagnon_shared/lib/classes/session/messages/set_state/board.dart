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
import 'package:prophecy_compagnon_shared/classes/session/board/item.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_set_state.dart';

part 'board.g.dart';

@JsonSerializable()
class SessionSetStateBoardPush extends SessionSetStateMessage {
  SessionSetStateBoardPush({
    super.uuid,
    required this.item,
    super.source,
  })
    : super(destination: SessionMessage.broadcast);

  final SessionBoardItem item;

  @override
  void apply(GameSession session) {
    session.board.insert(0, item);
  }

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionSetStateBoardPushToJson(this);

  factory SessionSetStateBoardPush.fromJson(Map<String, dynamic> json) =>
      _$SessionSetStateBoardPushFromJson(json);
}

@JsonSerializable()
class SessionSetStateBoardSelect extends SessionSetStateMessage {
  SessionSetStateBoardSelect({
    super.uuid,
    required this.index,
    super.source,
  })
    : super(destination: SessionMessage.broadcast);

  final int index;

  @override
  void apply(GameSession session) {
    session.board.selected = index;
  }

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionSetStateBoardSelectToJson(this);

  factory SessionSetStateBoardSelect.fromJson(Map<String, dynamic> json) =>
      _$SessionSetStateBoardSelectFromJson(json);
}

@JsonSerializable()
class SessionSetStateBoardRemove extends SessionSetStateMessage {
  SessionSetStateBoardRemove({
    super.uuid,
    required this.index,
    super.source,
  })
    : super(destination: SessionMessage.broadcast);

  final int index;

  @override
  void apply(GameSession session) {
    session.board.removeAt(index);
  }

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionSetStateBoardRemoveToJson(this);

  factory SessionSetStateBoardRemove.fromJson(Map<String, dynamic> json) =>
      _$SessionSetStateBoardRemoveFromJson(json);
}