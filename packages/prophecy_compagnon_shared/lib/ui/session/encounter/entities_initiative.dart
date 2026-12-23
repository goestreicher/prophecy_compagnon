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
import 'package:prophecy_compagnon_shared/classes/entity/effect.dart';
import 'package:prophecy_compagnon_shared/classes/entity/effects/initiative_extra_dice.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/entity_action.dart';
import 'package:prophecy_compagnon_shared/ui/session/encounter/turn_initiative_input_widget.dart';

class SessionEncounterEntitiesInitiativeDialog extends StatelessWidget {
  const SessionEncounterEntitiesInitiativeDialog({
    super.key,
    required this.encounter,
    required this.entityIds,
  });

  final SessionEncounter encounter;
  final Set<String> entityIds;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Tour ${(encounter.currentTurnNumber+1).toString()} - Initiatives'),
      content: SingleChildScrollView(
        child: SessionEncounterEntitiesInitiativeWidget(
          encounter: encounter,
          entityIds: entityIds,
          onDone: (List<SessionEncounterEntityAction> actions) {
            Navigator.of(context, rootNavigator: true).pop(actions);
          },
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: const Text('Annuler'),
        ),
      ]
    );
  }
}

class SessionEncounterEntitiesInitiativeWidget extends StatefulWidget {
  const SessionEncounterEntitiesInitiativeWidget({
    super.key,
    required this.encounter,
    required this.entityIds,
    required this.onDone,
  });

  final SessionEncounter encounter;
  final Set<String> entityIds;
  final void Function(List<SessionEncounterEntityAction>) onDone;

  @override
  State<SessionEncounterEntitiesInitiativeWidget> createState() => _SessionEncounterEntitiesInitiativeWidgetState();
}

class _SessionEncounterEntitiesInitiativeWidgetState extends State<SessionEncounterEntitiesInitiativeWidget> {
  final List<EntityBase> entities = <EntityBase>[];
  final Set<String> done = <String>{};
  final Map<String, int> unusedActions = <String, int>{};
  final List<SessionEncounterEntityAction> actions = <SessionEncounterEntityAction>[];

  @override
  void initState() {
    super.initState();

    entities.addAll(
      widget.encounter.characters
        .where((EntityBase e) => e.canAct() && (widget.entityIds.isEmpty || widget.entityIds.contains(e.id)))
    );
    entities.addAll(
      widget.encounter.npcs
        .where((EntityBase e) => e.canAct() && (widget.entityIds.isEmpty || widget.entityIds.contains(e.id)))
    );

    if(widget.encounter.currentTurn != null) {
      unusedActions.addAll(widget.encounter.currentTurn!.unusedActions());
    }
  }

  @override
  Widget build(BuildContext context) {
    var initiativeWidgets = <Widget>[];

    for(var e in entities) {
      if(done.contains(e.id)) {
        initiativeWidgets.add(
          _TurnInitiativeSummaryWidget(
            entity: e,
            actions: actions
              .where((SessionEncounterEntityAction a) => a.entity.id == e.id)
              .toList()
          )
        );
      }
      else {
        var effectExtraDice = 0;

        for(var effect in e.effects) {
          if(!effect.active) continue;
          if(effect.target != EntityEffectTarget.initiativeExtraDice) continue;
          effectExtraDice += (effect as EntityEffectInitiativeExtraDice).count;
        }

        initiativeWidgets.add(
          TurnInitiativeInputWidget(
            // key is necessary so that widget won't be reused when an entity
            // is removed from pending
            // key: ValueKey(e.id),
            entity: e,
            dice: e.initiative + (unusedActions[e.id] ?? 0) + effectExtraDice,
            engagementRange: widget.encounter.engagements.smallestFor(e),
            onDone: (TurnInitiative i) {
              for(var a in i.dominantHand) {
                actions.add(
                  SessionEncounterEntityAction(
                    entity: e,
                    initialRank: a.raw + (a.weaponModifier ?? 0) + e.damageMalus(),
                  )
                );
              }

              if(i.weakHand != null) {
                actions.add(
                  SessionEncounterEntityAction(
                    entity: e,
                    initialRank: i.weakHand!.raw + (i.weakHand!.weaponModifier ?? 0) + e.damageMalus(),
                    weakHand: true,
                  )
                );
              }

              setState(() {
                entities.remove(e);
              });

              if(entities.isEmpty) {
                widget.onDone(actions);
              }
            },
          )
        );
      }
    }

    return Column(
      spacing: 12.0,
      children: initiativeWidgets,
    );
  }
}

class _TurnInitiativeSummaryWidget extends StatelessWidget {
  const _TurnInitiativeSummaryWidget({
    required this.entity,
    required this.actions,
  });

  final EntityBase entity;
  final List<SessionEncounterEntityAction> actions;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    actions.sort((a, b) => b.rank - a.rank);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          spacing: 12.0,
          children: [
            Text(
              entity.name,
              style: theme.textTheme.bodyLarge!
                .copyWith(fontWeight: FontWeight.bold),
            ),
            for(var action in actions)
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(4.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                  child: Text(
                    action.rank.toString(),
                    style: theme.textTheme.bodyLarge!
                      .copyWith(color: theme.colorScheme.onTertiary),
                  ),
                )
              )
          ],
        )
      )
    );
  }
}