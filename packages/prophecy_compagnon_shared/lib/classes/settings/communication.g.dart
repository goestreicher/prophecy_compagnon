// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'communication.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsCommunicationIceServer _$SettingsCommunicationIceServerFromJson(
  Map<String, dynamic> json,
) => SettingsCommunicationIceServer(
  url: json['url'] as String,
  username: json['username'] as String?,
  credential: json['credential'] as String?,
);

Map<String, dynamic> _$SettingsCommunicationIceServerToJson(
  SettingsCommunicationIceServer instance,
) => <String, dynamic>{
  'url': instance.url,
  'username': ?instance.username,
  'credential': ?instance.credential,
};

CommunicationSettings _$CommunicationSettingsFromJson(
  Map<String, dynamic> json,
) => CommunicationSettings(
  signalingServerType:
      $enumDecodeNullable(
        _$SettingsCommunicationSignalingServerTypeEnumMap,
        json['signaling_server_type'],
      ) ??
      SettingsCommunicationSignalingServerType.none,
  iceServers:
      (json['ice_servers'] as List<dynamic>?)
          ?.map(
            (e) => SettingsCommunicationIceServer.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList() ??
      const <SettingsCommunicationIceServer>[],
);

Map<String, dynamic> _$CommunicationSettingsToJson(
  CommunicationSettings instance,
) => <String, dynamic>{
  'signaling_server_type':
      _$SettingsCommunicationSignalingServerTypeEnumMap[instance
          .signalingServerType]!,
  'ice_servers': instance.iceServers.map((e) => e.toJson()).toList(),
};

const _$SettingsCommunicationSignalingServerTypeEnumMap = {
  SettingsCommunicationSignalingServerType.none: 'none',
  SettingsCommunicationSignalingServerType.firebase: 'firebase',
};
