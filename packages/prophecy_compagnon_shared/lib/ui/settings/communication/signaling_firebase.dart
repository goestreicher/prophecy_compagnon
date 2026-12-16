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

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/settings/communication/signaling_server_options_firebase.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';

class SettingsCommunicationSignalingFirebaseWidget extends StatefulWidget {
  const SettingsCommunicationSignalingFirebaseWidget({
    super.key,
  });

  @override
  State<SettingsCommunicationSignalingFirebaseWidget> createState() => _SettingsCommunicationSignalingFirebaseWidgetState();
}

class _SettingsCommunicationSignalingFirebaseWidgetState extends State<SettingsCommunicationSignalingFirebaseWidget> {
  final TextEditingController projectIdController = TextEditingController();
  final TextEditingController projectNumberController = TextEditingController();
  final TextEditingController appIdController = TextEditingController();
  final TextEditingController apiKeyController = TextEditingController();
  bool obscureApiKey = true;
  final TextEditingController authDomainController = TextEditingController();
  final TextEditingController storageBucketController = TextEditingController();

  @override
  void initState() {
    super.initState();

    var settings = AppSettings.instance?.communication.signalingServerOptions;
    if(settings != null && settings is SignalingServerOptionsFirebase) {
      projectIdController.text = settings.options.projectId;
      projectNumberController.text = settings.options.messagingSenderId;
      appIdController.text = settings.options.appId;
      apiKeyController.text = settings.options.apiKey;
      authDomainController.text = settings.options.authDomain ?? "";
      storageBucketController.text = settings.options.storageBucket ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      spacing: 12.0,
      children: [
        Row(
          spacing: 12.0,
          children: [
            Text(
              'Project ID',
            ),
            Expanded(
              child: TextFormField(
                controller: projectIdController,
                style: theme.textTheme.bodySmall,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isCollapsed: true,
                  contentPadding: EdgeInsets.all(12.0),
                ),
                validator: (String? value) {
                  if(value == null || value.isEmpty) return 'Valeur obligatoire';
                  return null;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onSaved: (String? value) {
                  AppSettings.instance!.communication.signalingServerOptions =
                    SignalingServerOptionsFirebase(
                      options: FirebaseOptions(
                        projectId: projectIdController.text,
                        messagingSenderId: projectNumberController.text,
                        appId: appIdController.text,
                        apiKey: apiKeyController.text,
                        authDomain: authDomainController.text,
                        storageBucket: storageBucketController.text,
                      )
                    );
                },
              ),
            ),
          ],
        ),
        Row(
          spacing: 12.0,
          children: [
            Text(
              'Project number',
            ),
            Expanded(
              child: TextFormField(
                controller: projectNumberController,
                style: theme.textTheme.bodySmall,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isCollapsed: true,
                  contentPadding: EdgeInsets.all(12.0),
                ),
                validator: (String? value) {
                  if(value == null || value.isEmpty) return 'Valeur obligatoire';
                  return null;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
            ),
          ],
        ),
        Row(
          spacing: 12.0,
          children: [
            Text(
              'App ID',
            ),
            Expanded(
              child: TextFormField(
                controller: appIdController,
                style: theme.textTheme.bodySmall,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isCollapsed: true,
                  contentPadding: EdgeInsets.all(12.0),
                ),
                validator: (String? value) {
                  if(value == null || value.isEmpty) return 'Valeur obligatoire';
                  return null;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
            ),
          ],
        ),
        Row(
          spacing: 12.0,
          children: [
            Text(
              'API key',
            ),
            Expanded(
              child: TextFormField(
                controller: apiKeyController,
                style: theme.textTheme.bodySmall,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  isCollapsed: true,
                  contentPadding: EdgeInsets.all(12.0),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureApiKey
                        ? Icons.visibility
                        : Icons.visibility_off,
                    ),
                    iconSize: 14.0,
                    padding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      setState(() {
                        obscureApiKey = !obscureApiKey;
                      });
                    },
                  ),
                  suffixIconConstraints: const BoxConstraints(),
                ),
                obscureText: obscureApiKey,
                validator: (String? value) {
                  if(value == null || value.isEmpty) return 'Valeur obligatoire';
                  return null;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
            ),
          ],
        ),
        Row(
          spacing: 12.0,
          children: [
            Text(
              'Auth domain',
            ),
            Expanded(
              child: TextFormField(
                controller: authDomainController,
                style: theme.textTheme.bodySmall,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isCollapsed: true,
                  contentPadding: EdgeInsets.all(12.0),
                ),
                validator: (String? value) {
                  if(value == null || value.isEmpty) return 'Valeur obligatoire';
                  return null;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
            ),
          ],
        ),
        Row(
          spacing: 12.0,
          children: [
            Text(
              'Storage bucket',
            ),
            Expanded(
              child: TextFormField(
                controller: storageBucketController,
                style: theme.textTheme.bodySmall,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isCollapsed: true,
                  contentPadding: EdgeInsets.all(12.0),
                ),
                validator: (String? value) {
                  if(value == null || value.isEmpty) return 'Valeur obligatoire';
                  return null;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
            ),
          ],
        ),
      ],
    );
  }
}