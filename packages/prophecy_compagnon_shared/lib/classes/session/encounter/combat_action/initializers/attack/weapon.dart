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
import 'package:prophecy_compagnon_shared/classes/combat.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/damage_provider.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/weapon.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/initializers/action_initializer.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/initializers/attack/attack.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/initializers/attack/context.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/initializers/attack/shared/simple.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/initializers/attack/utils.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action_type.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/entity_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/map/select_target.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/responses/action/select_target_result.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';

class ActionInitializerWeapon extends ActionInitializer {
  ActionInitializerWeapon({ required this.weapon });

  final Weapon weapon;

  @override
  String get name => '${CombatActionType.attack.title} (${weapon.name})';

  @override
  IconData get icon => CombatActionType.attack.icon;

  @override
  Future<void> plan(BuildContext context, SessionEncounterEntityAction action) async {
    await guardPlan(context, action, _doPlan);
  }

  Future<void> _doPlan(BuildContext context, SessionEncounterEntityAction action) async {
    var messageBus = SessionMessageBusClient.instance;
    if(messageBus == null) {
      throw(SessionMessageBusClientException('No SessionMessageBusClient instance'));
    }

    var controllingClient = messageBus.clientControlling(action.entity.id);

    var distance = weapon.distanceMax(action.entity);
    if(weapon.range != WeaponRange.ranged) {
      distance += action.entity.reach;
    }

    var targetResponse = await messageBus.publishAndWaitForResponse(
      SessionMapSelectTarget(
        destination: controllingClient,
        entityId: action.entity.id,
        distance: distance,
        waitResponseTimeout: 60,
      )
    );
    if(!context.mounted) return;

    var (cancelAction, cancelReason) = mustCancelAction(targetResponse);

    if(cancelAction) {
      messageBus.publish(
        SessionMapCancelSelectTarget(
          destination: SessionMessage.masterIdentifier,
          entityId: action.entity.id,
          cancelReason: cancelReason,
        )
      );

      return;
    }

    var r = (targetResponse.data as SessionSelectTargetResult?);
    if(r == null || GameSession.instance!.entity(r.entityId) == null) {
      await displayErrorDialog(
        context,
        'Pas de cible sélectionnée',
        "Aucune cible sélectionnée pour cette attaque, "
        "la planification est abandonnée",
      );
      return;
    }

    var target = GameSession.instance?.entity(r.entityId);
    if(target == null) {
      await displayErrorDialog(
        context,
        "Cible non trouvée",
        "La cible sélectionnée n'a pas été trouvée dans les entités de cette "
        "session, la planification est abandonnée"
      );
      return;
    }

    var initializers = getAttackInitializersForWeapon(
      attacker: action.entity,
      weapon: weapon,
      target: target,
      isWeakHand: action.weakHand,
    );
    if(initializers.isEmpty) {
      await displayErrorDialog(
        context,
        "Pas d'attaque possible",
        "Impossible de trouver une attaque pour ce couple cible / arme, "
        "la planification est abandonnée"
      );
      return;
    }

    var initializer = await showDialog<ActionInitializerAttack?>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => SimpleDialog(
        title: const Text("Sélectionner le type d'attaque"),
        children: initializers
          .map(
            (ActionInitializerAttack i) => SimpleDialogOption(
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop(i);
              },
              child: Text(
                i.name,
              ),
            )
          )
          .toList(),
      ),
    );
    if(!context.mounted) return;
    if(initializer == null) {
      displayErrorDialog(
        context,
        "Planification abandonnée",
        "Aucune attaque sélectionnée, la planification est abandonnée"
      );
      return;
    }

    await initializer.plan(context, action);
    if(!context.mounted) return;

    if(initializer.doRiposte && initializer.attackContext.defenseAction != null) {
      var doRiposte = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => SimpleDialog(
          title: const Text('Faire une riposte ?'),
          children: [
            Text('${initializer.attackContext.target.name} peut effectuer une riposte'),
            SimpleDialogOption(
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop(true);
              },
              child: const Text('Oui, faire une riposte'),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop(false);
              },
              child: const Text('Non, ne pas faire de riposte'),
            ),
          ],
        )
      );
      if(!context.mounted) return;
      if(!(doRiposte ?? false)) return;

      var riposteWeaponOptions = initializer.attackContext.target
        .damageProviders()
        .whereType<Weapon>()
        .map(
          (DamageProvider dp) => SimpleDialogOption(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(dp);
            },
            child: Text((dp as Weapon).name),
          )
        )
        .toList();

      var riposteWeapon = await showDialog<Weapon>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) => SimpleDialog(
          title: const Text('Arme pour la riposte'),
          children: riposteWeaponOptions,
        )
      );
      if(!context.mounted) return;
      if(riposteWeapon == null) return;

      var riposteInitializer = ActionInitializerAttackSimple(
        attackContext: ActionInitializerAttackContext(
          attacker: initializer.attackContext.target,
          weapon: riposteWeapon,
          target: initializer.attackContext.attacker,
          isWeakHand: false,
        ),
        icon: icon,
      );

      await riposteInitializer.plan(context, initializer.attackContext.defenseAction!);
    }
  }
}