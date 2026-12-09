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
import 'package:prophecy_compagnon_shared/classes/human_character.dart';
import 'package:prophecy_compagnon_shared/ui/character/base/display_secondary_attributes_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/base/display_abilities_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/base/display_attributes_widget.dart';
import 'package:prophecy_compagnon_shared/ui/widget_group_container.dart';

class SessionCharacterInfoViewAttributes extends StatelessWidget {
  const SessionCharacterInfoViewAttributes({
    super.key,
    required this.character,
  });

  final EntityBase character;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return WidgetGroupContainer(
      title: Text('Attributs'),
      titleBackgroundColor: theme.colorScheme.surfaceContainerLow,
      borderColor: theme.colorScheme.surfaceContainerHighest,
      child: Wrap(
        spacing: 32.0,
        runSpacing: 16.0,
        children: [
          EntityDisplayAbilitiesWidget(
            entity: character,
            withBorder: false,
            expand: false,
          ),
          EntityDisplayAttributesWidget(
            entity: character,
            withBorder: false,
            expand: false,
          ),
          if(character is HumanCharacter)
            CharacterDisplaySecondaryAttributesWidget(
              character: character as HumanCharacter,
              withBorder: false,
              expand: false,
            ),
        ],
      ),
    );
  }
}