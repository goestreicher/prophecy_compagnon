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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/session/board/item_map.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/item.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/item_entity.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/movement_path.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/map/get_movement_path.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/map/select_target.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/map/session_action_map.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_deploy.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_remove.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_position_status.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';
import 'package:prophecy_compagnon_shared/ui/session/board/highlight_shape.dart';
import 'package:prophecy_compagnon_shared/ui/session/board/map_view_widget.dart';
import 'package:prophecy_compagnon_shared/ui/session/map/item_context_menu_action.dart';
import 'package:prophecy_compagnon_shared/ui/session/map/item_widget.dart';

class MapActionWidget extends StatefulWidget {
  const MapActionWidget({
    super.key,
    required this.map,
  });

  final SessionBoardItemMap map;

  @override
  State<MapActionWidget> createState() => _MapActionWidgetState();
}

class _MapActionWidgetState extends State<MapActionWidget> {
  late StreamSubscription<SessionMessage> subscription;

  final contextMenuController = ContextMenuController();

  SessionMapGetMovementPath? currentMovementRequestMessage;
  SessionMapItem? currentMovingItem;
  ValueNotifier<MovementPath?> currentMovement =
      ValueNotifier<MovementPath?>(null);

  SessionMapSelectTarget? currentSelectRequestMessage;
  ValueNotifier<MapHighlightShape?> currentSelectRequestHighlightShape =
      ValueNotifier<MapHighlightShape?>(null);

  @override
  void initState() {
    super.initState();

    subscription = SessionMessageBusClient.instance!.stream
      .stream
      .where(
        (SessionMessage m) => m is SessionActionMapMessage
      )
      .listen(onMapMessage);

    if(kIsWeb) {
      BrowserContextMenu.disableContextMenu();
    }
  }

  @override
  void dispose() {
    subscription.cancel();

    if(kIsWeb) {
      BrowserContextMenu.enableContextMenu();
    }

    super.dispose();
  }

  Widget mapItemWidgetBuilder(SessionMapItem item, SessionMapItemWidget child) {
    var canMove =
      item.movable
      && (widget.map.freeMovementEnabled || currentMovingItem == item);

    var selectable =
      currentSelectRequestMessage != null
      && currentSelectRequestMessage!.entityId != item.id
      && GameSession.instance!.entity(item.id) != null;

    return GestureDetector(
      onTap: () async {
        if(contextMenuController.isShown) {
          contextMenuController.remove();
        }

        if(selectable) {
          var distance = widget.map.distances.between(
            widget.map.items[currentSelectRequestMessage!.entityId]!,
            item,
          );

          if(distance == null) {
            await displayErrorDialog(
              context,
              "Distance non calculée",
              "Impossible de déterminer la distance à la cible",
            );
            return;
          }

          SessionMessageBusClient.instance?.publish(
            SessionMapSelectTargetResponse.fromRequest(
              request: currentSelectRequestMessage!,
              entityId: item.id,
              distance: distance / widget.map.background.pixelsPerMeter,
            )
          );

          setState(() {
            currentSelectRequestMessage = null;
            currentSelectRequestHighlightShape.value = null;
          });

          return;
        }
      },
      onSecondaryTapUp: (TapUpDetails details) {
        contextMenuController.show(
          context: context,
          contextMenuBuilder: (BuildContext context) {
            var buttons = child.contextActions()
              .map(
                (MapItemContextMenuAction a) => ContextMenuButtonItem(
                  onPressed: () {
                    a.activate(context);
                  },
                  label: a.label,
                ),
              ).toList();

            buttons.add(
              ContextMenuButtonItem(
                onPressed: () {
                  ContextMenuController.removeAny();
                  widget.map.removeItem(item);

                  SessionMessageBusClient.instance?.publish(
                    SessionEntityMapRemoveMessage(
                      entityId: item.id,
                      mapId: widget.map.background.uuid,
                    )
                  );
                },
                label: 'Supprimer de la carte'
              )
            );

            return AdaptiveTextSelectionToolbar.buttonItems(
              anchors: TextSelectionToolbarAnchors(primaryAnchor: details.globalPosition),
              buttonItems: buttons,
            );
          }
        );
      },
      onPanStart: (DragStartDetails? details) {
        if(details == null) return;
        if(widget.map.freeMovementEnabled) {
          currentMovingItem = item;
          return;
        }

        setState(() {
          var pos = Offset(item.x, item.y);

          if(currentMovement.value == null || currentMovement.value!.last == null) {
            currentMovement.value = MovementPath(
              segments: <MovementPathSegment>[
                MovementPathSegment(
                  start: pos,
                  end: pos,
                ),
              ]
            );
          }
          else {
            currentMovement.value!.segments.add(
              MovementPathSegment(
                start: currentMovement.value!.last!.end,
                end: pos,
              )
            );
          }
        });
      },
      onPanUpdate: !canMove ? null : (DragUpdateDetails? details) {
        if(details == null) return;

        var target = Offset(
          item.x + details.delta.dx,
          item.y + details.delta.dy
        );

        if(
            target.dx > 0
            && target.dx <= widget.map.background.imageWidth
            && target.dy > 0
            && target.dy <= widget.map.background.imageHeight
        ) {
          if(currentMovement.value?.last != null) {
            var prevEnd = currentMovement.value!.last!.end;
            currentMovement.value!.last!.end += details.delta;
            var maxLength =
                item.movementDistance
                * (currentMovementRequestMessage?.distanceMultiplier ?? 1.0)
                * widget.map.background.pixelsPerMeter;

            if(currentMovement.value!.length > maxLength) {
              currentMovement.value!.last!.end = prevEnd;
              return;
            }
          }

          setState(() {
            moveItemTo(
                item,
                item.x + details.delta.dx,
                item.y + details.delta.dy
            );
          });
        }
      },
      onPanEnd: !canMove ? null : (DragEndDetails? details) {
        if(widget.map.freeMovementEnabled && currentMovingItem != null) {
          widget.map.distances.updateFrom(currentMovingItem!);
          currentMovingItem = null;
        }
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            if(contextMenuController.isShown) {
              contextMenuController.remove();
            }
          },
          child: MapViewWidget(
            map: widget.map,
            itemBuilder: mapItemWidgetBuilder,
            onAcceptWithDetails: (DragTargetDetails<SessionMapItem> details, Offset mapPosition) {
              var item = details.data;
              item.x = mapPosition.dx;
              item.y = mapPosition.dy;
              widget.map.items[item.id] = item;
              widget.map.distances.updateFrom(item);

              SessionMessageBusClient.instance?.publish(
                SessionEntityMapDeployMessage(
                  entityId: item.id,
                  mapId: widget.map.background.uuid,
                  item: item
                )
              );
            },
            currentMovement: currentMovement,
            highlightShape: currentSelectRequestHighlightShape,
          ),
        ),
        if(currentMovementRequestMessage != null)
          Positioned(
            bottom: 10.0,
            left: 10.0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  spacing: 8.0,
                  children: [
                    Text(
                      'Déplacement : ${((currentMovement.value?.length ?? 0.0) / widget.map.background.pixelsPerMeter).toStringAsFixed(2)} m',
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if(!widget.map.freeMovementEnabled) {
                            widget.map.freeMovementEnabled = true;
                          }

                          if(currentMovementRequestMessage != null) {
                            SessionMessageBusClient.instance?.publish(
                              SessionMapGetMovementPathResponse.fromRequest(
                                request: currentMovementRequestMessage!,
                                mapId: widget.map.background.uuid,
                                path: MovementPath.from(currentMovement.value!),
                              )
                            );

                            currentMovementRequestMessage = null;
                          }
                          else {
                            widget.map.distances.updateFrom(currentMovingItem!);
                          }

                          currentMovement.value = null;
                          currentMovingItem = null;
                        });
                      },
                      constraints: const BoxConstraints(),
                      iconSize: 18.0,
                      padding: const EdgeInsets.all(4.0),
                      icon: Icon(Icons.check),
                      color: Colors.green,
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if(!widget.map.freeMovementEnabled) {
                            widget.map.freeMovementEnabled = true;
                          }

                          if(currentMovementRequestMessage != null) {
                            SessionMessageBusClient.instance?.publish(
                              SessionMessageResponse.fromRequest(
                                request: currentMovementRequestMessage!,
                                status: SessionMessageResponseStatus.cancelled
                              )
                            );

                            currentMovementRequestMessage = null;
                          }

                          if(currentMovingItem != null && currentMovement.value != null) {
                            moveItemTo(
                              currentMovingItem!,
                              currentMovement.value!.first!.start.dx,
                              currentMovement.value!.first!.start.dy
                            );
                          }
                          currentMovement.value = null;
                          currentMovingItem = null;
                        });
                      },
                      constraints: const BoxConstraints(),
                      iconSize: 18.0,
                      padding: const EdgeInsets.all(4.0),
                      icon: Icon(Icons.close),
                      color: Colors.red,
                    ),
                  ],
                ),
              ),
            )
          )
      ],
    );
  }

  void moveItemTo(SessionMapItem item, double x, double y) {
    item.x = x;
    item.y = y;

    if(currentSelectRequestMessage?.entityId == item.id && currentSelectRequestHighlightShape.value != null) {
      currentSelectRequestHighlightShape.value!.position = Offset(x, y);
    }

    if(item is SessionMapEntityItem) {
      // TODO: limit the number of message per second
      SessionMessageBusClient.instance?.publish(
        SessionEntityPositionStatusMessage(
          mapId: widget.map.background.uuid,
          entityId: item.id,
          x: x,
          y: y,
        )
      );
    }
  }

  void onMapMessage(SessionMessage m) {
    if(m is SessionMapGetMovementPath) {
      getMovementPath(m);
    }
    else if(m is SessionMapCancelGetMovementPath) {
      cancelGetMovementPath(m);
    }
    else if(m is SessionMapSelectTarget) {
      selectTarget(m);
    }
    else if(m is SessionMapCancelSelectTarget) {
      cancelSelectTarget(m);
    }
  }

  void selectTarget(SessionMapSelectTarget m) {
    var source = widget.map.items[m.entityId];
    if(source == null) {
      SessionMessageBusClient.instance!.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.rejected,
          statusMessage: "Source absente de la carte",
        )
      );
      return;
    }

    setState(() {
      currentSelectRequestMessage = m;
      currentSelectRequestHighlightShape.value = MapHighlightShapeCircle(
        position: Offset(source.x, source.y),
        radius: m.distance * widget.map.background.pixelsPerMeter,
      );
    });
  }

  void cancelSelectTarget(SessionMapCancelSelectTarget m) {
    setState(() {
      currentSelectRequestMessage = null;
      currentSelectRequestHighlightShape.value = null;
    });
  }

  void getMovementPath(SessionMapGetMovementPath m) {
    var messageBus = SessionMessageBusClient.instance!;

    if(currentMovingItem != null && currentMovingItem != widget.map.items[m.entityId]) {
      messageBus.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.rejected,
          statusMessage: "Un autre déplacement est déjà en cours (${(currentMovingItem as SessionMapEntityItem).entity.name})",
        )
      );
      return;
    }

    if(!widget.map.items.containsKey(m.entityId)) {
      messageBus.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.rejected,
          statusMessage: "Impossible de trouver ce personnage sur la carte",
        )
      );
      return;
    }

    setState(() {
      widget.map.freeMovementEnabled = false;
      currentMovingItem = widget.map.items[m.entityId];
      currentMovement.value = null;
      currentMovementRequestMessage = m;
    });
    // TODO: scroll to the selected active item and highlight it
  }

  void cancelGetMovementPath(SessionMapCancelGetMovementPath m) {
    if(!widget.map.freeMovementEnabled) {
      widget.map.freeMovementEnabled = true;
    }

    if(currentMovingItem == null) {
      return;
    }
    if(currentMovementRequestMessage == null) {
      currentMovingItem = null;
      return;
    }
    if(currentMovement.value == null) {
      currentMovingItem = null;
      currentMovementRequestMessage = null;
      return;
    }
    if(m.source != currentMovementRequestMessage!.source) return;
    if(m.entityId != currentMovementRequestMessage!.entityId) return;

    moveItemTo(
        currentMovingItem!,
        currentMovement.value!.first!.start.dx,
        currentMovement.value!.first!.start.dy
    );
    setState(() {
      currentMovingItem = null;
      currentMovement.value = null;
      currentMovementRequestMessage = null;
    });
  }
}