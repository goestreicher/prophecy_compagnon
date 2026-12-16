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
import 'package:prophecy_compagnon_shared/ui/settings/communication/ice_servers.dart';
import 'package:prophecy_compagnon_shared/ui/settings/communication/signaling.dart';

class SettingsCommunicationWidget extends StatelessWidget {
  const SettingsCommunicationWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      spacing: 16.0,
      children: [
        Text(
          'Communication',
          style: theme.textTheme.headlineMedium,
        ),
        SettingsCommunicationIceServers(),
        SettingsCommunicationSignalingWidget(),
      ],
    );
  }
}