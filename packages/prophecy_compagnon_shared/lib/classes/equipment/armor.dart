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

import 'dart:developer';

import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_matchers/skill_family.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_modifier.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_modifier_enums.dart';
import 'package:prophecy_compagnon_shared/classes/entity/abilities.dart';
import 'package:prophecy_compagnon_shared/classes/entity/skill_family.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/enums.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/equipment.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/protection_provider.dart';
import 'package:prophecy_compagnon_shared/classes/object_location.dart';
import 'package:prophecy_compagnon_shared/classes/object_source.dart';
import 'package:prophecy_compagnon_shared/classes/storage/default_assets_store.dart';
import 'package:prophecy_compagnon_shared/classes/storage/storable.dart';
import 'package:synchronized/synchronized.dart';
import 'package:uuid/uuid.dart';

part 'armor.g.dart';

enum ArmorType {
  light(title: "Armure légère"),
  medium(title: "Armure moyenne"),
  heavy(title: "Armure lourde");

  const ArmorType({ required this.title });

  final String title;
}

class ArmorModelStore extends JsonStoreAdapter<ArmorModel> {
  @override
  String storeCategory() => 'armorModels';

  @override
  String key(ArmorModel object) => object.uuid;

  @override
  Future<ArmorModel> fromJsonRepresentation(Map<String, dynamic> j) async =>
      ArmorModel.fromJson(j);

  @override
  Future<Map<String, dynamic>> toJsonRepresentation(ArmorModel object) async =>
      object.toJson();
}

class _ArmorFactoryImplementation implements EquipmentFactoryImplementation {
  @override
  EquipmentModel? fromJson(Map<String, dynamic> json) =>
      ArmorModel.fromJson(json);

  @override
  EquipmentModel? model(String id) {
    return ArmorModel.get(id);
  }

  @override
  Equipment? forge(String id, Map<String, dynamic>? json) {
    var m = ArmorModel.get(id);
    if(m == null) return null;

    if(json != null && json.containsKey('uuid')) {
      return Armor(json['uuid'], model: m);
    }
    else {
      return Armor.create(model: m);
    }
  }

  @override
  Future<void> saveLocalModel(EquipmentModel model) async {
    if(model is! ArmorModel) return;
    await ArmorModel.saveLocalModel(model);
  }

  @override
  Future<void> deleteLocalModel(EquipmentModel model) async {
    if(model is! ArmorModel) return;
    await ArmorModel.deleteLocalModel(model.uuid);
  }

  @override
  Future<void> reloadFromStore(String uuid) async {
    await ArmorModel.reloadFromStore(uuid);
  }
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ArmorModel extends EquipableItemModel {
  factory ArmorModel({
    required String uuid,
    required String name,
    bool unique = false,
    required ObjectSource source,
    ObjectLocation location = ObjectLocation.memory,
    String description = '',
    required double weight,
    required int creationDifficulty,
    required int creationTime,
    required EquipmentAvailability villageAvailability,
    required EquipmentAvailability cityAvailability,
    int handiness = 0,
    EquipableItemLayer layer = EquipableItemLayer.normal,
    required EquipableItemSlot slot,
    required ArmorType type,
    required Map<Ability, int> requirements,
    required int protection,
    required int penalty,
    bool supportsMetal = false,
    EquipmentQuality? intrinsicResistance,
    List<EquipmentSpecialCapability>? special,
  })
  {
    var am = _cache[uuid]
        ?? ArmorModel._create(
          uuid: uuid,
          name: name,
          unique: unique,
          source: source,
          location: location,
          description: description,
          weight: weight,
          creationDifficulty: creationDifficulty,
          creationTime: creationTime,
          villageAvailability: villageAvailability,
          cityAvailability: cityAvailability,
          slot: slot,
          handiness: handiness,
          layer: layer,
          type: type,
          requirements: requirements,
          protection: protection,
          penalty: penalty,
          supportsMetal: supportsMetal,
          intrinsicResistance: intrinsicResistance,
          special: special,
        );
    _cache[am.uuid] = am;
    return am;
  }

  ArmorModel._create({
    required super.uuid,
    required super.name,
    super.unique,
    required super.source,
    super.location,
    super.description,
    required super.weight,
    required super.creationDifficulty,
    required super.creationTime,
    required super.villageAvailability,
    required super.cityAvailability,
    required super.slot,
    super.handiness = 0,
    super.layer,
    required this.type,
    required this.requirements,
    required this.protection,
    required this.penalty,
    super.supportsMetal,
    super.intrinsicResistance,
    super.special,
  });

  ArmorType type;
  Map<Ability,int> requirements;
  int protection;
  int penalty;

  @JsonKey(includeToJson: true)
  @override
  String get factory => 'armor';

  Armor instantiate() {
    return Armor.create(model: this);
  }

  static Iterable<String> ids() => _cache.keys;

  static Iterable<String> idsByType(ArmorType type) =>
    _cache.values
      .where(
          (ArmorModel am) => am.type == type
        )
      .map(
          (ArmorModel am) => am.uuid
      );

  static ArmorModel? get(String id) => _cache[id];

  static Future<void> init() async {
    // ignore:unused_local_variable
    var c = _cache;
    await loadAll();
  }

  static Future<void> loadAll() async {
    EquipmentFactory.instance.registerFactory('armor', _ArmorFactoryImplementation());

    await _loadLock.synchronized(() async {
      var assetFiles = [
        'armor.json',
      ];

      for (var f in assetFiles) {
        for (var model in await loadJSONAssetObjectList(f)) {
          try {
            // ignore:unused_local_variable
            var instance = ArmorModel.fromJson(model);
            _cache[instance.uuid] = instance;
          } catch (e, stacktrace) {
            log('Error loading armor ${model["name"]}: ${e.toString()}\n${stacktrace.toString()}');
          }
        }
      }

      for(var instance in (await ArmorModelStore().getAll())) {
        _cache[instance.uuid] = instance;
      }
    });
  }

  static Future<void> saveLocalModel(ArmorModel armor) async {
    await ArmorModelStore().save(armor);
    _cache[armor.uuid] = armor;
  }

  static Future<void> deleteLocalModel(String id) async {
    var armor = await ArmorModelStore().get(id);
    if(armor != null) await ArmorModelStore().delete(armor);
    _cache.remove(id);
  }

  static Future<void> reloadFromStore(String id) async {
    var m = await ArmorModelStore().get(id);
    if(m != null) _cache[id] = m;
  }

  static final Map<String, ArmorModel> _cache = <String, ArmorModel>{};
  static final _loadLock = Lock();

  factory ArmorModel.fromJson(Map<String, dynamic> json) =>
      _$ArmorModelFromJson(json);

  @override
  Map<String, dynamic> toJson() =>
      _$ArmorModelToJson(this);
}

class Armor extends EquipableItem implements ProtectionProvider {
  Armor(this._uuid, {
    required super.model,
    super.alias,
    super.quality,
    super.metal,
    int damages = 0,
    this.repairDifficultyMultiplier = 1,
  })
    : _damages = damages
  {
    _diceThrowModifier = EquipmentDiceThrowModifier(
      type: DiceThrowModifierType.malus,
      family: DiceThrowModifierFamily.movementPenalty,
      label: 'Encombrement (${model.name})',
      value: (model as ArmorModel).penalty,
      matcher: SkillFamilyDiceThrowMatcher(
        family: SkillFamily.mouvement,
      ),
      equipmentIdentifier: '${model.runtimeType}:${model.uuid}:${uuid()}',
    );
  }

  factory Armor.create({
    required EquipmentModel model,
    String? alias,
    EquipmentQuality quality = EquipmentQuality.normal,
    EquipmentMetal metal = EquipmentMetal.none,
    int damages = 0,
    int repairDifficultyMultiplier = 1,
  }) => Armor(
          const Uuid().v4().toString(),
          model: model,
          alias: alias,
          quality: quality,
          metal: metal,
          damages: damages,
          repairDifficultyMultiplier: repairDifficultyMultiplier,
        );

  int get damages => _damages;
  set damages(int v) =>
      v > (model as ArmorModel).protection
        ? _damages = (model as ArmorModel).protection
        : _damages = v;
  int _damages;

  int repairDifficultyMultiplier;

  @override
  String uuid() => _uuid;

  @override
  Map<Ability, int> equipRequirements() => (model as ArmorModel).requirements;

  @override
  void equiped(SupportsEquipableItem owner, EquipableItemSlot target) {
    super.equiped(owner, target);

    if(owner is EntityBase) {
      owner.addProtectionProvider(this);
      if((model as ArmorModel).penalty < 0) {
        owner.addThrowModifier(_diceThrowModifier);
      }
    }
  }

  @override
  void unequiped(SupportsEquipableItem owner) {
    super.unequiped(owner);

    if(owner is EntityBase) {
      owner.removeProtectionProvider(this);
      owner.removeThrowModifier(_diceThrowModifier.id);
    }
  }

  @override
  int protection() => (model as ArmorModel).protection - damages;

  final String _uuid;
  late final EquipmentDiceThrowModifier _diceThrowModifier;

  @override
  void restoreFromJson(Map<String, dynamic> json) {
    super.restoreFromJson(json);

    if(json.containsKey('damages') && json['damages'] is num) {
      damages = (json['damages'] as num).toInt();
    }

    if(json.containsKey('repair_difficulty_multiplier') && json['repair_difficulty_multiplier'] is num) {
      repairDifficultyMultiplier = (json['repair_difficulty_multiplier'] as num).toInt();
    }
  }

  factory Armor.fromJson(Map<String, dynamic> json) {
    var ret = (EquipmentFactory.instance.forgeEquipment(json['type'], json: json) as Armor);
    ret.restoreFromJson(json);
    return ret;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...(super.toJson()),
      'damages': damages,
      'repair_difficulty_multiplier': repairDifficultyMultiplier,
    };
  }
}