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

import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/dice/evaluate_dice_throw.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_matcher.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_modifier_enums.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_request.dart';
import 'package:prophecy_compagnon_shared/classes/dice/throw_result.dart';

part 'throw_modifier.g.dart';

typedef DiceThrowModifierJsonFactory = DiceThrowModifier Function(Map<String, dynamic>);

abstract class DiceThrowModifier {
  const DiceThrowModifier({
    this.target = DiceThrowModifierTarget.self,
    required this.type,
    required this.family,
    required this.label,
    required this.value,
    this.matcher,
    this.singleUse = false,
    this.alwaysApply = true,
    this.valueOverrideDiceThrowRequest,
    this.valueOverrideValidResults = const [DiceThrowResultType.success],
    this.valueOverride,
  });

  final DiceThrowModifierTarget target;
  final DiceThrowModifierType type;
  final DiceThrowModifierFamily family;
  final String label;
  final int value;
  final DiceThrowMatcher? matcher;
  final bool singleUse;
  final bool alwaysApply;
  final DiceThrowRequest? valueOverrideDiceThrowRequest;
  final List<DiceThrowResultType> valueOverrideValidResults;
  final int? valueOverride;

  String get suffix;

  String get id => '${type.name}.${family.name}.$suffix';

  Map<String, dynamic> diceThrowModifierToJson();

  factory DiceThrowModifier.fromJson(Map<String, dynamic> json) {
    if(!json.containsKey('_type')) {
      throw(ArgumentError('Missing "_type" key in JSON'));
    }
    return _modifierFactories[json['_type']]!(json);
  }

  Map<String, dynamic> toJson() {
    var ret = diceThrowModifierToJson();
    ret['_type'] = runtimeType.toString();
    return ret;
  }

  DiceThrowModifier? buildOverrideModifier({ required DiceThrowEvaluation evaluation }) {
    DiceThrowModifier? ret;

    if(valueOverride == null) return ret;

    if(valueOverrideValidResults.contains(evaluation.resultType)) {
      ret = GenericDiceThrowModifier(
        type: type,
        family: family,
        label: label,
        value: valueOverride!,
        name: suffix,
        alwaysApply: alwaysApply,
      );
    }

    return ret;
  }

  static void registerDiceThrowModifierJsonFactory(String name, DiceThrowModifierJsonFactory factory) =>
      _modifierFactories[name] = factory;

  static final Map<String, DiceThrowModifierJsonFactory> _modifierFactories =
      <String, DiceThrowModifierJsonFactory>{};
}

@JsonSerializable()
class GenericDiceThrowModifier extends DiceThrowModifier {
  const GenericDiceThrowModifier({
    super.target,
    required super.type,
    required super.family,
    required super.label,
    required super.value,
    super.singleUse,
    super.alwaysApply,
    super.valueOverrideDiceThrowRequest,
    super.valueOverrideValidResults,
    super.valueOverride,
    required this.name,
  });

  final String name;

  @override
  String get suffix => name;

  @override
  Map<String, dynamic> diceThrowModifierToJson() =>
      _$GenericDiceThrowModifierToJson(this);

  factory GenericDiceThrowModifier.fromJson(Map<String, dynamic> json) =>
      _$GenericDiceThrowModifierFromJson(json);
}

@JsonSerializable()
class EquipmentDiceThrowModifier extends DiceThrowModifier {
  const EquipmentDiceThrowModifier({
    super.target,
    required super.type,
    required super.family,
    required super.label,
    required super.value,
    super.matcher,
    super.alwaysApply,
    super.valueOverrideDiceThrowRequest,
    super.valueOverrideValidResults,
    super.valueOverride,
    required this.equipmentIdentifier,
  });

  final String equipmentIdentifier;

  @override
  String get suffix => equipmentIdentifier;

  @override
  Map<String, dynamic> diceThrowModifierToJson() =>
      _$EquipmentDiceThrowModifierToJson(this);

  factory EquipmentDiceThrowModifier.fromJson(Map<String, dynamic> json) =>
      _$EquipmentDiceThrowModifierFromJson(json);
}

@JsonSerializable()
class AdvantageDiceThrowModifier extends DiceThrowModifier {
  const AdvantageDiceThrowModifier({
    super.target,
    required super.type,
    required super.label,
    required super.value,
    super.matcher,
    super.alwaysApply,
    super.valueOverrideDiceThrowRequest,
    super.valueOverrideValidResults,
    super.valueOverride,
    required this.advantageSuffix,
  })
    : super(family: DiceThrowModifierFamily.advantage);

  final String advantageSuffix;

  @override
  String get suffix => advantageSuffix;

  @override
  Map<String, dynamic> diceThrowModifierToJson() =>
      _$AdvantageDiceThrowModifierToJson(this);

  factory AdvantageDiceThrowModifier.fromJson(Map<String, dynamic> json) =>
      _$AdvantageDiceThrowModifierFromJson(json);
}

@JsonSerializable()
class DisadvantageDiceThrowModifier extends DiceThrowModifier {
  const DisadvantageDiceThrowModifier({
    super.target,
    required super.type,
    required super.label,
    required super.value,
    super.matcher,
    super.alwaysApply,
    super.valueOverrideDiceThrowRequest,
    super.valueOverrideValidResults,
    super.valueOverride,
    required this.disadvantageSuffix,
  })
    : super(family: DiceThrowModifierFamily.disadvantage);

  final String disadvantageSuffix;

  @override
  String get suffix => disadvantageSuffix;

  @override
  Map<String, dynamic> diceThrowModifierToJson() =>
      _$DisadvantageDiceThrowModifierToJson(this);

  factory DisadvantageDiceThrowModifier.fromJson(Map<String, dynamic> json) =>
      _$DisadvantageDiceThrowModifierFromJson(json);
}