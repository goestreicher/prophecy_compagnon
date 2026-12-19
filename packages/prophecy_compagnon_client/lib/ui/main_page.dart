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
import 'package:prophecy_compagnon_shared/classes/creature.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/armor.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/cloth.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/jewel.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/magic_gear.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/misc_gear.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/shield.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/weapon.dart';
import 'package:prophecy_compagnon_shared/classes/faction.dart';
import 'package:prophecy_compagnon_shared/classes/magic_spell.dart';
import 'package:prophecy_compagnon_shared/classes/non_player_character.dart';
import 'package:prophecy_compagnon_shared/classes/npc_category.dart';
import 'package:prophecy_compagnon_shared/classes/place.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/star.dart';
import 'package:prophecy_compagnon_shared/ui/full_page_loading.dart';

Future<void> _loadAssets() async {
  // TODO: some of those can throw storage exceptions, manage them
  await Place.init();
  await ArmorModel.init();
  await ShieldModel.init();
  await WeaponModel.init();
  await ClothModel.init();
  await MiscGearModel.init();
  await JewelModel.init();
  await MagicGearModel.init();
  await MagicSpell.loadDefaultAssets();
  await CreatureCategory.init();
  await Creature.init();
  await NPCCategory.init();
  await NPCSubCategory.init();
  await NonPlayerCharacter.init();
  await Faction.init();
  await Star.init();
}

class MainPage extends StatefulWidget {
  const MainPage({ super.key });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late final Future<void> loadAssetsFuture;
  SessionMessageBusClient? messageBus;

  @override
  void initState() {
    super.initState();

    loadAssetsFuture = _loadAssets();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: loadAssetsFuture,
      builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
        if(snapshot.connectionState != ConnectionState.done) {
          return FullPageLoadingWidget();
        }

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
    );
  }
}