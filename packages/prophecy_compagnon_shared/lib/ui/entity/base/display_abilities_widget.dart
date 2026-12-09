/*
 * Copyright (C) 2025-2026 Grégory Oestreicher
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

import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/ui/entity/base/attribute_display_widget.dart';
import 'package:prophecy_compagnon_shared/ui/widget_group_container.dart';

class EntityDisplayAbilitiesWidget extends StatelessWidget {
  const EntityDisplayAbilitiesWidget({
    super.key,
    required this.entity,
    this.withBorder = true,
    this.expand = true,
  });

  final EntityBase entity;
  final bool withBorder;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    Widget colOne = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8.0,
      children: [
        AttributeDisplayWidget(name: 'FOR', value: entity.abilities.force),
        AttributeDisplayWidget(name: 'INT', value: entity.abilities.intelligence),
        AttributeDisplayWidget(name: 'COO', value: entity.abilities.coordination),
        AttributeDisplayWidget(name: 'PRÉ', value: entity.abilities.presence),
      ],
    );
    if(expand) {
      colOne = Expanded(child: colOne);
    }

    Widget colTwo = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8.0,
      children: [
        AttributeDisplayWidget(name: 'RÉS', value: entity.abilities.resistance),
        AttributeDisplayWidget(name: 'VOL', value: entity.abilities.volonte),
        AttributeDisplayWidget(name: 'PER', value: entity.abilities.perception),
        AttributeDisplayWidget(name: 'EMP', value: entity.abilities.empathie),
      ],
    );
    if(expand) {
      colTwo = Expanded(child: colTwo);
    }

    Widget ret = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      spacing: 12.0,
      children: [
        colOne,
        colTwo,
      ],
    );

    if(withBorder) {
      ret = WidgetGroupContainer(child: ret);
    }

    return ret;
  }
}