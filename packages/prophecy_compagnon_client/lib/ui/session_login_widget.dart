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
import 'package:prophecy_compagnon_client/classes/session/clients/session_message_bus_webrtc_client.dart';
import 'package:prophecy_compagnon_client/ui/settings_unconnected.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';

class SessionLoginWidget extends StatefulWidget {
  const SessionLoginWidget({
    super.key,
    required this.onConnected,
    this.disconnectCallback,
  });

  final void Function(SessionMessageBusClient) onConnected;
  final void Function()? disconnectCallback;

  @override
  State<SessionLoginWidget> createState() => _SessionLoginWidgetState();
}

class _SessionLoginWidgetState extends State<SessionLoginWidget> {
  final TextEditingController sessionUuidController = TextEditingController();
  final TextEditingController displayNameController = TextEditingController();
  bool attemptingConnection = false;

  Future<void> connect() async {
    var client = SessionMessageBusWebRtcClient(
      sessionUuid: sessionUuidController.text,
      displayName: displayNameController.text,
      onDisconnected: widget.disconnectCallback,
    );

    try {
      setState(() {
        attemptingConnection = true;
      });
      var session = await client.connect({});
      if(!context.mounted) return;
      if(session != null) {
        widget.onConnected(client);
      }
      setState(() {
        attemptingConnection = false;
      });
    }
    on SessionMessageBusClientException catch(e) {
      setState(() {
        attemptingConnection = false;
      });

      if(!context.mounted) return;
      await showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('Erreur de connexion'),
          content: Text(
            "Impossible de se connecter :\n${e.toString()}"
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
              },
              child: const Text('OK'),
            )
          ]
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12.0,
            children: [
              TextField(
                controller: sessionUuidController,
                decoration: InputDecoration(
                  label: const Text('ID de session'),
                ),
                onChanged: (String? v) {
                  setState(() {
                    // no-op to redraw the connection button
                  });
                },
              ),
              TextField(
                controller: displayNameController,
                decoration: InputDecoration(
                  label: const Text('Nom ou Pseudo'),
                ),
                onChanged: (String? v) {
                  setState(() {
                    // no-op to redraw the connection button
                  });
                },
                onSubmitted:
                  attemptingConnection
                      || sessionUuidController.text.isEmpty
                      || displayNameController.text.isEmpty
                      ? null
                      : (String? v) => connect(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 16.0,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      await showDialog(
                        context: context,
                        builder: (BuildContext context) => SettingsUnconnected(),
                      );
                    },
                    icon: Icon(Icons.settings),
                    label: const Text('Réglages'),
                  ),
                  ElevatedButton.icon(
                    onPressed:
                        attemptingConnection
                        || sessionUuidController.text.isEmpty
                        || displayNameController.text.isEmpty
                            ? null
                            : connect,
                    icon: Icon(Icons.power),
                    label: const Text('Connexion'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}