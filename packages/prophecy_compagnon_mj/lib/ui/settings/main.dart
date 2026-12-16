/*
 * Copyright (C) 2025-2026 Grégory Oestreicher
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
import 'package:prophecy_compagnon_shared/ui/settings/communication.dart';
import 'package:prophecy_compagnon_shared/ui/settings/export.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';
import 'package:restart_app/restart_app.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({ super.key });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: AlignmentGeometry.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8.0, 12.0, 8.0, 0.0),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 600,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    spacing: 16.0,
                    children: [
                      SettingsCommunicationWidget(),
                      Divider(),
                      SettingsExportWidget(
                        exportPrefix: 'prophecy-compagnon-mj',
                        onRestored: () async {
                          await Restart.restartApp();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 16.0,
          right: 16.0,
          child: IconButton.filled(
            icon: const Icon(Icons.save),
            padding: const EdgeInsets.all(12.0),
            tooltip: 'Sauvegarder',
            onPressed: () async {
              if(formKey.currentState!.validate()) {
                formKey.currentState!.save();
                await AppSettingsStore().save(AppSettings.instance!);
                await Restart.restartApp();
              }
            },
          )
        )
      ],
    );
  }
}