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

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:prophecy_compagnon_shared/classes/session/clients/session_message_bus_client.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/combat_action/implementations/movement.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/entity_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter/turn.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/session_encounter_turn.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/action_planning.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/assign_combat_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/delay_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/get_usable_actions.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/mark_action_executed.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/select_actions.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/set_action_rank.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/encounter/turn/set_combat_action.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/session_message_response.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/set_state/ticker.dart';
import 'package:prophecy_compagnon_shared/classes/session/messages/status/entity_position_status.dart';
import 'package:prophecy_compagnon_shared/classes/ticker.dart';
import 'package:prophecy_compagnon_shared/ui/colors.dart';
import 'package:prophecy_compagnon_shared/ui/entity/pill_widget.dart';
import 'package:prophecy_compagnon_shared/ui/session/encounter/action_select_dialog.dart';
import 'package:prophecy_compagnon_shared/ui/session/encounter/execute_rank_action.dart';
import 'package:prophecy_compagnon_shared/ui/session/encounter/turn_action_widget.dart';

enum _ExpandedView {
  rank,
  overview,
  deployment,
}

class TurnManagementWidget extends StatefulWidget {
  const TurnManagementWidget({
    super.key,
    required this.turnNumber,
    required this.turn,
    required this.onTurnFinished,
    this.deploymentWidget,
  });

  final int turnNumber;
  final SessionEncounterTurn turn;
  final void Function() onTurnFinished;
  final Widget? deploymentWidget;

  @override
  State<TurnManagementWidget> createState() => _TurnManagementWidgetState();
}

class _TurnManagementWidgetState extends State<TurnManagementWidget> {
  late StreamSubscription<SessionMessage> subscription;

  _ExpandedView expandedView = _ExpandedView.rank;
  final Map<_ExpandedView, ExpansibleController> expansionControllers =
      <_ExpandedView, ExpansibleController>{};

  final List<SessionEncounterEntityAction> actions = <SessionEncounterEntityAction>[];
  final List<SessionEncounterEntityAction> approvedActions = <SessionEncounterEntityAction>[];
  final List<CombatAction> interpolatedActions = <CombatAction>[];
  String? activeActionUuid;
  String? planningActionUuid;

  @override
  void initState() {
    super.initState();

    subscription = SessionMessageBusClient.instance!.stream
        .stream
        .where((SessionMessage m) => m is SessionEncounterTurnMessage)
        .listen(onTurnMessage);

    for(var v in _ExpandedView.values) {
      expansionControllers[v] = ExpansibleController();
    }
    expansionControllers[expandedView]?.expand();

    setupRank();
  }

  @override
  void dispose() {
    subscription.cancel();

    super.dispose();
  }

  int getHighestRank() {
    var ranks = widget.turn.ranksWithActionFilter(
        (SessionEncounterEntityAction a) =>
            a.stage == SessionEncounterEntityActionStage.none
            || a.stage == SessionEncounterEntityActionStage.assigned
        )
        .toList()
        ..sort((int a, int b) => b - a);

    return ranks.isNotEmpty ? ranks.first : -1;
  }

  bool hasInterpolatedActions() =>
      interpolatedActions
          .where(
            (CombatAction a) => a.rank == widget.turn.currentRank
          )
          .isNotEmpty;

  void executeRankActions() {
    // TODO: display a dialog to order the approved and interpolated actions execution
    for(var a in approvedActions) {
      if(!a.combatAction!.interpolate) {
        // Interpolated actions are executed separately
        executeRankAction(a.combatAction!);
      }

      a.stage = SessionEncounterEntityActionStage.executed;

      SessionMessageBusClient.instance?.publish(
        SessionTickerEventMessage(
          event: TickerEvent(
            type: TickerEventType.end,
            unit: TickerEventUnit.action,
            entityId: a.entity.id,
          )
        )
      );
    }

    for(var a in interpolatedActions.where((CombatAction a) => a.rank == widget.turn.currentRank)) {
      executeRankAction(a);
    }
  }

  void checkRankDone() {
    if(approvedActions.length != actions.length) {
      return;
    }

    executeRankActions();

    do {
      widget.turn.currentRank -= 1;
      setupRank();

      // If there are only interpolated actions, execute them now
      if(actions.isEmpty && approvedActions.isEmpty && hasInterpolatedActions()) {
        executeRankActions();
      }
    } while(actions.isEmpty && widget.turn.currentRank > 0);

    if(widget.turn.currentRank == 0) {
      widget.onTurnFinished();
    }
  }

  void setupRank() {
    activeActionUuid = null;
    actions.clear();
    approvedActions.clear();
    interpolatedActions.removeWhere((CombatAction a) => a.rank > widget.turn.currentRank);

    actions.addAll(
        widget.turn.actionsForRank(widget.turn.currentRank)
            .where(
                (SessionEncounterEntityAction a) =>
                    a.stage == SessionEncounterEntityActionStage.none
                    || a.stage == SessionEncounterEntityActionStage.assigned
            )
    );
  }

  void onExpansionChanged(bool expanded, _ExpandedView view) {
    if(expanded) {
      for(var entry in expansionControllers.entries) {
        if(entry.key == view) continue;
        entry.value.collapse();
      }
    }
  }

  Widget buildExpansionTile({
    required _ExpandedView view,
    required double contentHeight,
    required Widget title,
    required Widget body
  }) {
    return Material(
      child: ExpansionTile(
        controller: expansionControllers[view],
        onExpansionChanged: (bool e) => onExpansionChanged(e, view),
        backgroundColor: sessionBoardItemMapRightSideBackgroundColor,
        collapsedBackgroundColor: sessionBoardItemMapRightSideBackgroundColor,
        textColor: sessionBoardItemMapRightSideForegroundColor,
        collapsedTextColor: sessionBoardItemMapRightSideForegroundColor,
        iconColor: sessionBoardItemMapRightSideForegroundColor,
        collapsedIconColor: sessionBoardItemMapRightSideForegroundColor
          .withAlpha(80),
        shape: const Border(),
        collapsedShape: const Border(),
        title: title,
        children: [
          SizedBox(
            height: contentHeight,
            child: body
          ),
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        var headersHeight = _ExpandedView.values.length * 48.0;
        var maxHeight = (constraints.maxHeight - headersHeight).clamp(0.0, double.infinity);

        return Column(
          children: [
            buildExpansionTile(
              view: _ExpandedView.rank,
              contentHeight: maxHeight,
              title: Text(
                'Tour ${widget.turnNumber} / Rang ${widget.turn.currentRank}',
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: sessionBoardItemMapRightSideForegroundColor,
                ),
              ),
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8.0,
                  children: [
                    for(var a in actions)
                      TurnActionWidget(
                        action: a,
                        isActive: a.uuid == activeActionUuid,
                        locked: a.uuid ==  planningActionUuid,
                        onSetActive: () {
                          setState(() {
                            activeActionUuid = a.uuid;
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            buildExpansionTile(
              view: _ExpandedView.overview,
              contentHeight: maxHeight,
              title: Text(
                'Vue du tour',
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: sessionBoardItemMapRightSideForegroundColor,
                ),
              ),
              body: _TurnOverviewWidget(
                turn: widget.turn
              ),
            ),
            buildExpansionTile(
              view: _ExpandedView.deployment,
              contentHeight: maxHeight,
              title: Text(
                'Déploiement',
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: sessionBoardItemMapRightSideForegroundColor,
                ),
              ),
              body: widget.deploymentWidget ?? const Text('Déploiement impossible'),
            ),
          ],
        );
      }
    );
  }

  void onTurnMessage(SessionMessage m) async {
    if(m is! SessionEncounterTurnMessage) return;

    var messageBus = SessionMessageBusClient.instance;
    if(messageBus == null) return;

    if(m is SessionEncounterTurnGetUsableActions) {
      var actions = widget.turn.filteredActions(
          (SessionEncounterEntityAction a) =>
              a.entity.id == m.entityId
              && a.stage == SessionEncounterEntityActionStage.none
              && !m.excludedActionUuids.contains(a.uuid)
        )
        .map(
          (SessionEncounterEntityAction a) => a.uuid
        )
        .toList();

      messageBus.publish(
        SessionEncounterTurnGetUsableActionsResponse.fromRequest(
          request: m,
          actionUuids: actions,
        )
      );
    }
    else if(m is SessionEncounterTurnSelectActions) {
      Iterable<SessionEncounterEntityAction> actionsIterable;
      if(m.usableOnly) {
        actionsIterable = widget.turn.filteredActions(
            (SessionEncounterEntityAction a) =>
                a.stage == SessionEncounterEntityActionStage.none
        );
      }
      else {
        actionsIterable = widget.turn.actions;
      }

      var available = actionsIterable
        .where((SessionEncounterEntityAction a) => a.entity.id == m.entityId)
        .where((SessionEncounterEntityAction a) => !m.excludedActionUuids.contains(a.uuid))
        .where((SessionEncounterEntityAction a) => m.usage == null || a.canBeUsedFor(m.usage!))
        .where((SessionEncounterEntityAction a) => m.showWeakHandAction || !a.weakHand)
        .toList()
        ..sort((SessionEncounterEntityAction a, SessionEncounterEntityAction b) => b.rank - a.rank);

      var selected = <SessionEncounterEntityAction>[];

      if(available.isNotEmpty) {
        selected = await showDialog<List<SessionEncounterEntityAction>>(
          context: context,
          builder: (BuildContext context) =>
            SessionEncounterTurnSelectActionDialog(
              description: m.description,
              availableActions: available,
              multiselect: m.multiselect,
              selectRange: m.selectRange,
              allowEmptySelection: m.allowEmptySelection,
            )
          )
          ?? <SessionEncounterEntityAction>[];
      }

      if(selected.isEmpty && !m.allowEmptySelection) {
        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.cancelled
          )
        );
      }
      else {
        messageBus.publish(
          SessionEncounterTurnSelectActionsResponse.fromRequest(
            request: m,
            actionUuids: selected
              .map((SessionEncounterEntityAction a) => a.uuid)
              .toList(),
          )
        );
      }
    }

    if(m is! SessionEncounterTurnActionMessage) return;

    var matches = widget.turn.filteredActions(
        (SessionEncounterEntityAction a) =>
            a.uuid == m.actionUuid
      );

    SessionEncounterEntityAction? action = matches.isEmpty ? null : matches.first;

    if(m is SessionEncounterTurnActionPlanningStart) {
      // TODO: there is a potential race condition (TOCTOU) here
      if(planningActionUuid != null) {
        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: "Une action est déjà en cours de planification"
          ),
        );
        return;
      }

      messageBus.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.accepted
        )
      );

      setState(() {
        planningActionUuid = m.actionUuid;
        activeActionUuid = planningActionUuid;
      });
    }
    else if(m is SessionEncounterTurnActionPlanningEnd) {
      if(action == null) {
        return;
      }

      setState(() {
        planningActionUuid = null;
        activeActionUuid = null;
      });
    }
    else if(m is SessionEncounterTurnMarkActionExecuted) {
      if(action == null) {
        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: "Pas d'action avec cet identifiant"
          )
        );
        return;
      }

      setState(() {
        action.stage = SessionEncounterEntityActionStage.executed;
        actions.remove(action);
        checkRankDone();
      });

      messageBus.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.accepted
        )
      );
    }
    else if(m is SessionEncounterTurnDelayActionMessage) {
      if(action == null) {
        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: "Pas d'action avec cet identifiant"
          )
        );
        return;
      }

      setState(() {
        action.delayed += 1;
        actions.remove(action);
        checkRankDone();
      });

      messageBus.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.accepted
        )
      );
    }
    else if(m is SessionEncounterTurnSetActionRankMessage) {
      if(action == null) {
        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: "Pas d'action avec cet identifiant"
          )
        );
        return;
      }

      setState(() {
        action.initialRank = m.rank - action.delayed;
      });

      messageBus.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.accepted
        )
      );
    }
    else if(m is SessionEncounterTurnAssignCombatActionMessage) {
      if(action == null) {
        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: "Pas d'action avec cet identifiant"
          )
        );
        return;
      }

      setState(() {
        action.combatAction = m.combatAction;
        action.stage = SessionEncounterEntityActionStage.assigned;
      });

      messageBus.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.accepted
        )
      );
    }
    else if(m is SessionEncounterTurnUnassignCombatActionMessage) {
      if(action == null) {
        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: "Pas d'action avec cet identifiant"
          )
        );
        return;
      }

      if(action.stage == SessionEncounterEntityActionStage.assigned) {
        setState(() {
          action.combatAction = null;
          action.stage = SessionEncounterEntityActionStage.none;
        });

        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.accepted
          )
        );
      }
      else if(action.stage == SessionEncounterEntityActionStage.approved) {
        if(action.combatAction?.interpolate ?? false) {
          // TODO: log that this action cannot be unassigned, ERROR level
        }
        else {
          setState(() {
            action.combatAction = null;
            action.stage = SessionEncounterEntityActionStage.none;
          });

          messageBus.publish(
            SessionMessageResponse.fromRequest(
              request: m,
              status: SessionMessageResponseStatus.accepted
            )
          );
        }
      }
    }
    else if(m is SessionEncounterTurnSetCombatActionMessage) {
      if(action == null) {
        messageBus.publish(
          SessionMessageResponse.fromRequest(
            request: m,
            status: SessionMessageResponseStatus.rejected,
            statusMessage: "Pas d'action avec cet identifiant"
          )
        );
        return;
      }

      if(m.combatAction.interpolate) {
        var stepActions = widget.turn.filteredActions(
            (SessionEncounterEntityAction a) =>
                a.entity.id == action.entity.id
                && a.uuid != action.uuid
                && (
                  a.stage == SessionEncounterEntityActionStage.none
                  || a.stage == SessionEncounterEntityActionStage.assigned
                )
          )
          .toList();

        int targetRank;
        if(stepActions.isEmpty) {
          targetRank = 0;
        }
        else if(stepActions.length == 1) {
          targetRank = stepActions.first.rank;
        }
        else {
          stepActions.sort(
              (SessionEncounterEntityAction a, SessionEncounterEntityAction b) =>
                  b.rank - a.rank
            );

          if (stepActions.first.rank < action.rank) {
            targetRank = stepActions.first.rank + 1;
          }
          else {
            targetRank = action.rank;
          }
        }

        if(targetRank == action.rank) {
          interpolatedActions.add(m.combatAction);
        }
        else {
          var actionsCount = action.rank - targetRank + 1;
          for(var i = 0; i < actionsCount; ++i) {
            var x = (1/actionsCount) * (i+1);
            interpolatedActions.add(
              m.combatAction.lerp(action.rank - i, x)!
            );
          }
        }
      }

      // If the entity has no more actions left, and if there was a movement
      // action assigned, then reset its position to the one it had at the
      // start of the turn. The final position will be set during actions
      // execution.
      var actionsLeft = actions
        .where(
          (SessionEncounterEntityAction a) =>
            a.entity.id == action.entity.id
            && (
                a.stage == SessionEncounterEntityActionStage.none
                || a.stage == SessionEncounterEntityActionStage.assigned
            )
        );
      if(actionsLeft.isEmpty) {
        for(var a in interpolatedActions.where((CombatAction a) => a.entityId == action.entity.id)) {
          if(a is CombatActionMovement) {
            SessionMessageBusClient.instance?.publish(
              SessionEntityPositionStatusMessage(
                mapId: a.mapId,
                entityId: a.entityId,
                x: a.path.segments.first.start.dx,
                y: a.path.segments.first.start.dy,
              )
            );
            break;
          }
        }
      }

      setState(() {
        // TODO: implement approval here
        action.combatAction = m.combatAction;
        action.stage = SessionEncounterEntityActionStage.approved;
        approvedActions.add(action);
        checkRankDone();
      });

      messageBus.publish(
        SessionMessageResponse.fromRequest(
          request: m,
          status: SessionMessageResponseStatus.accepted
        )
      );
    }
  }
}

class _TurnOverviewWidget extends StatelessWidget {
  const _TurnOverviewWidget({
    required this.turn,
  });

  final SessionEncounterTurn turn;

  @override
  Widget build(BuildContext context) {
    Map<int, List<SessionEncounterEntityAction>> split =
        <int, List<SessionEncounterEntityAction>>{};
    for(var rank in turn.ranksWithActionFilter((SessionEncounterEntityAction a) => true)) {
      split[rank] = turn.filteredActions(
          (SessionEncounterEntityAction a) => a.rank == rank
        )
        .toList();
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16.0,
        children: [
          for(var e in split.entries)
            _TurnRankActionsWidget(
              currentRank: turn.currentRank,
              rank: e.key,
              actions: e.value,
            )
        ],
      ),
    );
  }
}

class _TurnRankActionsWidget extends StatelessWidget {
  const _TurnRankActionsWidget({
    required this.currentRank,
    required this.rank,
    required this.actions,
  });

  final int currentRank;
  final int rank;
  final List<SessionEncounterEntityAction> actions;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    Color? bgColor;
    if(rank > currentRank) {
      bgColor = theme.disabledColor;
    }
    else if(rank < currentRank) {
      bgColor = theme.colorScheme.surfaceContainerLow.withAlpha(220);
    }

    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
        child: Column(
          spacing: 4.0,
          children: [
            Text(
              'Rang $rank',
              style: theme.textTheme.bodyMedium,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                alignment: WrapAlignment.start,
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  for(var a in actions)
                    Tooltip(
                      message: a.entity.name,
                      child: EntityPillWidget(
                        entity: a.entity,
                        width: 30.0,
                        height: 30.0,
                      ),
                    )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}