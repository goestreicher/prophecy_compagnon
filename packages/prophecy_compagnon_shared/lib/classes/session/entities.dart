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

import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/entity_instance.dart';

part 'entities.g.dart';

@JsonSerializable()
class SessionEntities with IterableMixin<EntityInstance>, ChangeNotifier {
  SessionEntities({
    List<EntityInstance>? entities,
  })
    : _entities = entities ?? <EntityInstance>[];

  @override
  Iterator<EntityInstance> get iterator => _entities.iterator;

  void add(EntityInstance entity) {
    _entities.add(entity);
    notifyListeners();
  }

  void addAll(Iterable<EntityInstance> entities) {
    _entities.addAll(entities);
    notifyListeners();
  }

  void removeById(String entityId) {
    _entities.removeWhere((EntityInstance i) => i.id == entityId);
    notifyListeners();
  }

  @JsonKey(name: 'entities')
    final List<EntityInstance> _entities;

  factory SessionEntities.fromJson(Map<String, dynamic> json) =>
      _$SessionEntitiesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$SessionEntitiesToJson(this);
}