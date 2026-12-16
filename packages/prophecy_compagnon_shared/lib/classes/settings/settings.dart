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
import 'package:prophecy_compagnon_shared/classes/settings/communication.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings_base.dart';
import 'package:prophecy_compagnon_shared/classes/storage/storable.dart';
import 'package:uuid/uuid.dart';

part 'settings.g.dart';

class AppSettingsStore extends JsonStoreAdapter<AppSettings> {
  @override
  String storeCategory() => 'settings';

  @override
  String key(AppSettings object) => 'value';

  @override
  Future<AppSettings> fromJsonRepresentation(Map<String, dynamic> j) async =>
      _$AppSettingsFromJson(j);

  @override
  Future<Map<String, dynamic>> toJsonRepresentation(AppSettings object) async =>
      _$AppSettingsToJson(object);
}

@JsonSerializable()
class AppSettings extends AppSettingsBase {
  static AppSettings? instance;

  static Future<void> init() async {
    instance = await AppSettingsStore().get('value') ?? AppSettings(
      communication: CommunicationSettings(),
    );
  }

  AppSettings({
    required this.communication,
  })
    : runUuid = Uuid().v4().toString();

  @JsonKey(includeFromJson: false, includeToJson: false)
    String runUuid;
  CommunicationSettings communication;

  @override
  AppSettingsBase clone() {
    return AppSettings(
      communication: (communication.clone() as CommunicationSettings),
    )
    ..runUuid = runUuid;
  }

  @override
  Future<void> apply() async {
    await communication.apply();
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AppSettingsToJson(this);
}