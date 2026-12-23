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

import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/entity_instance.dart';
import 'package:prophecy_compagnon_shared/classes/player_character.dart';
import 'package:prophecy_compagnon_shared/classes/session/board/item_map.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/item.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/item_entity.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/action/start_pc_review.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/set_state/entity_instance_created.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/set_state/entity_instance_deleted.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_remove.dart';
import 'package:prophecy_compagnon_shared/ui/colors.dart';
import 'package:prophecy_compagnon_shared/ui/entity/pill_widget.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';
import 'package:prophecy_compagnon_shared/ui/session/encounter/map_add_npc_dialog.dart';

class MapDeploymentWidget extends StatefulWidget {
  const MapDeploymentWidget({
    super.key,
    required this.map,
    required this.pcs,
    List<EntityBase>? npcs,
    this.onNpcAdded,
    this.onEntityDeployed,
    this.showDeployedPcs = true,
    this.showDeployedNpcs = false,
    this.onEntityRemoved,
    this.onCreateEncounter,
  })
    : npcs = npcs ?? const <EntityBase>[];

  static const feedbackWidgetSize = Size(40.0, 40.0);

  final SessionBoardItemMap map;
  final List<PlayerCharacter> pcs;
  final List<EntityBase> npcs;
  final void Function(EntityInstance)? onNpcAdded;
  final void Function(String)? onEntityDeployed;
  final bool showDeployedPcs;
  final bool showDeployedNpcs;
  final void Function(String)? onEntityRemoved;
  final void Function(SessionEncounter)? onCreateEncounter;

  @override
  State<MapDeploymentWidget> createState() => _MapDeploymentWidgetState();
}

class _MapDeploymentWidgetState extends State<MapDeploymentWidget> {
  final Set<String> deployedPcs = <String>{};
  final Set<String> deployedNpcs = <String>{};
  final List<EntityInstance> additionalNpcs = <EntityInstance>[];

  @override
  void initState() {
    super.initState();

    updateDeployed();
    widget.map.items.addListener(onMapItemsChanged);
  }

  @override
  void dispose() {
    widget.map.items.removeListener(onMapItemsChanged);

    for(var i in additionalNpcs) {
      if(!deployedNpcs.contains(i.id)) {
        GameSession.instance!.entities.removeById(i.id);
      }
    }

    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MapDeploymentWidget oldWidget) {
    // Remove from the additional NPCs entities re-declared in the new widget
    additionalNpcs.removeWhere((EntityBase e) => widget.npcs.contains(e));

    super.didUpdateWidget(oldWidget);
  }

  void updateDeployed() {
    for(var entry in widget.map.items) {
      if(widget.pcs.any((PlayerCharacter p) => p.id == entry.key)) {
        deployedPcs.add(entry.key);
      }
      else if(
          widget.npcs.any((EntityBase e) => e.id == entry.key)
          || additionalNpcs.any((EntityBase e) => e.id == entry.key)
      ) {
        deployedNpcs.add(entry.key);
      }
    }
  }

  void onMapItemsChanged() {
    deployedPcs.clear();
    deployedNpcs.clear();
    setState(() {
      updateDeployed();
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var deploymentWidgets = <Widget>[];

    if(widget.pcs.isNotEmpty && (widget.showDeployedPcs || deployedPcs.length < widget.pcs.length)) {
      deploymentWidgets.add(
        _MapEntityDeploymentWidget(
          title: Text(
            'PJs',
            style: theme.textTheme.bodySmall!
              .copyWith(color: theme.colorScheme.onPrimary),
          ),
          entities: widget.pcs
            .where((EntityBase e) => widget.showDeployedPcs || !deployedPcs.contains(e.id))
            .toList(),
          showVisibilityToggle: false,
          onEntityDeployed: (String id) {
            setState(() {
              deployedPcs.add(id);
            });
            widget.onEntityDeployed?.call(id);
          },
          onEntityRemoved: (String id) {
            if(widget.map.items.containsKey(id)) {
              widget.map.removeItem(widget.map.items[id]!);

              SessionMessageBusClient.instance?.publish(
                SessionEntityMapRemoveMessage(
                  entityId: id,
                  mapId: widget.map.background.uuid,
                )
              );
            }

            setState(() {
              deployedPcs.remove(id);
            });
            widget.onEntityRemoved?.call(id);
          },
        )
      );
    }

    var allNpcs = <EntityBase>[];
    allNpcs.addAll(
      widget.npcs
        .where((EntityBase e) => widget.showDeployedNpcs || !deployedNpcs.contains(e.id))
    );
    allNpcs.addAll(
      additionalNpcs
        .where((EntityBase e) => widget.showDeployedNpcs || !deployedNpcs.contains(e.id))
    );

    deploymentWidgets.add(
      _MapEntityDeploymentWidget(
        title: Text(
          'PNJs',
          style: theme.textTheme.bodySmall!
            .copyWith(color: theme.colorScheme.onPrimary),
        ),
        entities: allNpcs,
        onEntityDeployed: (String id) {
          setState(() {
            deployedNpcs.add(id);
            widget.onEntityDeployed?.call(id);
          });
        },
        onEntityRemoved: (String id) {
          SessionMessageBusClient.instance?.publish(
            SessionEntityInstanceDeleted(entityId: id)
          );

          setState(() {
            if(widget.map.items.containsKey(id)) {
              widget.map.removeItem(widget.map.items[id]!);

              SessionMessageBusClient.instance?.publish(
                SessionEntityMapRemoveMessage(
                  entityId: id,
                  mapId: widget.map.background.uuid,
                )
              );
            }

            additionalNpcs.removeWhere((EntityBase e) => e.id == id);
            deployedNpcs.remove(id);
            widget.onEntityRemoved?.call(id);
          });
        },
        addEntityWidget: TextButton.icon(
          onPressed: () async {
            var entities = await showDialog<List<EntityInstance>>(
              context: context,
              builder: (BuildContext context) => MapAddNpcSelectionDialog(),
            );
            if(!context.mounted) return;
            if(entities == null) return;

            setState(() {
              additionalNpcs.addAll(entities);

              for(var e in entities) {
                SessionMessageBusClient.instance?.publish(
                  SessionEntityInstanceCreated(entity: e)
                );

                widget.onNpcAdded?.call(e);
              }
            });
          },
          icon: Icon(Icons.add),
          label: Text(
            'Ajouter un PNJ',
          ),
          style: TextButton.styleFrom(
            backgroundColor: theme.colorScheme.tertiaryContainer,
            foregroundColor: theme.colorScheme.onTertiaryContainer,
          ),
        ),
      )
    );

    if(widget.onCreateEncounter != null && deployedPcs.isNotEmpty && additionalNpcs.isNotEmpty) {
      deploymentWidgets.add(
        Row(
          spacing: 8.0,
          children: [
            IconButton.filled(
              onPressed: () async {
                var messageBus = SessionMessageBusClient.instance!;
                var characters = widget.pcs
                    .where((PlayerCharacter pc) => deployedPcs.contains(pc.id))
                    .toList();

                var reviewResponse = await messageBus.publishAndWaitForResponse(
                  SessionStartPlayerCharacterReview(
                    destination: SessionMessage.masterIdentifier,
                    playerCharacterIds: characters
                      .map((PlayerCharacter pc) => pc.id)
                      .toList(),
                    canUnselect: false,
                  ),
                );
                if(!context.mounted) return;

                if(reviewResponse.status != SessionMessageResponseStatus.accepted) {
                  await displayErrorDialog(
                    context,
                    "Revue non acceptée",
                    "La revue des personnage n'a pas été acceptée (statut "
                      "${reviewResponse.status}), la rencontre est abandonnée",
                  );
                  return;
                }

                if(reviewResponse is! SessionPlayerCharacterReviewResponse) {
                  await displayErrorDialog(
                    context,
                    "Revue abandonnée",
                    "La réponse à la revue des personnage n'est pas valide (type "
                      "${reviewResponse.runtimeType}), la rencontre est abandonnée",
                  );
                  return;
                }

                if(reviewResponse.selected.isEmpty) {
                  await displayErrorDialog(
                    context,
                    "Aucun personnage sélectionné",
                    "Aucun personnage n'a été sélectionné, la rencontre est abandonnée",
                  );
                  return;
                }

                var encounter = SessionEncounter(
                  name: 'Rencontre rapide',
                  characters: characters,
                  npcs: additionalNpcs,
                );
                encounter.status = SessionEncounterStatus.ready;
                widget.onCreateEncounter?.call(encounter);
              },
              icon: Icon(Symbols.swords),
              padding: const EdgeInsets.all(12.0),
              constraints: const BoxConstraints(),
            ),
            Expanded(
              child: Text(
                'Commencer une rencontre',
                style: theme.textTheme.titleLarge!
                    .copyWith(color: Colors.white),
              ),
            )
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        spacing: 8.0,
        children: deploymentWidgets,
      ),
    );
  }
}

class _MapEntityDeploymentWidget extends StatefulWidget {
  const _MapEntityDeploymentWidget({
    required this.title,
    required this.entities,
    this.showVisibilityToggle = true,
    this.onEntityDeployed,
    this.onEntityRemoved,
    this.addEntityWidget,
  });

  final Widget title;
  final List<EntityBase> entities;
  final bool showVisibilityToggle;
  final void Function(String)? onEntityDeployed;
  final void Function(String)? onEntityRemoved;
  final Widget? addEntityWidget;

  @override
  State<_MapEntityDeploymentWidget> createState() => _MapEntityDeploymentWidgetState();
}

class _MapEntityDeploymentWidgetState extends State<_MapEntityDeploymentWidget> {
  bool deployedEntityVisible = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8.0,
      children: [
        widget.title,
        if(widget.showVisibilityToggle)
          Row(
            spacing: 8.0,
            children: [
              Switch(
                value: deployedEntityVisible,
                onChanged: (bool v) {
                  setState(() {
                    deployedEntityVisible = v;
                  });
                },
              ),
              Expanded(
                child: const Text(
                  'PNJs visibles par les joueurs',
                  style: TextStyle(color: sessionBoardItemMapRightSideForegroundColor)
                ),
              ),
            ]
          ),
        ListView.builder(
          itemCount: widget.entities.length,
          shrinkWrap: true,
          itemBuilder: (BuildContext context, int index) {
            Set<String>? visibleTo;
            String? myClientUuid = SessionMessageBusClient.instance?.uuid;
            if(!deployedEntityVisible && myClientUuid != null) {
              visibleTo = { myClientUuid };
            }

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Draggable<SessionMapItem>(
                data: SessionMapEntityItem(
                  visibleTo: visibleTo,
                  entity: widget.entities[index],
                ),
                dragAnchorStrategy: (_, _, _) {
                  return Offset(MapDeploymentWidget.feedbackWidgetSize.width/2, MapDeploymentWidget.feedbackWidgetSize.height/2);
                },
                feedback: EntityPillWidget(
                  entity: widget.entities[index],
                  width: MapDeploymentWidget.feedbackWidgetSize.width,
                  height: MapDeploymentWidget.feedbackWidgetSize.height,
                ),
                childWhenDragging: Container(
                  width: 40.0,
                  height: 64.0,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    color: Colors.black54,
                  ),
                ),
                onDragEnd: (DraggableDetails details) {
                  if(details.wasAccepted) {
                    widget.onEntityDeployed?.call(widget.entities[index].id);
                  }
                },
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      spacing: 8.0,
                      children: [
                        EntityPillWidget(
                          entity: widget.entities[index],
                          width: 40.0,
                          height: 40.0,
                        ),
                        Expanded(
                          child: Text(
                            widget.entities[index].name,
                          ),
                        ),
                        if(widget.onEntityRemoved != null)
                          IconButton(
                            onPressed: () {
                              widget.onEntityRemoved!(widget.entities[index].id);
                            },
                            icon: Icon(Icons.cancel_outlined),
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4.0),
                            iconSize: 18.0,
                          )
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
        ),
        ?widget.addEntityWidget,
      ],
    );
  }
}