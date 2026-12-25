/*
 * Copyright (C) 2025-2026 Grégory Oestreicher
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

import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/ticker.dart';
import 'package:uuid/uuid.dart';

part 'injury.g.dart';

enum Injury {
  ignore(
    title: 'Ignoré',
    rank: -1,
    malus: 0,
    naturalHealingDays: 0,
    minimumHealingDays: 0,
  ),
  scratch(
    title: 'Égratignure',
    rank: 0,
    malus: 0,
    naturalHealingDays: 5,
    minimumHealingDays: 1,
  ),
  injured(
    title: 'Blessé',
    rank: 1,
    malus: 0,
    naturalHealingDays: 15,
    minimumHealingDays: 1,
  ),
  light(
    title: 'Légère',
    rank: 1,
    malus: -1,
    naturalHealingDays: 10,
    minimumHealingDays: 1,
  ),
  grave(
    title: 'Grave',
    rank: 2,
    malus: -3,
    naturalHealingDays: 15,
    minimumHealingDays: 1,
  ),
  fatal(
    title: 'Fatale',
    rank: 3,
    malus: -5,
    naturalHealingDays: 30,
    minimumHealingDays: 1,
  ),
  death(
    title: 'Mort',
    rank: 4,
    malus: -10,
    naturalHealingDays: -1,
    minimumHealingDays: -1,
    isFinal: true,
  ),
  ;

  final String title;
  final int rank;
  final int malus;
  final int naturalHealingDays;
  final int minimumHealingDays;
  final bool isFinal;

  const Injury({
    required this.title,
    required this.rank,
    required this.malus,
    required this.naturalHealingDays,
    required this.minimumHealingDays,
    this.isFinal = false,
  });
}

enum InjuryHealingMethod {
  firstHelp,
  medicine,
  chirurgy,
  ;
}

@JsonSerializable()
class InflictedInjuryProperties {
  InflictedInjuryProperties({
    this.canUseHealingMethod = true,
    this.healingMethod,
  });

  bool canUseHealingMethod;
  InjuryHealingMethod? healingMethod;

  factory InflictedInjuryProperties.fromJson(Map<String, dynamic> json) =>
      _$InflictedInjuryPropertiesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$InflictedInjuryPropertiesToJson(this);
}

@JsonSerializable()
class InflictedInjury {
  InflictedInjury({
    String? uuid,
    required this.remainingHealingDays,
    InflictedInjuryProperties? properties,
  })
    : uuid = uuid ?? Uuid().v4().toString(),
      properties = properties ?? InflictedInjuryProperties();

  final String uuid;
  int remainingHealingDays;
  InflictedInjuryProperties properties;

  factory InflictedInjury.fromJson(Map<String, dynamic> json) =>
      _$InflictedInjuryFromJson(json);

  Map<String, dynamic> toJson() =>
      _$InflictedInjuryToJson(this);
}

@JsonSerializable()
class InjuryLevel {
  InjuryLevel({
    required this.type,
    required this.start,
    required this.end,
    required this.capacity,
  });

  Injury type;
  int start;
  int end;
  int capacity;

  factory InjuryLevel.fromJson(Map<String, dynamic> json) =>
      _$InjuryLevelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$InjuryLevelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class EntityInjuries {
  EntityInjuries({ required InjuryManager manager })
    : managerNotifier = ValueNotifier<InjuryManager>(manager);

  InjuryManager get manager => managerNotifier.value;
    set manager(InjuryManager m) => managerNotifier.value = m;
  @JsonKey(includeFromJson: false, includeToJson: false)
    final ValueNotifier<InjuryManager> managerNotifier;

  factory EntityInjuries.fromJson(Map<String, dynamic> json) =>
      _$EntityInjuriesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$EntityInjuriesToJson(this);
}

class InjuryManager with ChangeNotifier {
  InjuryManager({
    required List<InjuryLevel> levels,
    InjuryManager? source,
  })
  {
    if(levels.isEmpty) {
      throw ArgumentError('Pas de niveaux de blessure fournis');
    }

    levels.sort((InjuryLevel a, InjuryLevel b) => a.start - b.start);

    if(levels.first.start != 0) {
      throw ArgumentError('Le premier niveau de blessures doit commencer à zéro');
    }

    if(levels.last.end != -1) {
      throw ArgumentError('Le dernier niveau de blessure doit terminer à -1');
    }

    for(var i = 0; i < levels.length; ++i) {
      var range = _InjuryRange(min: levels[i].start, max: levels[i].end);
      _injuryLevels[range] = levels[i];
      _injuryLevels[range] = InjuryLevel(
        type: levels[i].type,
        start: levels[i].start,
        end: levels[i].end,
        capacity: levels[i].capacity,
      );
    }

    if(source != null) {
      for(var level in levels) {
        if(source._injuries.containsKey(level.type)) {
          _injuries[level.type] = source._injuries[level.type]!;
        }
      }
    }
  }

  final SplayTreeMap<_InjuryRange, InjuryLevel> _injuryLevels =
      SplayTreeMap<_InjuryRange, InjuryLevel>();
  Map<Injury, List<InflictedInjury>> _injuries =
      <Injury, List<InflictedInjury>>{};

  factory InjuryManager.simple({
    required int injuredCeiling,
    required int injuredCount,
    int deathCount = 1,
    InjuryManager? source,
  })
  {
    return InjuryManager(
      source: source,
      levels: [
        InjuryLevel(
          type: Injury.injured,
          start: 0,
          end: injuredCeiling,
          capacity: injuredCount,
        ),
        InjuryLevel(
          type: Injury.death,
          start: injuredCeiling,
          end: -1,
          capacity: deathCount,
        ),
      ],
    );
  }

  factory InjuryManager.full({
      required int scratchCount,
      required int lightCount,
      required int graveCount,
      required int fatalCount,
      int deathCount = 1,
      InjuryManager? source,
    })
  {
    return InjuryManager(
      source: source,
      levels: [
        InjuryLevel(
          type: Injury.scratch,
          start: 0,
          end: 10,
          capacity: scratchCount,
        ),
        InjuryLevel(
          type: Injury.light,
          start: 10,
          end: 20,
          capacity: lightCount,
        ),
        InjuryLevel(
          type: Injury.grave,
          start: 20,
          end: 30,
          capacity: graveCount,
        ),
        InjuryLevel(
          type: Injury.fatal,
          start: 30,
          end: 40,
          capacity: fatalCount,
        ),
        InjuryLevel(
          type: Injury.death,
          start: 40,
          end: -1,
          capacity: deathCount,
        ),
      ]
    );
  }

  static InjuryManager getInjuryManagerForAbilities({
      required int resistance,
      required int volonte,
      InjuryManager? source,
  }) {
    int scratchCount = 0;
    int lightCount = 0;
    int graveCount = 0;
    int fatalCount = 0;
    int sum = resistance + volonte;

    if(sum < 5) {
      scratchCount = 2;
      lightCount = 1;
      graveCount = 1;
      fatalCount = 1;
    }
    else if(sum < 10) {
      scratchCount = 3;
      lightCount = 2;
      graveCount = 1;
      fatalCount = 1;
    }
    else if(sum < 15) {
      scratchCount = 3;
      lightCount = 2;
      graveCount = 2;
      fatalCount = 1;
    }
    else if(sum < 20) {
      scratchCount = 3;
      lightCount = 3;
      graveCount = 2;
      fatalCount = 2;
    }
    else {
      scratchCount = 3;
      lightCount = 4;
      graveCount = 3;
      fatalCount = 2;
    }

    return InjuryManager.full(
      scratchCount: scratchCount,
      lightCount: lightCount,
      graveCount: graveCount,
      fatalCount: fatalCount,
      source: source,
    );
  }

  List<InjuryLevel> levels() =>
      _injuryLevels.values.toList();

  int capacity(Injury type) {
    for(var level in _injuryLevels.values) {
      if(level.type == type) {
        return level.capacity;
      }
    }

    throw(ArgumentError('Impossible de trouver le niveau de blessure ${type.title}'));
  }

  void setCapacity(Injury type, int capacity) {
    for(var level in _injuryLevels.values) {
      if(level.type == type) {
        level.capacity = capacity;
        if(_injuries.containsKey(type) && _injuries[type]!.length > capacity) {
          _injuries[type]!.removeRange(capacity-1, _injuries[type]!.length);
        }
        notifyListeners();
        return;
      }
    }

    throw(ArgumentError('Impossible de trouver le niveau de blessure ${type.title}'));
  }

  int count({ Injury? type }) {
    var ret = 0;

    if(type != null) {
      ret += (_injuries[type]?.length ?? 0);
    }
    else {
      for(var i in _injuries.values) {
        ret += i.length;
      }
    }

    return ret;
  }

  Iterable<Injury> inflictedTypes() =>
      _injuries.keys;
  
  List<InflictedInjury> inflicted(Injury type) =>
      (_injuries[type] ?? []);

  Injury willInflictInjuryForDamage(int amount) =>
      _injuryLevelForDamage(amount).type;

  Injury dealDamage(int amount, { InflictedInjuryProperties? properties }) {
    var level = _injuryLevelForDamage(amount);

    if(level.type != Injury.ignore) {
      if(!_injuries.containsKey(level.type)) {
        _injuries[level.type] = <InflictedInjury>[];
      }

      _injuries[level.type]!.insert(
        0,
        InflictedInjury(
          remainingHealingDays: level.type.naturalHealingDays,
          properties: properties,
        )
      );

      notifyListeners();
    }

    return level.type;
  }

  void dealInjuries({
      required Injury injury,
      required int count,
      InflictedInjuryProperties? properties
  }) {
    if(injury == Injury.ignore) return;

    var capacity = 0;
    InjuryLevel? currentLevel;
    for(var level in _injuryLevels.values) {
      if(level.type == injury) {
        currentLevel = level;
        capacity = level.capacity;
      }
    }
    if(currentLevel == null || capacity == 0) {
      throw ArgumentError('Pas de niveau de blessure trouvé pour ${injury.name} (capacité $capacity)');
    }

    var toDeal = count;
    while(toDeal > 0 && currentLevel != null) {
      var currentLevelInjuriesCount = (_injuries[currentLevel.type] ?? []).length;
      var dealt = min(count, currentLevel.capacity - currentLevelInjuriesCount);

      if(!_injuries.containsKey(currentLevel.type)) {
        _injuries[currentLevel.type] = <InflictedInjury>[];
      }

      for(var i = 0; i < dealt; ++i) {
        _injuries[currentLevel.type]!.insert(
          0,
          InflictedInjury(
            remainingHealingDays: currentLevel.type.naturalHealingDays,
            properties: properties,
          )
        );
      }

      toDeal -= dealt;

      if(currentLevel.type.isFinal) {
        break;
      }

      InjuryLevel? nextLevel;
      for(var level in _injuryLevels.values) {
        if(level.type.rank > currentLevel.type.rank) {
          nextLevel = level;
          break;
        }
      }
      if(nextLevel == null) {
        throw ArgumentError('Pas de niveau de blessure trouvé après ${currentLevel.type.name}');
      }
      currentLevel = nextLevel;
    }

    notifyListeners();
  }

  void heal(Injury type, { InflictedInjury? injury }) {
    if(!_injuries.containsKey(type)) return;
    if(_injuries[type]!.isEmpty) return;

    if(injury == null) {
      _injuries[type]!.removeLast();
    }
    else {
      _injuries[type]!.remove(injury);
    }

    if(_injuries[type]!.isEmpty) {
      _injuries.remove(type);
    }

    notifyListeners();
  }

  bool isDead() {
    var deathLevel = _injuryLevels[_injuryLevels.lastKey()!]!;
    var deathCount = (_injuries[deathLevel.type] ?? []).length;
    return deathCount >= deathLevel.capacity;
  }

  Injury? getHighestInjuryLevel() {
    Injury? highestRank;
    var currentInjuryRanks = _injuries.keys.toList()..sort(
        (Injury a, Injury b) => a.rank - b.rank
    );

    if(currentInjuryRanks.isNotEmpty) {
      highestRank = currentInjuryRanks.last;
      InjuryLevel? highestLevel;
      for(var level in _injuryLevels.values) {
        if(level.type == highestRank) {
          highestLevel = level;
          break;
        }
      }
      if(highestLevel == null) {
        throw ArgumentError('Pas de niveau de blessure trouvé pour le rang infligé $highestRank');
      }
    }

    return highestRank;
  }

  int getMalus() => getHighestInjuryLevel()?.malus ?? 0;

  void tick(TickerEvent event) {
    if(event.unit != TickerEventUnit.day) return;
    if(event.type != TickerEventType.end) return;

    for(var entry in _injuries.entries) {
      var toRemove = <InflictedInjury>[];

      for(var i in entry.value) {
        i.remainingHealingDays -= 1;
        if(i.remainingHealingDays < 0) {
          toRemove.add(i);
        }
      }

      if(toRemove.isNotEmpty) {
        for (var i in toRemove) {
          entry.value.remove(i);
        }
        notifyListeners();
      }
    }
  }

  InjuryLevel _injuryLevelForDamage(int amount) {
    var range = _injuryLevels.lastKeyBefore(_InjuryRange(min: amount, max: 99999));
    if(range == null) throw ArgumentError('Impossible de trouver le niveau de blessures pour $amount dégats');
    var level = _injuryLevels[range]!;

    if(level.type == Injury.ignore) return level;

    while(level.end != -1) {
      var targetLevelCount = (_injuries[level.type] ?? []).length;
      if(targetLevelCount >= level.capacity) {
        range = _injuryLevels.firstKeyAfter(range!);
        if(range == null) {
          throw ArgumentError('Pas de niveau de blessure trouvé après ${level.type.title} (rang ${level.type.rank})');
        }
        level = _injuryLevels[range]!;
      }
      else {
        break;
      }
    }

    return level;
  }

  Map<String, dynamic> toJson() {
    var levels = <Map<String, dynamic>>[];
    var injuries = <String, List<Map<String, dynamic>>>{};

    for(var level in _injuryLevels.values) {
      levels.add(level.toJson());
    }

    for(var injury in _injuries.entries) {
      injuries[injury.key.name] = injury.value.map(
          (InflictedInjury i) => i.toJson()
        )
        .toList();
    }

    return <String, dynamic>{
      'levels': levels,
      'injuries': injuries,
    };
  }

  factory InjuryManager.fromJson(Map<String, dynamic> json) {
    if(!json.containsKey('levels')) {
      throw ArgumentError("Pas d'entrée 'levels' dans le JSON fourni");
    }
    if(json['levels']! is! List) {
      throw ArgumentError("L'entrée 'levels' dans le JSON n'est pas une liste");
    }

    var levels = <InjuryLevel>[];
    for(Map<String, dynamic> l in json['levels']) {
      var level = InjuryLevel.fromJson(l);
      levels.add(level);
    }

    var ret = InjuryManager(levels: levels);
    if(json.containsKey('injuries') && json['injuries']! is Map) {
      var injuries = <Injury, List<InflictedInjury>>{};
      for(var k in json['injuries'].keys) {
        injuries[Injury.values.byName(k)] =
          (json['injuries']![k] as List<dynamic>)
            .map((dynamic d) => InflictedInjury.fromJson(d as Map<String, dynamic>))
            .toList();
      }
      ret._injuries = injuries;
    }

    return ret;
  }
}

class _InjuryRange implements Comparable<_InjuryRange> {
  _InjuryRange({required this.min, required this.max});

  int min;
  int max;

  @override
  bool operator==(Object other) =>
      other is _InjuryRange && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  int compareTo(_InjuryRange other) => min - other.min;
}