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

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/storage/storage.dart';

class SettingsExportWidget extends StatelessWidget {
  const SettingsExportWidget({
    super.key,
    required this.exportPrefix,
    required this.onRestored,
  });

  final String exportPrefix;
  final void Function() onRestored;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      spacing: 16.0,
      children: [
        Text(
          'Export & Import',
          style: theme.textTheme.headlineMedium,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16.0,
          children: [
            ElevatedButton.icon(
              label: const Text('Exporter les données'),
              icon: Icon(Icons.download),
              onPressed: () async {
                await FilePicker.saveFile(
                  fileName: '$exportPrefix-export.zip',
                  bytes: await DataStorage.instance.export(),
                );
              },
            ),
            ElevatedButton.icon(
              label: const Text('Importer une sauvegarde'),
              icon: Icon(Icons.publish),
              onPressed: () async {
                var result = await FilePicker.pickFile(
                  type: FileType.custom,
                  allowedExtensions: ['zip'],
                );
                if(!context.mounted) return;
                if(result == null) return;

                await DataStorage.instance.import(await result.readAsBytes());
                onRestored();
              },
            ),
          ],
        ),
      ],
    );
  }
}