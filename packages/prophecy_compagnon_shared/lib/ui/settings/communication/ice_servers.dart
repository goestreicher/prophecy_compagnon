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
import 'package:prophecy_compagnon_shared/classes/settings/communication.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';

class SettingsCommunicationIceServers extends StatefulWidget {
  const SettingsCommunicationIceServers({
    super.key,
  });

  @override
  State<SettingsCommunicationIceServers> createState() => _SettingsCommunicationIceServersState();
}

class _SettingsCommunicationIceServersState extends State<SettingsCommunicationIceServers> {
  List<SettingsCommunicationIceServer> servers =
      <SettingsCommunicationIceServer>[];

  @override
  void initState() {
    super.initState();

    servers.addAll(
      AppSettings.instance?.communication.iceServers
        ?? <SettingsCommunicationIceServer>[]
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16.0,
      children: [
        Text(
          'Serveurs ICE',
          style: theme.textTheme.headlineSmall,
        ),
        for(var server in servers)
          _IceServerDisplayWidget(
            server: server,
            onDelete: () {
              setState(() {
                servers.remove(server);
              });
            },
          ),
        _IceServerCreateWidget(
          onAdded: (SettingsCommunicationIceServer s) {
            setState(() {
              servers.add(s);
            });
          },
          onSaved: () {
            AppSettings.instance!.communication.iceServers = servers;
          }
        )
      ],
    );
  }
}

class _IceServerDisplayWidget extends StatelessWidget {
  const _IceServerDisplayWidget({
    required this.server,
    required this.onDelete,
  });

  final SettingsCommunicationIceServer server;
  final void Function() onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12.0,
      children: [
        IconButton(
          onPressed: onDelete,
          icon: Icon(Icons.delete),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8.0,
          children: [
            Text(
              'URL : ${server.url}',
            ),
            Text(
              'Utilisateur : ${server.username ?? "Aucun"} - Credential : ${server.credential != null ? "******" : "Aucun"}',
            ),
          ],
        ),
      ],
    );
  }
}

class _IceServerCreateWidget extends StatefulWidget {
  const _IceServerCreateWidget({
    required this.onAdded,
    required this.onSaved,
  });

  final void Function(SettingsCommunicationIceServer) onAdded;
  final void Function() onSaved;

  @override
  State<_IceServerCreateWidget> createState() => _IceServerCreateWidgetState();
}

class _IceServerCreateWidgetState extends State<_IceServerCreateWidget> {
  final TextEditingController urlController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController credentialController = TextEditingController();
  bool obscureCredential = true;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.black26),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 8.0,
          children: [
            Row(
              spacing: 12.0,
              children: [
                Text(
                  'URL'
                ),
                Expanded(
                  child: TextFormField(
                    controller: urlController,
                    style: theme.textTheme.bodySmall,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isCollapsed: true,
                      contentPadding: EdgeInsets.all(12.0),
                    ),
                    onChanged: (String? v) {
                      setState(() {
                        // no-op to enable / disable the add button
                      });
                    },
                    onSaved: (String? value) {
                      widget.onSaved();
                    },
                  )
                )
              ],
            ),
            Row(
              spacing: 12.0,
              children: [
                Text(
                  'Utilisateur',
                ),
                Expanded(
                  child: TextField(
                    controller: usernameController,
                    style: theme.textTheme.bodySmall,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isCollapsed: true,
                      contentPadding: EdgeInsets.all(12.0),
                    ),
                  ),
                ),
                // SizedBox(width: 12.0),
                Text(
                  'Credential',
                ),
                Expanded(
                  child: TextField(
                    controller: credentialController,
                    style: theme.textTheme.bodySmall,
                    obscureText: obscureCredential,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      isCollapsed: true,
                      contentPadding: EdgeInsets.all(12.0),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureCredential
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        iconSize: 14.0,
                        padding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          setState(() {
                            obscureCredential = !obscureCredential;
                          });
                        },
                      ),
                      suffixIconConstraints: const BoxConstraints(),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Spacer(),
                TextButton(
                  onPressed: urlController.text.isEmpty ? null : () {
                    widget.onAdded(
                      SettingsCommunicationIceServer(
                        url: urlController.text,
                        username: usernameController.text.isNotEmpty
                          ? usernameController.text
                          : null,
                        credential: credentialController.text.isNotEmpty
                          ? credentialController.text
                          : null,
                      )
                    );

                    urlController.clear();
                    usernameController.clear();
                    credentialController.clear();
                  },
                  child: const Text('Ajouter ce serveur'),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}