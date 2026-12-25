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
import 'package:prophecy_compagnon_shared/classes/character/advantages.dart';
import 'package:prophecy_compagnon_shared/classes/dice/evaluate_dice_throw.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_entity_base/skill.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_request.dart';
import 'package:prophecy_compagnon_shared/classes/entity/abilities.dart';
import 'package:prophecy_compagnon_shared/classes/entity/attributes.dart';
import 'package:prophecy_compagnon_shared/classes/entity/injury.dart';
import 'package:prophecy_compagnon_shared/classes/entity/skill.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/human_character.dart';
import 'package:prophecy_compagnon_shared/classes/session/dice_throw_history_entry.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/ui/custom_icons.dart';
import 'package:prophecy_compagnon_shared/ui/entity/pill_widget.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';
import 'package:prophecy_compagnon_shared/ui/session/character/menus/skill_throw_common.dart';
import 'package:prophecy_compagnon_shared/ui/session/entity_dice_throw_dialog.dart';

class _HealingSkillProperties {
  const _HealingSkillProperties({
    required this.skill,
    required this.associatedHealingMethod,
    required this.baseDifficulties,
    required this.baseHealingDays,
    required this.healingDaysReduction,
  });

  final Skill skill;
  final InjuryHealingMethod associatedHealingMethod;
  final Map<Injury, int> baseDifficulties;
  final Map<Injury, int> baseHealingDays;
  final Map<Injury, double> healingDaysReduction;
}

const _healingSkills = <_HealingSkillProperties>[
  _HealingSkillProperties(
    skill: Skill.premiersSoins,
    associatedHealingMethod: InjuryHealingMethod.firstHelp,
    baseDifficulties: {
      Injury.scratch: 15,
      Injury.light: 20,
      Injury.injured: 25,
      Injury.grave: 25,
      Injury.fatal: 30,
    },
    baseHealingDays: {
      Injury.scratch: 4,
      Injury.light: 8,
      Injury.injured: 12,
      Injury.grave: 12,
      Injury.fatal: 25,
    },
    healingDaysReduction: {
      Injury.scratch: 0.5,
      Injury.injured: 1,
      Injury.light: 1,
      Injury.grave: 1,
      Injury.fatal: 1,
    },
  ),
  _HealingSkillProperties(
    skill: Skill.medecine,
    associatedHealingMethod: InjuryHealingMethod.medicine,
    baseDifficulties: {
      Injury.scratch: 10,
      Injury.light: 15,
      Injury.injured: 20,
      Injury.grave: 20,
      Injury.fatal: 25,
    },
    baseHealingDays: {
      Injury.scratch: 3,
      Injury.light: 6,
      Injury.injured: 10,
      Injury.grave: 10,
      Injury.fatal: 20,
    },
    healingDaysReduction: {
      Injury.scratch: 0.5,
      Injury.injured: 1,
      Injury.light: 1,
      Injury.grave: 1,
      Injury.fatal: 1,
    },
  ),
  _HealingSkillProperties(
    skill: Skill.chirurgie,
    associatedHealingMethod: InjuryHealingMethod.chirurgy,
    baseDifficulties: {
      Injury.scratch: 10,
      Injury.light: 15,
      Injury.injured: 20,
      Injury.grave: 20,
      Injury.fatal: 25,
    },
    baseHealingDays: {
      Injury.scratch: 2,
      Injury.light: 5,
      Injury.injured: 8,
      Injury.grave: 8,
      Injury.fatal: 15,
    },
    healingDaysReduction: {
      Injury.scratch: 0.5,
      Injury.injured: 1,
      Injury.light: 1,
      Injury.grave: 1,
      Injury.fatal: 1,
    },
  ),
];

class _HealingSkillPropertiesMenuEntry {
  const _HealingSkillPropertiesMenuEntry({
    required this.properties,
    required this.wrapper,
  });

  final _HealingSkillProperties properties;
  final SkillThrowWrapper wrapper;
}

bool _canHealWith(InflictedInjury i, _HealingSkillProperties p) =>
    i.properties.canUseHealingMethod
    && (
        i.properties.healingMethod == null
        || i.properties.healingMethod!.index < p.associatedHealingMethod.index
    );

int _healableInjuriesCount(EntityBase entity, _HealingSkillProperties healingSkillProperties) {
  var count = 0;

  for(var t in entity.injuries.manager.inflictedTypes()) {
    if(t == Injury.death) continue;

    for(var i in entity.injuries.manager.inflicted(t)) {
      if(_canHealWith(i, healingSkillProperties)) {
        count += 1;
      }
    }
  }

  return count;
}

class HealingThrowMenuWidget extends StatefulWidget {
  const HealingThrowMenuWidget({
    super.key,
    required this.entity,
  });

  final EntityBase entity;

  @override
  State<HealingThrowMenuWidget> createState() => _HealingThrowMenuWidgetState();
}

class _HealingThrowMenuWidgetState extends State<HealingThrowMenuWidget> {
  _HealingSkillPropertiesMenuEntry? selected;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    final healingSkillsEntries = <DropdownMenuEntry<_HealingSkillPropertiesMenuEntry>>[];
    for(var properties in _healingSkills) {
      var skillInstance = widget.entity.skills.skill(properties.skill);
      if(skillInstance != null) {
        healingSkillsEntries.add(
          DropdownMenuEntry(
            value: _HealingSkillPropertiesMenuEntry(
              properties:  properties,
              wrapper: StandardSkillThrowWrapper(
                skill: properties.skill,
              )
            ),
            label: properties.skill.title,
          )
        );

        for(var specialization in skillInstance.specializations) {
          healingSkillsEntries.add(
            DropdownMenuEntry(
              value: _HealingSkillPropertiesMenuEntry(
                properties: properties,
                wrapper: SpecializationSkillThrowWrapper(
                  specialization: specialization.skill,
                ),
              ),
              label: '  - ${specialization.skill.name}',
            )
          );
        }
      }
    }

    if(healingSkillsEntries.isEmpty) {
      return SizedBox.shrink();
    }

    return Row(
      spacing: 8.0,
      children: [
        Expanded(
          child: DropdownMenu(
            label: Text(
              'Jet de soins',
            ),
            textStyle: theme.textTheme.bodySmall,
            expandedInsets: EdgeInsets.zero,
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
              isCollapsed: true,
              constraints: BoxConstraints(maxHeight: 36.0),
              contentPadding: EdgeInsets.all(12.0),
            ),
            onSelected: (_HealingSkillPropertiesMenuEntry? p) {
              setState(() {
                selected = p;
              });
            },
            dropdownMenuEntries: healingSkillsEntries,
          ),
        ),
        IconButton(
          onPressed: selected == null ? null : () async {
            var result = await showDialog<_HealingTargetSelectResult>(
              context: context,
              builder: (BuildContext context) => _HealingTargetSelectDialog(
                healingSkillProperties: selected!.properties,
              )
            );
            if(!context.mounted) return;
            if(result == null) return;

            if(!selected!.properties.baseDifficulties.containsKey(result.type)) {
              await displayErrorDialog(
                context,
                "Jet impossible",
                "Impossible de soigner ce type de blessure avec cette compétence"
              );
              return;
            }

            var finalInjuryType = result.type;
            if(
                result.entity is HumanCharacter
                && (result.entity as HumanCharacter).advantages.has(Advantage.santeDeFer)
            ) {
              // Lower effective injury type by 1 level
              if(result.type == Injury.light) {
                finalInjuryType = Injury.scratch;
              }
              else if(result.type == Injury.grave) {
                finalInjuryType = Injury.light;
              }
              else if(result.type == Injury.fatal) {
                finalInjuryType = Injury.grave;
              }
            }

            var difficulty =
                selected!.properties.baseDifficulties[finalInjuryType]!
                - result.entity.abilities[Ability.resistance];

            var request = DiceThrowRequest(
              type: DiceThrowRequestType.simple,
              context: DiceThrowRequestContext.healing,
              difficulty: difficulty,
              base: selected!.wrapper.toBase(
                SkillThrowWrapperToBaseArgs(
                  attribute: Attribute.manuel,
                )
              ),
            );

            var herboristryThrows = GameSession.instance?.diceThrowHistory
                .where(
                  (DiceThrowHistoryEntry e) => (
                      e.actor.id == widget.entity.id
                      && e.request.base is DiceThrowEntityBaseSkill
                      && (
                        (e.request.base as DiceThrowEntityBaseSkill).skill == Skill.herboristerie
                        || (e.request.base as DiceThrowEntityBaseSkill).specialization?.parent == Skill.herboristerie
                      )
                      && e.evaluation.nr > 0
                  )
                )
                .toList();

            var bundles = await showDialog<List<EntityThrowBundle>>(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) => EntityDiceThrowDialog(
                entities: [widget.entity],
                request: request,
                canChangeDifficulty: true,
                actorPreviousThrows: herboristryThrows,
                actorPreviousThrowsPerNrHints: {
                  'Littoral, lac': 2,
                  'Plaine sauvage': 2,
                  'Plaine cultivée': 1,
                  'Colline': 2,
                  'Montagne': 2,
                  'Désert, forêt morte': 1,
                  'Forêt commune': 2,
                  'Forêt Mère, Forêt de Solor': 3,
                  'Marais, bayou': 3,
                },
              ),
            );
            if(!context.mounted) return;
            if(bundles == null || bundles.isEmpty) return;

            var evaluation = evaluateDiceThrow(bundles[0]);
            GameSession.instance!.diceThrowHistory.add(
              DiceThrowHistoryEntry(
                actor: widget.entity,
                request: request,
                evaluation: evaluation,
              )
            );

            var remainingDays = (
              selected!.properties.baseHealingDays[result.type]!
              - (selected!.properties.healingDaysReduction[result.type]! * evaluation.nr)
            ).floor();
            if(remainingDays < 1) remainingDays = 1;

            result.inflictedInjury.remainingHealingDays = remainingDays;
            result.inflictedInjury.properties.healingMethod = selected!.properties.associatedHealingMethod;
          },
          icon: Icon(CustomIcons.d10),
        ),
      ],
    );
  }
}

class _HealingTargetSelectResult {
  const _HealingTargetSelectResult({
    required this.entity,
    required this.type,
    required this.inflictedInjury,
  });

  final EntityBase entity;
  final Injury type;
  final InflictedInjury inflictedInjury;
}

class _HealingTargetSelectDialog extends StatelessWidget {
  const _HealingTargetSelectDialog({
    required this.healingSkillProperties,
  });

  final _HealingSkillProperties healingSkillProperties;

  @override
  Widget build(BuildContext context) {
    var session = GameSession.instance!;
    var entityWidgets = <Widget>[];

    entityWidgets.addAll(buildEntityWidgets(context, session.table.players));

    if(entityWidgets.isEmpty) {
      entityWidgets.add(
        Text("Aucun personnage à soigner avec cette compétence")
      );
    }

    return AlertDialog(
      title: const Text("Personnage à soigner"),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: const Text("Annuler"),
        )
      ],
      constraints: BoxConstraints(
        maxHeight: 400.0,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8.0,
          children: entityWidgets,
        ),
      ),
    );
  }

  List<Widget> buildEntityWidgets(BuildContext context, Iterable<EntityBase> entities) {
    var ret = <Widget>[];

    for(var e in entities) {
      if(_healableInjuriesCount(e, healingSkillProperties) > 0) {
        ret.add(
          _HealingTargetSelectEntityView(
            entity: e,
            healingSkillProperties: healingSkillProperties,
            onTargetSelected: (_HealingTargetSelectResult r) {
              Navigator.of(context, rootNavigator: true).pop(r);
            },
          )
        );
      }
    }

    return ret;
  }
}

class _HealingTargetSelectEntityView extends StatelessWidget {
  const _HealingTargetSelectEntityView({
    required this.entity,
    required this.healingSkillProperties,
    required this.onTargetSelected,
  });

  final EntityBase entity;
  final _HealingSkillProperties healingSkillProperties;
  final void Function(_HealingTargetSelectResult) onTargetSelected;

  @override
  Widget build(BuildContext context) {
    var inflictedWidgets = <Widget>[];
    for(var t in entity.injuries.manager.inflictedTypes()) {
      if(t == Injury.death) continue;

      for(var i in entity.injuries.manager.inflicted(t)) {
        if(!_canHealWith(i, healingSkillProperties)) continue;

        inflictedWidgets.add(
          InkWell(
            onTap: () {
              onTargetSelected(
                _HealingTargetSelectResult(
                  entity: entity,
                  type: t,
                  inflictedInjury: i
                )
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
              child: Row(
                spacing: 8.0,
                children: [
                  Text(
                    "Blessure ${t.title}",
                  ),
                  Expanded(
                    child: Text(
                      "Guérie dans ${i.remainingHealingDays} jours",
                    ),
                  )
                ],
              ),
            ),
          )
        );
      }
    }

    return ExpansionTile(
      title: Row(
        spacing: 8.0,
        children: [
          EntityPillWidget(
            entity: entity,
            width: 20.0,
            height: 20.0
          ),
          Expanded(
            child: Text(
              entity.name
            ),
          ),
        ],
      ),
      children: inflictedWidgets,
    );
  }
}