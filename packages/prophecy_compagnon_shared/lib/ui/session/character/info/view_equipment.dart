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

import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/ui/entity/equipment/edit_armor_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/equipment/edit_clothes_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/equipment/edit_jewels_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/equipment/edit_weapons_widget.dart';

class SessionCharacterInfoViewEquipment extends StatelessWidget {
  const SessionCharacterInfoViewEquipment({
    super.key,
    required this.character,
  });

  final EntityBase character;

  @override
    Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0.0, 8.0, 12.0, 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8.0,
          children: [
            EntityEditWeaponsWidget(
              entity: character,
              showUnequipable: false,
              showStored: false,
              allowCreate: false,
              allowDelete: false,
            ),
            EntityEditArmorWidget(
              entity: character,
              showUnequipable: false,
              showStored: false,
              allowCreate: false,
              allowDelete: false,
            ),
            EntityEditClothesWidget(
              entity: character,
              showStored: false,
              allowCreate: false,
              allowDelete: false,
            ),
            EntityEditJewelsWidget(
              entity: character,
              showStored: false,
              allowCreate: false,
              allowDelete: false,
            ),
          ],
        ),
      ),
    );
    }
}