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
import 'package:prophecy_compagnon_shared/classes/creature.dart';
import 'package:prophecy_compagnon_shared/classes/encounter_entity_factory.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/entity_instance.dart';
import 'package:prophecy_compagnon_shared/classes/non_player_character.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';
import 'package:prophecy_compagnon_shared/ui/num_input_widget.dart';

class MapAddNpcSelectionDialog extends StatefulWidget {
  const MapAddNpcSelectionDialog({
    super.key,
  });

  @override
  State<MapAddNpcSelectionDialog> createState() => _MapAddNpcSelectionDialogState();
}

class _MapAddNpcSelectionDialogState extends State<MapAddNpcSelectionDialog> {
  _AddNpcSelectionType? selectedType;
  final Map<_AddNpcSelectionType, List<_AddNpcSelectionEntry>> entries =
  <_AddNpcSelectionType, List<_AddNpcSelectionEntry>>{};
  late Future<void> loadEntriesFuture;
  String? selectedId;
  int count = 1;

  @override
  void initState() {
    super.initState();

    loadEntriesFuture = loadEntriesForSelectedType();
  }

  Future<void> loadEntriesForSelectedType() async {
    if(selectedType == null) {
      return;
    }

    if(entries.containsKey(selectedType!) && entries[selectedType]!.isNotEmpty) {
      return;
    }

    entries[selectedType!] = <_AddNpcSelectionEntry>[];
    switch(selectedType!) {
      case _AddNpcSelectionType.character:
        for(var summ in await NonPlayerCharacterSummary.getAll()) {
          entries[selectedType!]!.add(
            _AddNpcSelectionEntry(label: summ.name, id: summ.id)
          );
        }
      case _AddNpcSelectionType.creature:
        for(var summ in await CreatureSummary.getAll()) {
          entries[selectedType!]!.add(
            _AddNpcSelectionEntry(label: summ.name, id: summ.id)
          );
        }
    }

    entries[selectedType!]?.sort((a, b) => a.label.compareTo(b.label));
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Sélectionner le PNJ'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12.0,
          children: [
            DropdownMenu<_AddNpcSelectionType>(
              requestFocusOnTap: true,
              label: const Text('Type de PNJ'),
              inputDecorationTheme: const InputDecorationTheme(
                border: OutlineInputBorder(),
              ),
              expandedInsets: EdgeInsets.zero,
              dropdownMenuEntries: [
                DropdownMenuEntry(
                  value: _AddNpcSelectionType.character,
                  label: 'Personnage',
                ),
                DropdownMenuEntry(
                  value: _AddNpcSelectionType.creature,
                  label: 'Créature',
                ),
              ],
              onSelected: (_AddNpcSelectionType? type) {
                if(type == selectedType) return;

                setState(() {
                  selectedType = type;
                  loadEntriesFuture = loadEntriesForSelectedType();
                  selectedId = null;
                });
              },
            ),
            Row(
              spacing: 12.0,
              children: [
                SizedBox(
                  width: 70,
                  child: NumIntInputWidget(
                    collapsed: false,
                    initialValue: count,
                    minValue: 1,
                    maxValue: 99,
                    onChanged: (int v) {
                      count = v;
                    }
                  ),
                ),
                Expanded(
                  child: FutureBuilder(
                    future: loadEntriesFuture,
                    builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
                      if(snapshot.hasError) {
                        return const Text('Erreur de chargement');
                      }

                      var menuEntries = <DropdownMenuEntry<String>>[];
                      if(selectedType != null) {
                        for(var e in (entries[selectedType!] ?? <_AddNpcSelectionEntry>[])) {
                          menuEntries.add(
                            DropdownMenuEntry(value: e.id, label: e.label)
                          );
                        }
                      }

                      return DropdownMenu<String>(
                        enabled: selectedType != null,
                        requestFocusOnTap: true,
                        label: const Text('PNJ'),
                        inputDecorationTheme: const InputDecorationTheme(
                          border: OutlineInputBorder(),
                        ),
                        menuHeight: 250,
                        expandedInsets: EdgeInsets.zero,
                        trailingIcon: snapshot.connectionState == ConnectionState.waiting
                            ? const CircularProgressIndicator(
                                constraints: BoxConstraints(minWidth: 24.0, minHeight: 24.0),
                              )
                            : null,
                        dropdownMenuEntries: menuEntries,
                        enableFilter: true,
                        filterCallback: (List<DropdownMenuEntry<String>> entries, String filter) {
                          var f = filter.trim().toLowerCase();
                          if(f.isEmpty) {
                            return entries;
                          }

                          return entries
                            .where((DropdownMenuEntry<String> e) =>
                              e.label.toLowerCase().contains(f)
                            ).toList();
                        },
                        onSelected: (String? id) {
                          setState(() {
                            selectedId = id;
                          });
                        },
                      );
                    }
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: selectedId == null ? null : () async {
            EncounterEntityModel? model;
            switch(selectedType!) {
              case _AddNpcSelectionType.character:
                model = await NonPlayerCharacter.get(selectedId!);
              case _AddNpcSelectionType.creature:
                model = await Creature.get(selectedId!);
            }
            if(!context.mounted) return;
            if(model == null) {
              displayErrorDialog(
                context,
                'PNJ non trouvé',
                "Le PNJ sélectionné n'a pas pu être instancié"
              );
              return;
            }

            var existing = GameSession.instance!.entities
              .where((EntityInstance i) => i.model?.id == (model as EntityBase).id);

            Navigator.of(context, rootNavigator: true).pop(
              await model.instantiate(count: count, first: existing.length)
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

enum _AddNpcSelectionType {
  character,
  creature,
}

class _AddNpcSelectionEntry {
  const _AddNpcSelectionEntry({
    required this.label,
    required this.id,
  });

  final String label;
  final String id;
}