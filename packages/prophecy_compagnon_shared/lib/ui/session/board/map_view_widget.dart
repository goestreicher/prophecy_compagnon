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
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/session/board/item_map.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/item.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/movement_path.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_deploy.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_remove.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_status.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_visibility.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_position_status.dart';
import 'package:prophecy_compagnon_shared/ui/generic_image_widget.dart';
import 'package:prophecy_compagnon_shared/ui/session/board/highlight_shape.dart';
import 'package:prophecy_compagnon_shared/ui/session/encounter/map_deployment_widget.dart';
import 'package:prophecy_compagnon_shared/ui/session/map/item_widget.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

typedef MapDragAcceptWithDetails =
    void Function(DragTargetDetails<SessionMapItem>, Offset);

typedef MapViewItemWidgetBuilder =
    Widget Function(SessionMapItem, SessionMapItemWidget);

class MapViewWidget extends StatefulWidget {
  const MapViewWidget({
    super.key,
    required this.map,
    this.itemBuilder,
    this.onAcceptWithDetails,
    required this.currentMovement,
    required this.highlightShape,
  });

  final SessionBoardItemMap map;
  final MapViewItemWidgetBuilder? itemBuilder;
  final MapDragAcceptWithDetails? onAcceptWithDetails;
  final ValueNotifier<MovementPath?> currentMovement;
  final ValueNotifier<MapHighlightShape?> highlightShape;

  @override
  State<MapViewWidget> createState() => _MapViewWidgetState();
}

class _MapViewWidgetState extends State<MapViewWidget> {
  late StreamSubscription<SessionMessage> subscription;

  GlobalKey interactiveViewerKey = GlobalKey();
  bool transformationControllerInitialized = false;
  TransformationController transformationController = TransformationController();

  @override
  void initState() {
    super.initState();

    if(widget.map.transformation != null) {
      transformationController.value = widget.map.transformation!;
      transformationControllerInitialized = true;
    }
    transformationController.addListener(transformationControllerChanged);

    subscription = SessionMessageBusClient.instance!.stream
      .stream
      .where(
        (SessionMessage m) =>
          m is SessionEntityMapStatusMessage
          && m.mapId == widget.map.background.uuid
      )
      .listen(onMapMessage);
  }

  @override
  void dispose() {
    subscription.cancel();
    transformationController.removeListener(transformationControllerChanged);

    super.dispose();
  }

  void transformationControllerChanged() {
    widget.map.transformation = transformationController.value;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        var xScale = constraints.maxWidth / widget.map.background.imageWidth;
        var yScale = constraints.maxHeight / widget.map.background.imageHeight;
        var minScale = min(xScale, yScale);

        if(!transformationControllerInitialized) {
          var xT = 0.0;
          var yT = 0.0;

          if(xScale == minScale) {
            yT = ((constraints.maxHeight / 2) / minScale) - widget.map.background.imageHeight / 2;
          }
          else {
            xT = ((constraints.maxWidth / 2) / minScale) - widget.map.background.imageWidth / 2;
          }

          transformationController.value = Matrix4.identity()
            ..scaleByVector3(vm.Vector3(minScale, minScale, 1.0))
            ..translateByDouble(xT, yT, 0.0, 1.0);
          transformationControllerInitialized = true;
        }

        return InteractiveViewer(
          key: interactiveViewerKey,
          transformationController: transformationController,
          constrained: false,
          minScale: minScale,
          maxScale: 5.0,
          boundaryMargin: EdgeInsets.all(double.infinity),
          child: DragTarget<SessionMapItem>(
            onAcceptWithDetails: (DragTargetDetails<SessionMapItem> details) {
              var renderBox = interactiveViewerKey.currentContext!.findRenderObject() as RenderBox;
              // We have to add half the width of the drag feedback widget
              var dropCenterOffset = details.offset + Offset(
                  MapDeploymentWidget.feedbackWidgetSize.width / 2,
                  MapDeploymentWidget.feedbackWidgetSize.height / 2
              );
              var posOffset = transformationController.toScene(
                  renderBox.globalToLocal(dropCenterOffset)
              );

              widget.onAcceptWithDetails?.call(details, posOffset);
            },
            builder: (BuildContext context, List<dynamic> accepted, List<dynamic> rejected) {
              return ListenableBuilder(
                listenable: widget.map.items,
                builder: (BuildContext context, Widget? child) {
                  return Stack(
                    children: [
                      GenericImageWidget(
                        image: widget.map.image(),
                      ),
                      ValueListenableBuilder(
                        valueListenable: widget.currentMovement,
                        builder: (BuildContext context, MovementPath? value, Widget? child) {
                          return CustomPaint(
                            size: Size(
                              widget.map.background.imageWidth.toDouble(),
                              widget.map.background.imageHeight.toDouble(),
                            ),
                            painter: value == null
                              ? null
                              : _MovementPathPainter(path: value),
                          );
                        }
                      ),
                      for(var item in widget.map.items.values)
                        ListenableBuilder(
                          listenable: item,
                          builder: (BuildContext context, Widget? child) {
                            var myClientUuid = SessionMessageBusClient.instance?.uuid;

                            if(myClientUuid != null && !item.isVisibleTo(myClientUuid)) {
                              return SizedBox.shrink();
                            }

                            Widget itemWidget = SessionMapItemWidget.build(
                              item: item,
                              mapId: widget.map.background.uuid,
                              ppm: widget.map.background.pixelsPerMeter
                            );

                            if(widget.itemBuilder != null) {
                              itemWidget = widget.itemBuilder!(item, itemWidget as SessionMapItemWidget);
                            }

                            return Positioned(
                              left: item.x - (item.size.width * widget.map.background.pixelsPerMeter) / 2,
                              top: item.y - (item.size.height * widget.map.background.pixelsPerMeter) / 2,
                              child: Tooltip(
                                message: item.label,
                                child: itemWidget
                              ),
                            );
                          }
                        ),
                      if(widget.highlightShape.value != null)
                        Positioned.fill(
                          child: _MapHighlightOverlay(
                            shapes: [
                              widget.highlightShape.value!
                            ],
                          )
                        ),
                    ],
                  );
                }
              );
            }
          ),
        );
      }
    );
  }

  void onMapMessage(SessionMessage m) {
    if(m is SessionEntityPositionStatusMessage) {
      var i = widget.map.items[m.entityId];
      if(i == null) return;
      i.x = m.x;
      i.y = m.y;
      widget.map.distances.updateFrom(i);
    }
    else if(m is SessionEntityMapDeployMessage) {
      widget.map.items[m.item.id] = m.item;
      widget.map.distances.updateFrom(m.item);
    }
    else if(m is SessionEntityMapRemoveMessage) {
      if(widget.map.items.containsKey(m.entityId)) {
        widget.map.removeItem(widget.map.items[m.entityId]!);
      }
    }
    else if(m is SessionEntityMapSetVisibility) {
      var item = widget.map.items[m.entityId];
      if(item == null) return;

      if(m.visibility) {
        if(m.clientUuid != null) {
          item.setVisibleTo(m.clientUuid!);
        }
        else {
          // Reveal the item to all
          item.setVisibleToAll();
        }
      }
      else {
        if(m.clientUuid != null) {
          // Hide from this client only
          item.setHiddenFrom(m.clientUuid!);
        }
        else {
          // Hide from all but master
          if(GameSession.instance?.master != null) {
            item.setHiddenFromAll(GameSession.instance!.master!);
          }
          else {
            item.setHiddenFromAll(SessionMessageBusClient.instance!.uuid);
          }
        }
      }
    }
  }
}

class _MovementPathPainter extends CustomPainter {
  _MovementPathPainter({ required this.path });

  final MovementPath path;

  @override
  void paint(Canvas canvas, Size size) {
    var painter = Paint()
      ..color = Colors.blue
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    for(var segment in path.segments) {
      canvas.drawLine(segment.start, segment.end, painter);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

class _MapHighlightOverlay extends SingleChildRenderObjectWidget {
  const _MapHighlightOverlay({ required this.shapes });

  final List<MapHighlightShape> shapes;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMapHighlightOverlay(
        shapes: shapes,
      );

  @override
  void updateRenderObject(
      BuildContext context,
      _RenderMapHighlightOverlay renderObject
      ) {
    renderObject.shapes = shapes;
  }
}

class _RenderMapHighlightOverlay extends RenderBox {
  _RenderMapHighlightOverlay({
    required List<MapHighlightShape> shapes,
  })
      : _shapes = shapes;

  List<MapHighlightShape> _shapes;
  List<MapHighlightShape> get shapes => _shapes;
  set shapes(List<MapHighlightShape> s) {
    if(s == _shapes) return;
    _shapes = s;
    for (var shape in _shapes) {
      shape.onShapeChange = _onShapeChanged;
    }
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final size = this.size;
    final paint = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.fill;
    final path = Path()
      ..addRect(Rect.fromLTWH(offset.dx, offset.dy, size.width, size.height));

    for(var s in _shapes) {
      s.draw(path, offset);
    }

    path.fillType = PathFillType.evenOdd;
    canvas.drawPath(path, paint);
  }

  @override
  bool hitTest(BoxHitTestResult result, { required Offset position }) {
    for(var s in _shapes) {
      if(s.contains(position)) {
        return false;
      }
    }

    return true;
  }

  void _onShapeChanged() => markNeedsPaint();
}