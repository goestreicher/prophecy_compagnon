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

import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/calendar.dart';
import 'package:prophecy_compagnon_shared/classes/entity/effect.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/entity_instance.dart';
import 'package:prophecy_compagnon_shared/classes/scenario/scenario.dart';
import 'package:prophecy_compagnon_shared/classes/scenario/scenario_event.dart';
import 'package:prophecy_compagnon_shared/classes/session/board/board.dart';
import 'package:prophecy_compagnon_shared/classes/session/chat.dart';
import 'package:prophecy_compagnon_shared/classes/session/dice_throw_history.dart';
import 'package:prophecy_compagnon_shared/classes/session/encounter.dart';
import 'package:prophecy_compagnon_shared/classes/session/entities.dart';
import 'package:prophecy_compagnon_shared/classes/session/event.dart';
import 'package:prophecy_compagnon_shared/classes/storage/storable.dart';
import 'package:prophecy_compagnon_shared/classes/table.dart';
import 'package:prophecy_compagnon_shared/classes/ticker.dart';
import 'package:uuid/uuid.dart';

part 'game_session.g.dart';

class GameSessionSummaryStore extends JsonStoreAdapter<GameSessionSummary> {
  GameSessionSummaryStore();

  @override
  String storeCategory() => 'gameSessionSummaries';

  @override
  String key(GameSessionSummary object) => object.uuid;

  @override
  Future<GameSessionSummary> fromJsonRepresentation(Map<String, dynamic> j) async =>
      GameSessionSummary.fromJson(j);

  @override
  Future<Map<String, dynamic>> toJsonRepresentation(GameSessionSummary object) async =>
      object.toJson();
}

class GameSessionStore extends JsonStoreAdapter<GameSession> {
  GameSessionStore();

  @override
  String storeCategory() => 'gameSessions';

  @override
  String key(GameSession object) => object.uuid;

  @override
  Future<GameSession> fromJsonRepresentation(Map<String, dynamic> j) async {
    var jsonFull = j;

    // TODO: manage when scenario or table were removed or when get() fails
    if(jsonFull['scenario'] != null) {
      jsonFull['scenario'] = (await ScenarioStore().get(j['scenario']))!.toJson();
    }
    
    jsonFull['table'] = (await GameTableStore().getWithPlayers(j['table']))!.toJson();
    
    if(j.containsKey('entities')) {
      var instancesJson = <Map<String, dynamic>>[];
      for(var instanceId in j['entities']) {
        var instance = await EntityInstanceStore().get(instanceId);
        if(instance != null) {
          instancesJson.add(instance.toJson());
        }
      }
      j['entities'] = { 'entities': instancesJson };
    }

    return GameSession.fromJson(jsonFull);
  }

  @override
  Future<Map<String, dynamic>> toJsonRepresentation(GameSession object) async {
    // Info on which client is the master must not be committed to storage
    object.master = null;
    var j = object.toJson();

    j['table'] = object.table.uuid;
    j['scenario'] = object.scenario?.uuid;
    
    var instanceIds = <String>[];
    for(var e in object.entities) {
      instanceIds.add(e.id);
    }
    j['entities'] = instanceIds;

    return j;
  }

  @override
  Future<void> willSave(GameSession object) async {
    await GameTableStore().save(object.table);
    
    for(var e in object.entities) {
      await EntityInstanceStore().save(e);
    }

    await GameSessionSummaryStore().save(object.summary);
  }

  @override
  Future<void> willDelete(GameSession object) async {
    for(var instance in object.entities) {
      await EntityInstanceStore().delete(instance);
    }

    await GameSessionSummaryStore().delete(object.summary);
  }
}

@JsonSerializable()
class GameSessionSummary {
  GameSessionSummary({
    required this.uuid,
    required this.table,
    this.scenario,
    required this.day,
    required this.currentDate,
  });

  String uuid;
  String table;
  String? scenario;
  int day;
  KorDate currentDate;

  factory GameSessionSummary.fromJson(Map<String, dynamic> json) =>
      _$GameSessionSummaryFromJson(json);

  Map<String, dynamic> toJson() =>
      _$GameSessionSummaryToJson(this);
}

@ScenarioDaysJsonConverter()
@JsonSerializable()
class GameSession extends ChangeNotifier {
  static GameSession? instance;

  static void destroy() {
    instance = null;
  }

  factory GameSession({
    String? uuid,
    String? master,
    required GameTable table,
    Scenario? scenario,
    required KorDate startDate,
    int? scenarioDay,
    KorTime? time,
    SessionDays? sessionDays,
    SessionEntities? entities,
    SessionEncounter? encounter,
    SessionChat? chat,
    DiceThrowHistory? diceThrowHistory,
    SessionGameBoard? board,
  })
  {
    instance ??= GameSession._create(
      uuid: uuid,
      master: master,
      table: table,
      scenario: scenario,
      startDate: startDate,
      scenarioDay: scenarioDay,
      time: time,
      sessionDays: sessionDays,
      entities: entities,
      encounter: encounter,
      chat: chat,
      diceThrowHistory: diceThrowHistory,
      board: board,
    );
    return instance!;
  }

  GameSession._create({
    String? uuid,
    this.master,
    required this.table,
    this.scenario,
    required this.startDate,
    int? scenarioDay,
    KorTime? time,
    SessionDays? sessionDays,
    SessionEntities? entities,
    SessionEncounter? encounter,
    SessionChat? chat,
    DiceThrowHistory? diceThrowHistory,
    SessionGameBoard? board,
  })
    : uuid = uuid ?? const Uuid().v4().toString(),
      time = time ?? KorTime(hour: 0, minute: 0),
      entities = entities ?? SessionEntities(),
      encounter = ValueNotifier<SessionEncounter?>(encounter),
      chat = chat ?? SessionChat(),
      diceThrowHistory = diceThrowHistory ?? DiceThrowHistory(),
      board = board ?? SessionGameBoard()
  {
    if(scenario == null) {
      this.sessionDays = SessionDays();
    }
    else {
      if (sessionDays == null) {
        this.sessionDays = SessionDays.fromJson(
          sessionDays: <String, dynamic>{},
          remapped: <String, dynamic>{},
          scenarioDays: scenario!.events,
        );
      }
      else {
        this.sessionDays = sessionDays;
        this.sessionDays.updateWithScenarioDays(scenario!.events);
      }
    }

    // If scenarioDay is null, assume this is a new session, and mark all
    // events before the start as realized, for the world category
    if(scenarioDay == null) {
      for(var range in this.sessionDays.daysBefore(0)) {
        for(var event in (this.sessionDays[range]!.events[ScenarioEventCategory.world] ?? <SessionEvent>[])) {
          event.realized = range;
        }
      }
    }
    this.scenarioDay = scenarioDay ?? 0;
  }

  GameSessionSummary get summary => GameSessionSummary(
    uuid: uuid,
    table: table.name,
    scenario: scenario?.name,
    day: day,
    currentDate: currentDate
  );

  final String uuid;
  String? master;
  final GameTable table;
  final Scenario? scenario;

  KorDate startDate;
  late int scenarioDay;
  KorTime time;

  @JsonKey(includeFromJson: false, includeToJson: false)
    late SessionDays sessionDays;

  SessionEntities entities;

  @JsonKey(includeFromJson: false, includeToJson: false)
    ValueNotifier<SessionEncounter?> encounter;

  SessionChat chat;
  DiceThrowHistory diceThrowHistory;

  @JsonKey(includeFromJson: false, includeToJson: false)
    SessionGameBoard board;

  Iterable<EntityBase> declaredEntities() =>
      [
        ...table.players,
        ...(scenario?.entities() ?? <EntityBase>[]),
      ];

  Iterable<EntityBase> instantiatedEntities() =>
      [
        ...table.players,
        ...entities,
      ];

  Iterable<EntityBase> allEntities() =>
      [
        ...table.players,
        ...(scenario?.entities() ?? <EntityBase>[]),
        ...entities,
      ];

  EntityBase? entity(String id) {
    for(var e in table.players) {
      if(e.id == id) return e;
    }
    for(var e in entities) {
      if(e.id == id) return e;
    }
    return null;
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
    int get day => scenarioDay;

  set day(int d) {
    scenarioDay = d;
    time = KorTime(hour: 0, minute: 0);
    notifyListeners();
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
    int get hour => time.hour;

  set hour(int h) {
    time.hour = h;
    time.minute = 0;
    notifyListeners();
  }

  void tick(TickerEvent event) {
    if(event.type == TickerEventType.end) {
      if(event.unit == TickerEventUnit.hour) {
        _addHours(event.count);
      }
      else if(event.unit == TickerEventUnit.day) {
        day += event.count;
      }
    }

    for(var entity in instantiatedEntities()) {
      if(event.entityId != null && event.entityId != entity.id) {
        continue;
      }

      entity.injuries.manager.tick(event);

      if(event.unit == TickerEventUnit.turn && event.type == TickerEventType.end) {
        entity.cumulativeAttackMalus = 0;
        entity.cumulativeDefenseMalus = 0;
      }

      var effectsToRemove = <EntityEffect>[];

      for(var effect in entity.effects) {
        effect.tick(event);

        if(effect.becameActive) {
          effect.apply(target: entity);
          if(effect.trigger == EntityEffectTrigger.once) {
            effectsToRemove.add(effect);
          }
        }

        if(effect.frequencyReApply) {
          effect.apply(target: entity);
        }

        if(effect.expired) {
          effect.unapply(target: entity);
          if(effect.removeOnUnapply) {
            effectsToRemove.add(effect);
          }
        }
      }

      for(var e in effectsToRemove) {
        entity.effects.remove(e);
      }
    }

    // TODO
  }

  void _addHours(int count) {
    var addedDays = (time.hour + count) ~/ 24;
    var targetHour = (time.hour + count) % 24;

    scenarioDay += addedDays;
    time.hour = targetHour;
    time.minute = 0;
    notifyListeners();
  }

  KorDate get currentDate =>
      startDate.clone()..addDays(day);

  KorDate relativeSessionDate(int dayOffset) =>
      startDate.clone()..addDays(dayOffset);

  String relativeSessionDateDescription(int dayOffset) {
    if(dayOffset == 0) {
      return "Aujourd'hui";
    }
    else {
      var plural = dayOffset < -1 || dayOffset > 1
          ? 's'
          : '';
      var relative = dayOffset < 0
          ? 'Il y a'
          : 'Dans';
      return '$relative ${dayOffset.abs()} jour$plural';
    }
  }

  factory GameSession.fromJson(Map<String, dynamic> json) {
    var ret = _$GameSessionFromJson(json);

    if(
        json.containsKey('session_days')
        && json['session_days'] is Map
        && json['session_days']!.containsKey('days')
    ) {
      var entry = json['session_days'] as Map<String, dynamic>;

      ret.sessionDays = SessionDays.fromJson(
        sessionDays: entry['days'] as Map<String, dynamic>,
        remapped: (entry['remapped'] ?? <String, dynamic>{}) as Map<String, dynamic>,
        scenarioDays: ret.scenario?.events,
      );
    }

    ret.table.loadPlayers().then((_) {
      if(json['encounter'] != null) {
        ret.encounter.value = SessionEncounter.fromJson(
          json['encounter'],
          (String id) => ret.entity(id),
        );
      }

      ret.board = SessionGameBoard.fromJson(json['board']);
    });

    return ret;
  }

  Map<String, dynamic> toJson() {
    var ret = _$GameSessionToJson(this);

    ret['session_days'] = sessionDays.toJson();
    ret['encounter'] = encounter.value?.toJson();
    ret['board'] = board.toJson();

    return ret;
  }

  static Map<String, dynamic> toJsonFull(GameSession session) {
    var ret = session.toJson();
    ret['table'] = GameTable.toJsonFull(session.table);
    return ret;
  }
}