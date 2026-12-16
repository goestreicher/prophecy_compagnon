// GENERATED CODE - DO NOT EDIT

import "package:prophecy_compagnon_shared/classes/dice/throw_modifier.dart";

void registerDiceThrowModifiers() {
  DiceThrowModifier.registerDiceThrowModifierJsonFactory(
    "GenericDiceThrowModifier",
    (Map<String, dynamic> json) => GenericDiceThrowModifier.fromJson(json),
  );

  DiceThrowModifier.registerDiceThrowModifierJsonFactory(
    "EquipmentDiceThrowModifier",
    (Map<String, dynamic> json) => EquipmentDiceThrowModifier.fromJson(json),
  );

  DiceThrowModifier.registerDiceThrowModifierJsonFactory(
    "AdvantageDiceThrowModifier",
    (Map<String, dynamic> json) => AdvantageDiceThrowModifier.fromJson(json),
  );

  DiceThrowModifier.registerDiceThrowModifierJsonFactory(
    "DisadvantageDiceThrowModifier",
    (Map<String, dynamic> json) => DisadvantageDiceThrowModifier.fromJson(json),
  );

}
