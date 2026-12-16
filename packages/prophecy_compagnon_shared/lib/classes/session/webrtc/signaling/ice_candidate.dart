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
import 'package:uuid/uuid.dart';

part 'ice_candidate.g.dart';

@JsonSerializable()
class WebRtcSignalingIceCandidate {
  WebRtcSignalingIceCandidate({
    String? uuid,
    this.candidate,
    this.sdpMid,
    this.sdpMLineIndex,
    this.usernameFragment,
  })
    : uuid = uuid ?? Uuid().v4().toString();

  factory WebRtcSignalingIceCandidate.fromRTCIceCandidate(RTCIceCandidate c) =>
      WebRtcSignalingIceCandidate(
        candidate: c.candidate,
        sdpMid: c.sdpMid,
        sdpMLineIndex: c.sdpMLineIndex,
        usernameFragment: c.usernameFragment,
      );

  RTCIceCandidate toRTCIceCandidate() =>
      RTCIceCandidate(
        candidate,
        sdpMid,
        sdpMLineIndex,
        usernameFragment: usernameFragment,
      );

  final String uuid;
  @JsonKey(includeIfNull: false)
    final String? candidate;
  @JsonKey(includeIfNull: false)
    final String? sdpMid;
  @JsonKey(includeIfNull: false)
    final int? sdpMLineIndex;
  @JsonKey(includeIfNull: false)
    final String? usernameFragment;

  factory WebRtcSignalingIceCandidate.fromJson(Map<String, dynamic> json) =>
      _$WebRtcSignalingIceCandidateFromJson(json);

  Map<String, dynamic> toJson() =>
      _$WebRtcSignalingIceCandidateToJson(this);
}