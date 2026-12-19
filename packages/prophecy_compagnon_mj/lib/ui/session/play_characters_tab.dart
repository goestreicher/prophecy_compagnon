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

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_mj/ui/session/dice_throw_history_widget.dart';
import 'package:prophecy_compagnon_shared/classes/creature.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/entity_instance.dart';
import 'package:prophecy_compagnon_shared/classes/non_player_character.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/ui/session/character/info.dart';
import 'package:prophecy_compagnon_shared/ui/session/character/menus/dice_throw_menu.dart';
import 'package:prophecy_compagnon_shared/ui/session/character/menus/shared_dice_throw_items.dart';
import 'package:provider/provider.dart';

class PlayCharactersPage extends StatefulWidget {
  const PlayCharactersPage({
    super.key,
  });

  @override
  State<PlayCharactersPage> createState() => _PlayCharactersPageState();
}

class _PlayCharactersPageState extends State<PlayCharactersPage> {
  final List<EntityBase> selected = <EntityBase>[];

  void onEntitySelected(EntityBase e, bool s) {
    if(s && !selected.contains(e)) {
      selected.add(e);
    }
    else if(!s) {
      selected.remove(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var session = context.read<GameSession>();

    var pcWidget = _EntitiesInfoWidget(
      title: 'PJs',
      entities: session.table.players,
      onSelected: onEntitySelected,
    );

    Widget? instantiatedNpcsWidget;
    var instantiatedNpcs = session.entities
        .where((EntityInstance i) => i.model is NonPlayerCharacter)
        .toList();
    if(instantiatedNpcs.isNotEmpty) {
      instantiatedNpcsWidget = _EntitiesInfoWidget(
        title: 'PNJs',
        entities: instantiatedNpcs,
        onSelected: onEntitySelected,
      );
    }

    Widget? instantiatedCreaturesWidget;
    var instantiatedCreatures = session.entities
        .where((EntityInstance i) => i.model is Creature)
        .toList();
    if(instantiatedCreatures.isNotEmpty) {
      instantiatedNpcsWidget = _EntitiesInfoWidget(
        title: 'Créatures',
        entities: instantiatedCreatures,
        onSelected: onEntitySelected,
      );
    }

    Widget? scenarioNpcWidget;
    if((session.scenario?.entities() ?? <EntityBase>[]).isNotEmpty) {
      scenarioNpcWidget = _EntitiesInfoWidget(
        title: 'PNJs du scénario',
        entities: session.scenario!.entities().toList(),
        onSelected: onEntitySelected,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              spacing: 12.0,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    spacing: 8.0,
                    children: [
                      SizedBox(
                        width: 300,
                        child: DiceThrowMenuWidget(
                          label: 'Jets communs',
                          entities: selected,
                          items: [
                            ...sharedDiceThrowItems['perception']!,
                            ...sharedDiceThrowItems['discretion']!,
                            ...sharedDiceThrowItems['luck']!,
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: pcWidget,
                ),
                ?instantiatedNpcsWidget,
                ?instantiatedCreaturesWidget,
                ?scenarioNpcWidget,
              ],
            ),
          ),
        ),
        SizedBox(
          width: 400,
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              border: Border(
                left: BorderSide(color: theme.colorScheme.shadow.withAlpha(80)),
              )
            ),
            child: DiceThrowHistoryWidget(),
          ),
        )
      ],
    );
  }
}

class _EntitiesInfoWidget extends StatefulWidget {
  const _EntitiesInfoWidget({
    required this.title,
    required this.entities,
    required this.onSelected,
  });

  final String title;
  final List<EntityBase> entities;
  final void Function(EntityBase, bool) onSelected;
  final int maxCardsPerRun = 2;
  final double horizontalSpacing = 16.0;
  final double verticalSpacing = 12.0;
  final double singleCardMinWidth = 400.0;

  @override
  State<_EntitiesInfoWidget> createState() => _EntitiesInfoWidgetState();
}

class _EntitiesInfoWidgetState extends State<_EntitiesInfoWidget> {
  final List<EntityBase> selected = <EntityBase>[];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16.0,
      children: [
        Row(
          children: [
            Expanded(
              child: const Divider(
                indent: 16.0,
                endIndent: 16.0,
              )
            ),
            Checkbox(
              value: widget.entities.every(
                (EntityBase e) => selected.contains(e)
              ),
              onChanged: (bool? v) {
                if(v == null) return;

                setState(() {
                  for(var e in widget.entities) {
                    if(v && !selected.contains(e)) {
                      selected.add(e);
                      widget.onSelected(e, true);
                    }
                    else if(!v && selected.contains(e)) {
                      selected.remove(e);
                      widget.onSelected(e, false);
                    }
                  }
                });
              }
            ),
            Text(widget.title),
            Expanded(
              child: const Divider(
                indent: 16.0,
                endIndent: 16.0,
              )
            ),
          ],
        ),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            var singleCardWidth = constraints.maxWidth / widget.maxCardsPerRun
              - (widget.horizontalSpacing * (widget.maxCardsPerRun - 1));
            if(singleCardWidth < widget.singleCardMinWidth) {
              singleCardWidth = max(widget.singleCardMinWidth, constraints.maxWidth);
            }

            return Wrap(
              spacing: widget.horizontalSpacing,
              runSpacing: widget.verticalSpacing,
              children: [
                for(var e in widget.entities)
                  SizedBox(
                    width: singleCardWidth,
                    child: _EntityInfoWrapper(
                      entity: e,
                      selected: selected.contains(e),
                      onSelected: (bool s) {
                        setState(() {
                          if(s) {
                            selected.add(e);
                          }
                          else {
                            selected.remove(e);
                          }
                          widget.onSelected(e, s);
                        });
                      }
                    ),
                  )
              ],
            );
          }
        )
      ],
    );
  }
}

class _EntityInfoWrapper extends StatelessWidget {
  const _EntityInfoWrapper({
    required this.entity,
    required this.selected,
    required this.onSelected,
  });

  final EntityBase entity;
  final bool selected;
  final void Function(bool) onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: selected,
          onChanged: (bool? v) {
            if(v == null) return;
            onSelected(v);
          }
        ),
        Expanded(
          child: SessionCharacterInfoWidget(
            character: entity,
          ),
        ),
      ],
    );
  }
}