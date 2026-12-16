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
import 'package:prophecy_compagnon_mj/ui/session/board/item_picker.dart';
import 'package:prophecy_compagnon_shared/classes/player_character.dart';
import 'package:prophecy_compagnon_shared/classes/scenario/scenario_encounter.dart';
import 'package:prophecy_compagnon_shared/classes/session/board/board.dart';
import 'package:prophecy_compagnon_shared/classes/session/board/item.dart';
import 'package:prophecy_compagnon_shared/classes/session/board/item_map.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/action/start_pc_review.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';

class StartEncounterResult {
  StartEncounterResult({
    this.map,
    required this.encounter,
  });

  final SessionBoardItemMap? map;
  final SessionEncounter encounter;
}

class StartEncounterManager {
  StartEncounterManager({
    required this.session,
    required this.scenarioEncounter,
    required this.context,
  });

  final GameSession session;
  final ScenarioEncounter scenarioEncounter;
  final BuildContext context;

  Future<bool> start() async {
    var mapResult = await showDialog<_SelectMapDialogResult>(
      context: context,
      builder: (BuildContext context) =>
          _SelectMapDialog(board: session.board),
    );
    if(!context.mounted) return false;
    // TODO: mapResult can be null, in which case no map will be pushed
    // TODO: In that case, how to manage the board and the thumbnail?
    if(mapResult == null) return false;

    var messageBus = SessionMessageBusClient.instance;
    if(messageBus == null) {
      await displayErrorDialog(
        context,
        "Pas de connexion au bus de messages",
        "Aucune instance du bus de message n'a été trouvée, impossible de lancer la rencontre",
      );
      return false;
    }

    var reviewResponse = await messageBus.publishAndWaitForResponse(
      SessionStartPlayerCharacterReview(
        destination: SessionMessage.masterIdentifier,
      ),
    );
    if(!context.mounted) return false;

    if(reviewResponse.status != SessionMessageResponseStatus.accepted) {
      await displayErrorDialog(
        context,
        "Revue non acceptée",
        "La revue des personnage n'a pas été acceptée (statut "
        "${reviewResponse.status}), la rencontre est abandonnée",
      );
      return false;
    }

    if(reviewResponse is! SessionPlayerCharacterReviewResponse) {
      await displayErrorDialog(
        context,
        "Revue abandonnée",
        "La réponse à la revue des personnage n'est pas valide (type "
        "${reviewResponse.runtimeType}), la rencontre est abandonnée",
      );
      return false;
    }

    if(reviewResponse.selected.isEmpty) {
      await displayErrorDialog(
        context,
        "Aucun personnage sélectionné",
        "Aucun personnage n'a été sélectionné, la rencontre est abandonnée",
      );
      return false;
    }

    var selectedCharacters = reviewResponse.selected
      .map((String uuid) => session.entity(uuid) as PlayerCharacter)
      .toList();
    session.encounter.value = await scenarioEncounter.instantiate(
      characters: selectedCharacters,
    );

    if(mapResult.map != null) {
      mapResult.map!.encounter = session.encounter.value;
      session.board.push(mapResult.map!);
    }

    return true;
  }
}

class _SelectMapDialogResult {
  const _SelectMapDialogResult({ this.reference, this.map });

  final String? reference;
  final SessionBoardItemMap? map;
}

class _SelectMapDialog extends StatefulWidget {
  const _SelectMapDialog({ required this.board });

  final SessionGameBoard board;

  @override
  State<_SelectMapDialog> createState() => _SelectMapDialogState();
}

class _SelectMapDialogState extends State<_SelectMapDialog> {
  bool useBoardMap = false;
  _SelectMapDialogResult? result;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Sélectionner la carte de la rencontre'),
      content: SizedBox(
          width: 600,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16.0,
            children: [
              Row(
                spacing: 12.0,
                children: [
                  Switch(
                    value: useBoardMap,
                    onChanged: (bool v) {
                      setState(() {
                        useBoardMap = v;
                        result = null;
                      });
                    },
                  ),
                  const Text('Utiliser une carte du plateau'),
                ],
              ),
              if(useBoardMap)
                DropdownMenu<String>(
                  requestFocusOnTap: true,
                  label: const Text('Nom de la carte'),
                  inputDecorationTheme: const InputDecorationTheme(
                    border: OutlineInputBorder(),
                  ),
                  expandedInsets: EdgeInsets.zero,
                  dropdownMenuEntries: widget.board
                    .whereType<SessionBoardItemMap>()
                    .map((SessionBoardItem i) => DropdownMenuEntry(value: i.title, label: i.title))
                    .toList(),
                  onSelected: (String? ref) {
                    setState(() {
                      if(ref == null) {
                        result = null;
                      }
                      else {
                        result = _SelectMapDialogResult(reference: ref);
                      }
                    });
                  }
                ),
              if(!useBoardMap)
                SessionBoardItemPickerWidget(
                  onItemPicked: (SessionBoardItem? i) {
                    if(i is SessionBoardItemMap) {
                      setState(() {
                        result = _SelectMapDialogResult(map: i);
                      });
                    }
                    else {
                      setState(() {
                        result = null;
                      });
                    }
                  },
                  isMap: true,
                ),
            ],
          )
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: result == null ? null : () {
            Navigator.of(context, rootNavigator: true).pop(result);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          child: const Text('OK'),
        ),
      ]
    );
  }
}