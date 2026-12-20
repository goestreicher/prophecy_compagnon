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
import 'package:prophecy_compagnon_shared/classes/creature.dart';
import 'package:prophecy_compagnon_shared/classes/entity/attributes.dart';
import 'package:prophecy_compagnon_shared/classes/entity/skill_family.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/armor.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/shield.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/weapon.dart';
import 'package:prophecy_compagnon_shared/classes/magic.dart';
import 'package:prophecy_compagnon_shared/ui/creature/base/display_general_widget.dart';
import 'package:prophecy_compagnon_shared/ui/creature/base/display_natural_weapons_widget.dart';
import 'package:prophecy_compagnon_shared/ui/creature/base/display_secondary_attributes_widget.dart';
import 'package:prophecy_compagnon_shared/ui/creature/base/display_special_capabilities_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/base/display_abilities_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/base/display_attributes_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/base/display_injuries_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/base/display_skill_group_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/base/draconic_favors_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/equipment/display_armor_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/equipment/display_weapons_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/magic/display_magic_skills_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/magic/display_magic_spells_widget.dart';
import 'package:prophecy_compagnon_shared/ui/entity/magic/display_magic_spheres_widget.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';
import 'package:prophecy_compagnon_shared/ui/full_page_loading.dart';
import 'package:prophecy_compagnon_shared/ui/markdown_display_widget.dart';
import 'package:prophecy_compagnon_shared/ui/widget_group_container.dart';

class CreatureDisplayWidget extends StatefulWidget {
  const CreatureDisplayWidget({
    super.key,
    required this.id,
  });

  final String id;

  @override
  State<CreatureDisplayWidget> createState() => _CreatureDisplayWidgetState();
}

class _CreatureDisplayWidgetState extends State<CreatureDisplayWidget> {
  late Future<Creature?> creatureFuture;
  
  @override
  void initState() {
    super.initState();
    creatureFuture = Creature.get(widget.id);
  }

  @override
  void didUpdateWidget(CreatureDisplayWidget old) {
    super.didUpdateWidget(old);
    creatureFuture = Creature.get(widget.id);
  }
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: creatureFuture,
      builder: (BuildContext context, AsyncSnapshot<Creature?> snapshot) {
        if(snapshot.connectionState == ConnectionState.waiting) {
          return FullPageLoadingWidget();
        }

        if(snapshot.hasError) {
          return FullPageErrorWidget(message: snapshot.error!.toString(), canPop: false);
        }

        if(!snapshot.hasData || snapshot.data == null) {
          return FullPageErrorWidget(message: 'Créature non trouvée', canPop: false);
        }

        Creature creature = snapshot.data!;
        var theme = Theme.of(context);
        const skillGroupWidth = 280.0;

        var hasPhysicalSkills = SkillFamily.values.any(
            (SkillFamily f) => (f.defaultAttribute == Attribute.physique && creature.skills.forFamily(f).isNotEmpty)
        );
        var hasManualSkills = SkillFamily.values.any(
            (SkillFamily f) => (f.defaultAttribute == Attribute.manuel && creature.skills.forFamily(f).isNotEmpty)
        );
        var hasMentalSkills = SkillFamily.values.any(
            (SkillFamily f) => (f.defaultAttribute == Attribute.mental && creature.skills.forFamily(f).isNotEmpty)
        );
        var hasSocialSkills = SkillFamily.values.any(
            (SkillFamily f) => (f.defaultAttribute == Attribute.social && creature.skills.forFamily(f).isNotEmpty)
        );

        var isMagicUser = MagicSkill.values.any(
            (MagicSkill s) => creature.magic.skills.get(s) > 0
          );

        var hasWeapon = false;
        var hasArmor = false;
        for(var eq in creature.equipment) {
          if(eq is Weapon || eq is Shield) hasWeapon = true;
          if(eq is Armor) hasArmor = true;
        }

        return Column(
          spacing: 16.0,
          children: [
            Row(
              children: [
                Text(
                  creature.name,
                  style: theme.textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.fade,
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16.0,
              children: [
                if(creature.image != null && creature.image?.data != null)
                  SizedBox(
                    width: 250,
                    child: WidgetGroupContainer(
                      child: Image.memory(
                        creature.image!.data,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                Expanded(
                  child: WidgetGroupContainer(
                    child: Align(
                        alignment: AlignmentGeometry.topLeft,
                        child: MarkdownDisplayWidget(
                            data: creature.description.isNotEmpty
                                ? creature.description
                                : 'Pas de description'
                        )
                    ),
                  ),
                ),
              ],
            ),
            Material(
              child: ExpansionTile(
                title: const Text('Général'),
                controlAffinity: ListTileControlAffinity.leading,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16.0,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12.0,
                          children: [
                            CreatureDisplayGeneralWidget(
                              creature: creature,
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 16.0,
                              children: [
                                Expanded(
                                  child: CreatureDisplaySecondaryAttributes(
                                    creature: creature
                                  ),
                                ),
                                EntityDisplayInjuriesWidget(
                                  entityId: creature.id,
                                  injuries: creature.injuries.manager,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 200,
                        child: EntityDisplayAbilitiesWidget(
                          entity: creature
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: EntityDisplayAttributesWidget(
                          entity: creature
                        ),
                      ),
                    ],
                  ),
                  if(creature.naturalWeapons.isNotEmpty || creature.specialCapabilities.isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16.0,
                      children: [
                        if(creature.naturalWeapons.isNotEmpty)
                          Expanded(
                            child: CreatureDisplayNaturalWeaponsWidget(
                              creature: creature,
                            ),
                          ),
                        if(creature.specialCapabilities.isNotEmpty)
                          Expanded(
                            child: CreatureDisplaySpecialCapabilities(
                              creature: creature,
                            ),
                          ),
                      ],
                    ),
                  if(creature.favors.isNotEmpty)
                    EntityDisplayDraconicFavorsWidget(
                      entity: creature,
                    ),
                  if(hasWeapon || hasArmor)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16.0,
                      children: [
                        if(hasWeapon)
                          Expanded(child: DisplayWeaponsWidget(entity: creature)),
                        if(hasArmor)
                          Expanded(child: DisplayArmorWidget(entity: creature)),
                      ],
                    ),
                ],
              ),
            ),
            Material(
              child: ExpansionTile(
                title: const Text('Compétences'),
                controlAffinity: ListTileControlAffinity.leading,
                children: [
                  Wrap(
                    spacing: 12.0,
                    children: [
                      if(hasPhysicalSkills)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: skillGroupWidth,
                          ),
                          child: EntityDisplaySkillGroupWidget(
                            entity: creature,
                            attribute: Attribute.physique,
                          ),
                        ),
                      if(hasManualSkills)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: skillGroupWidth,
                          ),
                          child: EntityDisplaySkillGroupWidget(
                            entity: creature,
                            attribute: Attribute.manuel,
                          ),
                        ),
                      if(hasMentalSkills)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: skillGroupWidth,
                          ),
                          child: EntityDisplaySkillGroupWidget(
                            entity: creature,
                            attribute: Attribute.mental,
                          ),
                        ),
                      if(hasSocialSkills)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: skillGroupWidth,
                          ),
                          child: EntityDisplaySkillGroupWidget(
                            entity: creature,
                            attribute: Attribute.social,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if(isMagicUser)
              Material(
                child: ExpansionTile(
                  title: const Text('Magie'),
                  controlAffinity: ListTileControlAffinity.leading,
                  children: [
                    Column(
                      spacing: 12.0,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 16.0,
                          children: [
                            ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: 160,
                                ),
                                child: EntityDisplayMagicSkillsWidget(entity: creature)
                            ),
                            Expanded(
                                child: EntityDisplayMagicSpheresWidget(entity: creature)
                            ),
                          ],
                        ),
                        EntityDisplayMagicSpellsWidget(entity: creature)
                      ],
                    ),
                  ],
                ),
              ),
          ],
        );
      }
    );
  }
}