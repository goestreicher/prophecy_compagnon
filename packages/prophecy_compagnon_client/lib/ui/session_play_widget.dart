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
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/ui/session/board/item_widget.dart';

class SessionPlayWidget extends StatelessWidget {
  const SessionPlayWidget({
    super.key,
    required this.messageBus,
  });

  final SessionMessageBusClient messageBus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 30, 31, 34),
            ),
            child: ListenableBuilder(
                listenable: messageBus.session!.board,
                builder: (BuildContext context, Widget? child) {
                  if(messageBus.session!.board.selected == null) {
                    return SizedBox.expand();
                  }
                  else {
                    return SessionBoardItemWidget(
                      item: messageBus.session!.board.elementAt(messageBus.session!.board.selected!),
                    );
                  }
                }
            ),
          ),
        ),
      ],
    );
  }
}