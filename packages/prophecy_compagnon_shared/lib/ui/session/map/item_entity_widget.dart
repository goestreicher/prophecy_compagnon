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
import 'package:prophecy_compagnon_shared/classes/entity/effect.dart';
import 'package:prophecy_compagnon_shared/classes/entity/effects/damage.dart';
import 'package:prophecy_compagnon_shared/classes/entity/effects/injury.dart';
import 'package:prophecy_compagnon_shared/classes/entity/injury.dart';
import 'package:prophecy_compagnon_shared/classes/generic_image.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/map/item_entity.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_effect.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_map_visibility.dart';
import 'package:prophecy_compagnon_shared/ui/entity/pill_widget.dart';
import 'package:prophecy_compagnon_shared/ui/session/character/info.dart';
import 'package:prophecy_compagnon_shared/ui/session/map/item_context_menu_action.dart';
import 'package:prophecy_compagnon_shared/ui/session/map/item_widget.dart';
import 'package:prophecy_compagnon_shared/ui/single_digit_input_dialog.dart';
import 'package:prophecy_compagnon_shared/ui/single_dropdown_input_dialog.dart';

class SessionMapItemEntityWidget extends SessionMapItemWidget {
  const SessionMapItemEntityWidget({
    super.key,
    required super.mapId,
    required super.ppm,
    required this.item,
  });

  final SessionMapEntityItem item;

  @override
  Widget build(BuildContext context) {
    var w = item.size.width * ppm;
    var h = item.size.height * ppm;

    return FutureBuilder(
      future: item.image,
      builder: (BuildContext context, AsyncSnapshot<GenericImage?> snapshot) {
        GenericImage? image;

        if(!snapshot.hasError && snapshot.data != null) {
          image = snapshot.data!;
        }

        return EntityPillWidget(
          entity: item.entity,
          width: w,
          height: h,
          image: image,
        );
      }
    );
  }

  @override
  List<MapItemContextMenuAction> contextActions() {
    var ret = <MapItemContextMenuAction>[];

    var messageBus = SessionMessageBusClient.instance;
    if(messageBus == null) return ret;

    ret.add(
      MapItemContextMenuAction(
        label: 'Informations',
        onSelected: (BuildContext context) async {
          showDialog(
            context: context,
            builder: (BuildContext context) => Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.0),
              ),
              insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.transparent,
              child: SizedBox(
                width: 650,
                child: SessionCharacterInfoWidget(character: item.entity),
              ),
            ),
          );
        },
      )
    );

    if(messageBus.isMaster) {
      var visible = item.visibleTo == null;

      ret.add(
        MapItemContextMenuAction(
          label: visible ? 'Masquer' : 'Révéler',
          onSelected: (BuildContext context) async {
            messageBus.publish(
              SessionEntityMapSetVisibility(
                broadcastIncludesSelf: true,
                entityId: item.entity.id,
                mapId: mapId,
                visibility: !visible,
              )
            );
          },
        )
      );
    }

    ret.addAll([
      MapItemContextMenuAction(
        label: 'Infliger des dommages',
        onSelected: (BuildContext context) async {
          var amount = await showDialog<int>(
            context: context,
            builder: (BuildContext context) => SingleDigitInputDialog(
              title: 'Montant des dommages',
              label: 'Dmg.',
              initialValue: 1,
              minValue: 1,
            ),
          );
          if (amount == null) return;

          SessionMessageBusClient.instance?.publish(
            SessionEntityAddEffectMessage(
              broadcastIncludesSelf: true,
              entityId: item.entity.id,
              effect: EntityEffectDamage(
                name: "Dégâts rapides",
                trigger: EntityEffectTrigger.once,
                amount: amount,
              ),
            ),
          );
        },
      ),
      MapItemContextMenuAction(
        label: 'Infliger une blessure',
        onSelected: (BuildContext context) async {
          var injury = await showDialog<Injury>(
            context: context,
            builder: (BuildContext context) => SingleDropdownInputDialog(
              title: 'Type de blessure',
              label: 'Blessure',
              entries: item.entity.injuries.manager
                  .levels()
                  .map(
                    (InjuryLevel l) => SingleDropdownInputDialogEntry(
                      label: l.type.title,
                      data: l.type,
                    ),
                  )
                  .toList(),
            ),
          );
          if (injury == null) return;

          SessionMessageBusClient.instance?.publish(
            SessionEntityAddEffectMessage(
              broadcastIncludesSelf: true,
              entityId: item.entity.id,
              effect: EntityEffectInjury(
                name: "Blessure ${injury.title}",
                trigger: EntityEffectTrigger.once,
                injury: injury,
              ),
            ),
          );
        },
      ),
    ]);

    return ret;
  }
}