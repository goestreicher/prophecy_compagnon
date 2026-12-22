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
import 'package:prophecy_compagnon_shared/classes/session/board/item_map.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter.dart';
import 'package:prophecy_compagnon_shared/ui/colors.dart';
import 'package:prophecy_compagnon_shared/ui/session/board/map_action_widget.dart';
import 'package:prophecy_compagnon_shared/ui/session/board/map_view_widget.dart';
import 'package:prophecy_compagnon_shared/ui/session/encounter/encounter_management_widget.dart';
import 'package:prophecy_compagnon_shared/ui/session/encounter/map_deployment_widget.dart';

class SessionBoardItemMapWidget extends StatelessWidget {
  const SessionBoardItemMapWidget({
    super.key,
    required this.map,
  });

  final SessionBoardItemMap map;

  @override
  Widget build(BuildContext context) {
    var messageBus = SessionMessageBusClient.instance!;
    Widget mapWidget;
    Widget? rightSide;

    if(messageBus.isMaster) {
      mapWidget = MapActionWidget(
        map: map
      );

      rightSide = Container(
        width: 300,
        decoration: BoxDecoration(
          color: sessionBoardItemMapRightSideBackgroundColor,
        ),
        child: Align(
          alignment: Alignment.topLeft,
          child: ListenableBuilder(
            listenable: messageBus.session!.encounter,
            builder: (BuildContext context, Widget? child) {
              if(messageBus.session!.encounter.value != null) {
                return EncounterManagementWidget(
                  session: messageBus.session!,
                  map: map,
                );
              }
              else {
                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: MapDeploymentWidget(
                    map: map,
                    pcs: messageBus.session!.table.players,
                    onCreateEncounter:
                      messageBus.session!.encounter.value != null
                        ? null
                        : (SessionEncounter encounter)
                      {
                        map.encounter = encounter;
                        messageBus.session!.encounter.value = encounter;
                      },
                  ),
                );
              }
            }
          ),
        ),
      );
    }
    else {
      mapWidget = MapViewWidget(
        map: map,
        currentMovement: ValueNotifier(null),
        highlightShape: ValueNotifier(null),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: mapWidget,
        ),
        ?rightSide,
      ],
    );
  }
}