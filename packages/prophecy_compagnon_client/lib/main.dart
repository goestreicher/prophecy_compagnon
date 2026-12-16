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
import 'package:prophecy_compagnon_client/ui/main_page.dart';
import 'package:prophecy_compagnon_shared/classes/dice/register_dice_throw_entity_bases.dart';
import 'package:prophecy_compagnon_shared/classes/dice/register_dice_throw_matchers.dart';
import 'package:prophecy_compagnon_shared/classes/dice/register_dice_throw_modifiers.dart';
import 'package:prophecy_compagnon_shared/classes/entity/register_entity_effects.dart';
import 'package:prophecy_compagnon_shared/classes/session/board/register_board_items.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/register_combat_actions.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/register_map_items.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/register_session_messages.dart';
import 'package:prophecy_compagnon_shared/classes/settings/settings.dart';
import 'package:prophecy_compagnon_shared/classes/storage/register_store_adapters.dart';
import 'package:prophecy_compagnon_shared/classes/storage/storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppSettings.init();
  await AppSettings.instance?.apply();

  await DataStorage.instance.init();

  registerCombatActions();
  registerDiceThrowEntityBases();
  registerDiceThrowMatchers();
  registerDiceThrowModifiers();
  registerEntityEffects();
  registerSessionBoardItems();
  registerSessionMapItems();
  registerSessionMessages();
  registerStoreAdapters();

  runApp(ProphecyCompagnionClientApp());
}

class ProphecyCompagnionClientApp extends StatelessWidget {
  const ProphecyCompagnionClientApp({ super.key });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prophecy Compagnon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        ),
        useMaterial3: true,
        tooltipTheme: TooltipTheme.of(context).copyWith(
          waitDuration: Durations.medium1,
        ),
      ),
      home: MainPage(),
    );
  }
}