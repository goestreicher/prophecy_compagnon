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
import 'package:prophecy_compagnon_shared/classes/entity_instance.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/management/get_entity_model.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_set_state.dart';

part 'entity_instance_created.g.dart';

@JsonSerializable()
class SessionEntityInstanceCreated extends SessionSetStateMessage {
  SessionEntityInstanceCreated({
    super.uuid,
    super.source,
    required this.entity,
  })
    : super(destination: SessionMessage.broadcast);

  final EntityInstance entity;

  @override
  Future<void> apply(GameSession session) async {
    var model = await EntityInstanceModelRetriever.instance.retrieveModel(
      entity.modelSpecification
    );
    if(model == null) {
      // The response is not used, as its .fromJson() method should have
      // created the model in the cache if it's been returned.
      await SessionMessageBusClient.instance!
        .publishAndWaitForResponse(
          SessionGetEntityModel(modelSpecification: entity.modelSpecification)
        );
    }

    await entity.loadModel();
    if(entity.model != null) {
      session.entities.add(entity);
    }
  }

  @override
  Map<String, dynamic> sessionMessageToJson() =>
      _$SessionEntityInstanceCreatedToJson(this);

  factory SessionEntityInstanceCreated.fromJson(Map<String, dynamic> json) =>
      _$SessionEntityInstanceCreatedFromJson(json);
}