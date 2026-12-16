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

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/session/webrtc/signaling/utils.dart';

part 'join_request.g.dart';

@JsonSerializable()
class WebRtcSignalingJoinRequest {
  WebRtcSignalingJoinRequest({
    required this.clientUuid,
    required this.displayName,
    required this.offer,
  });

  final String clientUuid;
  final String displayName;
  @JsonKey(
      fromJson: createRTCSessionDescriptionFromJson,
      toJson: convertRTCSessionDescriptionToJson
    )
    final RTCSessionDescription offer;

  factory WebRtcSignalingJoinRequest.fromJson(Map<String, dynamic> json) =>
      _$WebRtcSignalingJoinRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$WebRtcSignalingJoinRequestToJson(this);
}