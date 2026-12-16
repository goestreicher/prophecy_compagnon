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

import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/settings/communication/signaling_server_options.dart';
import 'package:prophecy_compagnon_shared/classes/settings/communication/signaling_server_options_firebase.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings_base.dart';

part 'communication.g.dart';

enum SettingsCommunicationSignalingServerType {
  none(label: "Aucun"),
  firebase(label: "Firebase"),
  ;

  final String label;

  const SettingsCommunicationSignalingServerType({ required this.label });
}

@JsonSerializable()
class SettingsCommunicationIceServer {
  SettingsCommunicationIceServer({
    required this.url,
    this.username,
    this.credential,
  });

  String url;
  @JsonKey(includeIfNull: false)
    String? username;
  @JsonKey(includeIfNull: false)
    String? credential;

  SettingsCommunicationIceServer clone() {
    return SettingsCommunicationIceServer(
      url: url,
      username: username,
      credential: credential,
    );
  }

  factory SettingsCommunicationIceServer.fromJson(Map<String, dynamic> json) =>
      _$SettingsCommunicationIceServerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$SettingsCommunicationIceServerToJson(this);
}

@JsonSerializable()
class CommunicationSettings extends AppSettingsBase {
  CommunicationSettings({
    this.signalingServerType = SettingsCommunicationSignalingServerType.none,
    this.signalingServerOptions,
    this.iceServers = const <SettingsCommunicationIceServer>[],
  });

  SettingsCommunicationSignalingServerType signalingServerType;
  @JsonKey(includeFromJson: false, includeToJson: false)
    SettingCommunicationSignalingServerOptions? signalingServerOptions;
  List<SettingsCommunicationIceServer> iceServers;

  @override
  AppSettingsBase clone() {
    return CommunicationSettings(
      signalingServerType: signalingServerType,
      signalingServerOptions: signalingServerOptions?.clone(),
      iceServers: iceServers
          .map((SettingsCommunicationIceServer s) => s.clone())
          .toList(),
    );
  }

  @override
  Future<void> apply() async {
    await signalingServerOptions?.apply();
  }

  factory CommunicationSettings.fromJson(Map<String, dynamic> json) {
    var ret = _$CommunicationSettingsFromJson(json);

    switch(ret.signalingServerType) {
      case SettingsCommunicationSignalingServerType.none:
        break;
      case SettingsCommunicationSignalingServerType.firebase:
        ret.signalingServerOptions = SignalingServerOptionsFirebase.fromJson(
          json['signaling_server_options']!
        );
    }

    return ret;
  }

  Map<String, dynamic> toJson() {
    var ret = _$CommunicationSettingsToJson(this);
    
    if(signalingServerOptions != null) {
      ret['signaling_server_options'] = signalingServerOptions!.toJson();
    }

    return ret;
  }
}