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

import 'dart:ui';

abstract class MapHighlightShape {
  MapHighlightShape({
    required Offset position,
  })
      : _position = position;

  Offset _position;
  void Function()? onShapeChange;

  Offset get position => _position;
  set position(Offset newPosition) {
    _position = newPosition;
    onShapeChange?.call();
  }

  void draw(Path path, Offset offset);
  bool contains(Offset position);
}

class MapHighlightShapeCircle extends MapHighlightShape {
  MapHighlightShapeCircle({
    required super.position,
    required double radius,
  })
      : _radius = radius;

  double _radius;
  double get radius => _radius;
  set radius(double newRadius) {
    _radius = newRadius;
    onShapeChange?.call();
  }

  Offset? drawOffset;

  @override
  void draw(Path path, Offset offset) {
    path.addOval(_rect(offset: offset));
  }

  @override
  bool contains(Offset position) => _rect().contains(position);

  Rect _rect({ Offset? offset }) => Rect.fromCircle(
    center: position + (offset ?? Offset.zero),
    radius: _radius,
  );
}