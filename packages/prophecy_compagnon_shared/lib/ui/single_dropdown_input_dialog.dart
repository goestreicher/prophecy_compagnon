/*
 * Copyright (C) 2024-2026 Grégory Oestreicher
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

class SingleDropdownInputDialogEntry {
  SingleDropdownInputDialogEntry({
    required this.label,
    required this.data,
  });

  final String label;
  final dynamic data;
}

class SingleDropdownInputDialog extends StatefulWidget {
  const SingleDropdownInputDialog({
    super.key,
    required this.title,
    required this.label,
    required this.entries,
  });

  final String title;
  final String label;
  final List<SingleDropdownInputDialogEntry> entries;

  @override
  State<SingleDropdownInputDialog> createState() => _SingleDropdownInputDialogState();
}

class _SingleDropdownInputDialogState extends State<SingleDropdownInputDialog> {
  dynamic selected;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownMenu(
              dropdownMenuEntries: widget.entries
                .map(
                  (SingleDropdownInputDialogEntry e) => DropdownMenuEntry(
                    value: e.data,
                    label: e.label
                  )
                ).toList(),
              requestFocusOnTap: true,
              label: Text(widget.label),
              expandedInsets: EdgeInsets.zero,
              onSelected: (dynamic d) {
                setState(() {
                  selected = d;
                });
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 12.0),
                  ElevatedButton(
                    onPressed: selected == null ? null : () {
                      Navigator.of(context).pop(selected);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                    child: const Text('OK'),
                  )
                ],
              )
            )
          ],
        ),
      ),
    );
  }
}