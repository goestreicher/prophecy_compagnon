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
import 'package:prophecy_compagnon_client/ui/session_login_widget.dart';
import 'package:prophecy_compagnon_client/ui/session_play_widget.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';

class MainPage extends StatefulWidget {
  const MainPage({ super.key });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  SessionMessageBusClient? messageBus;

  @override
  Widget build(BuildContext context) {
    AppBar? appBar;
    Widget body;

    if(messageBus == null) {
      body = Center(
        child: SessionLoginWidget(
          onConnected: (SessionMessageBusClient c) {
            setState(() {
              messageBus = c;
            });
          },
          disconnectCallback: () {
            setState(() {
              messageBus = null;
            });
          },
        ),
      );
    }
    else {
      appBar = AppBar(
        title: ListenableBuilder(
          listenable: messageBus!.session!,
          builder: (BuildContext context, Widget? child) {
            return Text(
              'Jour ${messageBus!.session!.day+1} '
              '(${messageBus!.session!.currentDate.toString()}) / '
              '${messageBus!.session!.hour}h',
            );
          }
        ),
      );
      body = SessionPlayWidget(
        messageBus: messageBus!,
      );
    }

    return Scaffold(
      appBar: appBar,
      body: body,
    );
  }
}