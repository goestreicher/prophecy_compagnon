/*
 * Copyright (C) 2024-2026 Grégory Oestreicher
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
import 'package:go_router/go_router.dart';
import 'package:prophecy_compagnon_mj/ui/session/session_creation_dialog.dart';
import 'package:prophecy_compagnon_shared/classes/session/game_session.dart';
import 'package:prophecy_compagnon_shared/ui/error_feedback.dart';
import 'package:prophecy_compagnon_shared/ui/full_page_loading.dart';

class SessionsListPage extends StatefulWidget {
  const SessionsListPage({ super.key });

  @override
  State<SessionsListPage> createState() => _SessionsListPageState();
}

class _SessionsListPageState extends State<SessionsListPage> {
  bool _isWorking = false;
  late Future<List<GameSessionSummary>> _sessionsFuture;
  List<GameSessionSummary> _sessions = <GameSessionSummary>[];

  @override
  void initState() {
    super.initState();
    loadSessionSummaries();
  }

  void loadSessionSummaries() {
    _sessionsFuture = GameSessionSummaryStore().getAll();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return FutureBuilder<List<GameSessionSummary>>(
        future: _sessionsFuture,
        builder: (BuildContext context, AsyncSnapshot<List<GameSessionSummary>> snapshot) {
          if(snapshot.connectionState != ConnectionState.done) {
            return FullPageLoadingWidget();
          }

          if(snapshot.hasError) {
            return FullPageErrorWidget(message: snapshot.error!.toString(), canPop: false);
          }

          _sessions = snapshot.hasData
              ? snapshot.data!
              : <GameSessionSummary>[];

          Widget mainArea;
          if (_sessions.isEmpty) {
            mainArea = const Center(
              child: Text('Pas de sessions en cours...'),
            );
          }
          else {
            mainArea = ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _sessions.length,
              itemBuilder: (BuildContext context, int index) {
                return Card(
                  clipBehavior: Clip.hardEdge,
                  child: InkWell(
                    splashColor: theme.colorScheme.surface,
                    onTap: () {
                      context.go('/sessions/${_sessions[index].uuid}');
                    },
                    child: ListTile(
                        title: Text(
                          'Table: ${_sessions[index].table}\n'
                          'Scénario: ${_sessions[index].scenario ?? "Pas de scénario"} (jour ${_sessions[index].day+1})'
                        ),
                        subtitle: Text('Date: ${_sessions[index].currentDate.toFullString()}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () async {
                            var confirm = await showDialog<bool>(
                              context: context,
                              builder: (BuildContext context) => AlertDialog(
                                title: const Text('Confirmer la suppression'),
                                content: const Text('Supprimer cette session ?'),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: const Text('Annuler'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: const Text('Supprimer'),
                                  ),
                                ]
                              )
                            );
                            if(confirm == null || !confirm) return;

                            setState(() {
                              _isWorking = true;
                            });
                            var session = await GameSessionStore().get(_sessions[index].uuid);
                            if(session != null) {
                              await GameSessionStore().delete(session);
                            }
                            setState(() {
                              _isWorking = false;
                              loadSessionSummaries();
                            });
                          },
                        )
                    ),
                  ),
                );
              },
            );
          }

          return Stack(
            children: [
              mainArea,
              Positioned(
                bottom: 16.0,
                right: 16.0,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: MenuAnchor(
                    alignmentOffset: const Offset(0, 4),
                    builder: (BuildContext context, MenuController controller, Widget? child) {
                      return IconButton.filled(
                        icon: const Icon(Icons.add),
                        padding: const EdgeInsets.all(12.0),
                        tooltip: 'Créer / Importer',
                        onPressed: () {
                          if(controller.isOpen) {
                            controller.close();
                          }
                          else {
                            controller.open();
                          }
                        },
                      );
                    },
                    menuChildren: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: MenuItemButton(
                          child: const Row(
                            children: [
                              Icon(Icons.create),
                              SizedBox(width: 4.0),
                              Text('Nouvelle session'),
                            ],
                          ),
                          onPressed: () async {
                            var session = await showDialog(
                                context: context,
                                builder: (BuildContext context) => const SessionCreationDialog(),
                            );
                            if(session == null) return;
                            await GameSessionStore().save(session);
                            setState(() {
                              _sessions.clear();
                              loadSessionSummaries();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if(_isWorking)
                const Opacity(
                  opacity: 0.6,
                  child: ModalBarrier(
                    dismissible: false,
                    color: Colors.black,
                  ),
                ),
              if(_isWorking)
                const Center(
                    child: CircularProgressIndicator()
                ),
            ],
          );
        }
    );
  }
}