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
import 'package:prophecy_compagnon_shared/classes/creature.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/non_player_character.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';

part 'get_entity_model.g.dart';

enum SessionEntityModelType {
  none,
  creature,
  npc,
}

@JsonSerializable()
class SessionGetEntityModel extends SessionMessage {
  SessionGetEntityModel({
    super.uuid,
    super.source,
    required this.modelSpecification,
  })
    : super(
        destination: SessionMessage.masterIdentifier,
        waitResponseTimeout: 5,
      );

  final String modelSpecification;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionGetEntityModelToJson(this);

  factory SessionGetEntityModel.fromJson(Map<String, dynamic> json) =>
      _$SessionGetEntityModelFromJson(json);
}

@JsonSerializable()
class SessionGetEntityModelResponse extends SessionMessageResponse {
  SessionGetEntityModelResponse({
    super.uuid,
    super.source,
    required super.destination,
    required super.ack,
    super.statusMessage,
    required this.type,
    this.model,
  })
    : super(status: SessionMessageResponseStatus.accepted);

  final SessionEntityModelType type;
  @JsonKey(includeFromJson: false, includeToJson: true)
    EntityBase? model;

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionGetEntityModelResponseToJson(this);

  factory SessionGetEntityModelResponse.fromJson(Map<String, dynamic> json) {
    var ret = _$SessionGetEntityModelResponseFromJson(json);
    
    if(json['model'] != null) {
      switch (ret.type) {
        case SessionEntityModelType.none:
          break;
        case SessionEntityModelType.creature:
          ret.model = Creature.fromJson(json['model']!);
        case SessionEntityModelType.npc:
          ret.model = NonPlayerCharacter.fromJson(json['model']!);
      }
    }

    return ret;
  }
}