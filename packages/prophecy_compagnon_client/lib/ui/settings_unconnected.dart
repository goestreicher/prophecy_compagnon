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
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';
import 'package:prophecy_compagnon_shared/ui/settings/communication.dart';
import 'package:prophecy_compagnon_shared/ui/settings/export.dart';
import 'package:restart_app/restart_app.dart';

class SettingsUnconnected extends StatefulWidget {
  const SettingsUnconnected({
    super.key,
  });

  @override
  State<SettingsUnconnected> createState() => _SettingsUnconnectedState();
}

class _SettingsUnconnectedState extends State<SettingsUnconnected> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Réglages'),
      content: SingleChildScrollView(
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
                  exportPrefix: 'prophecy-compagnon-client',
                  onRestored: () async {
                    await Restart.restartApp();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () async {
            if(formKey.currentState!.validate()) {
              formKey.currentState!.save();
              await AppSettingsStore().save(AppSettings.instance!);
              await Restart.restartApp();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          child: const Text('Sauvegarder'),
        ),
      ],
    );
  }
}