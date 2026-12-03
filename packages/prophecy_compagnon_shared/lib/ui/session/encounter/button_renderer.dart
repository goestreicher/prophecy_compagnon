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
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/initializers/action_initializer.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/entity_action.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';

class ActionConfigurationButtonRenderer extends StatelessWidget {
  const ActionConfigurationButtonRenderer({
    super.key,
    required this.action,
    required this.initializer,
    required this.actionBuildContext,
  });

  final SessionEncounterEntityAction action;
  final ActionInitializer initializer;
  final BuildContext actionBuildContext;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        try {
          await initializer.plan(actionBuildContext, action);
        }
        on SessionMessageBusClientException catch(e) {
          if(context.mounted) {
            displayErrorDialog(
              context,
              'SessionMessageBusClient exception',
              e.message
            );
          }
        }
        on ActionInitializerException catch(e) {
          if(context.mounted) {
            displayErrorDialog(
              context,
              e.title,
              e.message
            );
          }
        }
      },
      icon: Icon(initializer.icon),
      iconSize: 18.0,
      padding: const EdgeInsets.all(4.0),
      constraints: const BoxConstraints(),
      tooltip: initializer.name,
    );
  }
}