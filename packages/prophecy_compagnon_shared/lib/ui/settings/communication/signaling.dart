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

import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/settings/communication.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';
import 'package:prophecy_compagnon_shared/ui/settings/communication/signaling_firebase.dart';

class SettingsCommunicationSignalingWidget extends StatefulWidget {
  const SettingsCommunicationSignalingWidget({
    super.key,
  });

  @override
  State<SettingsCommunicationSignalingWidget> createState() => _SettingsCommunicationSignalingWidgetState();
}

class _SettingsCommunicationSignalingWidgetState extends State<SettingsCommunicationSignalingWidget> {
  late CommunicationSettings clone;

  @override
  void initState() {
    super.initState();

    clone =
      (AppSettings.instance?.communication.clone() as CommunicationSettings?)
      ?? CommunicationSettings();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.0,
      children: [
        Text(
          'Signalisation',
          style: theme.textTheme.headlineSmall,
        ),
        Row(
          spacing: 12.0,
          children: [
            Text(
              'Type de serveur',
            ),
            Expanded(
              child: DropdownMenuFormField(
                textStyle: theme.textTheme.bodySmall,
                expandedInsets: EdgeInsets.zero,
                inputDecorationTheme: const InputDecorationTheme(
                  border: OutlineInputBorder(),
                  isCollapsed: true,
                  constraints: BoxConstraints(maxHeight: 36.0),
                  contentPadding: EdgeInsets.all(12.0),
                ),
                initialSelection: clone.signalingServerType,
                dropdownMenuEntries: SettingsCommunicationSignalingServerType
                  .values
                  .map(
                    (SettingsCommunicationSignalingServerType t) =>
                      DropdownMenuEntry(value: t, label: t.label)
                  )
                  .toList(),
                onSelected: (SettingsCommunicationSignalingServerType? t) {
                  if(t == null) return;
                  setState(() {
                    clone.signalingServerType = t;
                  });
                },
                validator: (SettingsCommunicationSignalingServerType? t) {
                  if(t == null) return 'Valeur invalide';
                  return null;
                },
                onSaved: (SettingsCommunicationSignalingServerType? t) {
                  AppSettings.instance!.communication.signalingServerType =
                      clone.signalingServerType;
                  if(clone.signalingServerType == SettingsCommunicationSignalingServerType.none) {
                    AppSettings.instance!.communication.signalingServerOptions =
                        null;
                  }
                  // TODO
                },
              ),
            )
          ],
        ),
        if(clone.signalingServerType == SettingsCommunicationSignalingServerType.firebase)
          SettingsCommunicationSignalingFirebaseWidget(),
      ],
    );
  }
}