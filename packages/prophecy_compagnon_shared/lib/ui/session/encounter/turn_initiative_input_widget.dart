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

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:prophecy_compagnon_shared/classes/combat.dart';
import 'package:prophecy_compagnon_shared/classes/entity_base.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/enums.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/equipment.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/initiative_provider.dart';
import 'package:prophecy_compagnon_shared/classes/equipment/weapon.dart';
import 'package:prophecy_compagnon_shared/ui/custom_icons.dart';
import 'package:prophecy_compagnon_shared/ui/dice_roll_input.dart';

part 'turn_initiative_input_widget.g.dart';

const _initiativeTableCellPadding = EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0);

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ActionInitiative {
  const ActionInitiative({
    required this.raw,
    this.weaponModifier,
    this.damageMalus = 0,
  });

  final int raw;
  final int? weaponModifier;
  final int damageMalus;

  int get value =>
      raw
      + (weaponModifier ?? 0)
      + damageMalus;

  factory ActionInitiative.fromJson(Map<String, dynamic> json) =>
      _$ActionInitiativeFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ActionInitiativeToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class TurnInitiative {
  TurnInitiative({
    required this.dominantHand,
    this.weakHand,
  });

  List<ActionInitiative> dominantHand;
  ActionInitiative? weakHand;

  factory TurnInitiative.fromJson(Map<String, dynamic> json) =>
      _$TurnInitiativeFromJson(json);

  Map<String, dynamic> toJson() =>
      _$TurnInitiativeToJson(this);
}

class TurnInitiativeInputWidget extends StatefulWidget {
  const TurnInitiativeInputWidget({
    super.key,
    required this.entity,
    required this.dice,
    this.engagementRange,
    required this.onDone,
    this.random = false,
  });

  final EntityBase entity;
  final int dice;
  final WeaponRange? engagementRange;
  final void Function(TurnInitiative) onDone;
  final bool random;

  @override
  State<TurnInitiativeInputWidget> createState() => _TurnInitiativeInputWidgetState();
}

class _TurnInitiativeInputWidgetState extends State<TurnInitiativeInputWidget> {
  WeaponRange? selectedEngagementRange;

  late int dominantHandWeaponModifier;
  late String dominantHandWeaponModifierDescription;
  late List<int?> dominantHandDieResults;
  int dominantHandModifierIndex = -1;
  late List<bool> dominantHandKeptDice;

  bool showWeakHand = false;
  late int weakHandWeaponModifier;
  late String weakHandWeaponModifierDescription;
  int? weakHandDieResult;

  List<String> validationErrors = <String>[];
  bool canValidate = false;

  @override
  void initState() {
    super.initState();

    selectedEngagementRange = widget.engagementRange;
    updateForEngagementRange();

    dominantHandDieResults = List.generate(widget.dice, (_) => null);

    dominantHandKeptDice = List.generate(
        widget.dice, (_) => widget.dice > widget.entity.initiative ? false : true
    );

    updateCanValidate();
  }

  void updateForEngagementRange() {
    int? dhModifier;
    String? dhModifierDescription;
    int? whModifier;
    String? whModifierDescription;

    if(selectedEngagementRange != null) {
      for(var dp in widget.entity.damageProviderForHand(EquipableItemSlot.dominantHand)) {
        if(dp is Weapon) {
          var mod = dp.initiativeForRange(selectedEngagementRange!);
          if(dhModifier == null || mod > dhModifier) {
            dhModifier = mod;
            dhModifierDescription = dp.name;
          }
        }
      }

      bool weakHandFree = true;
      var dps = widget.entity.equipedForSlot(EquipableItemSlot.weakHand);
      for(var dp in dps) {
        if(dp is! Weapon) continue;

        if((dp.model as WeaponModel).handiness == 2) {
          weakHandFree = false;
        }

        var mod = (dp as InitiativeProvider).initiativeForRange(selectedEngagementRange!);
        if(whModifier == null || mod < whModifier) {
          whModifier = mod;
          whModifierDescription = (dp as EquipableItem).name;
        }
      }
      showWeakHand = weakHandFree && whModifier != null;
    }

    if(widget.dice == 1) dominantHandModifierIndex = 0;
    dominantHandWeaponModifier = dhModifier ?? 0;
    dominantHandWeaponModifierDescription = dhModifierDescription ?? "Pas de modificateur d'arme";

    weakHandWeaponModifier = whModifier ?? 0;
    weakHandWeaponModifierDescription = whModifierDescription ?? "Pas de modificateur d'arme";
  }

  void updateCanValidate() {
    var errors = <String>[];

    if(dominantHandDieResults.any((int? v) => v == null)) {
      errors.add("Lancer(s) de dé non renseigné(s) pour la main dominante");
    }

    if(dominantHandWeaponModifier != 0 && dominantHandModifierIndex == -1) {
      errors.add("Modificateur d'arme non appliqué pour la main dominante");
    }

    var selectedDice = dominantHandKeptDice
      .where((bool v) => v)
      .length;
    if(widget.dice > widget.entity.initiative) {
      if(selectedDice > widget.entity.initiative) {
        errors.add("Trop de dés sélectionnés (max. ${widget.entity.initiative})");
      }
      else if(selectedDice < widget.entity.initiative) {
        errors.add("Pas assez de dés sélectionnés (max. ${widget.entity.initiative})");
      }
    }

    if(showWeakHand && weakHandDieResult == null) {
      errors.add("Lancer de dé non renseigné pour la main faible");
    }

    validationErrors = errors;
  }

  ActionInitiative? actionInitiativeBuilder({
    int? raw,
    int? weaponModifier,
  }) {
    if(raw == null) {
      return null;
    }

    return ActionInitiative(
      raw: raw,
      weaponModifier: weaponModifier,
      damageMalus: widget.entity.damageMalus(),
    );
  }

  ActionInitiative? buildActionInitiative({ int? index, bool weakHand = false }) {
    if(weakHand) {
      return actionInitiativeBuilder(
        raw: weakHandDieResult,
        weaponModifier: weakHandWeaponModifier,
      );
    }
    else if(index != null) {
      return actionInitiativeBuilder(
        raw: dominantHandDieResults[index],
        weaponModifier: index == dominantHandModifierIndex
          ? dominantHandWeaponModifier
          : null,
      );
    }
    else {
      return null;
    }
  }

  List<Widget> createWeaponModifierRowWidgets() {
    var ret = <Widget>[];
    var theme = Theme.of(context);

    for(var i = 0; i < widget.dice; ++i) {
      if(dominantHandWeaponModifier == 0) {
        ret.add(
          SizedBox.shrink()
        );
      }
      else {
        var modifierSet = i == dominantHandModifierIndex;

        ret.add(
          Center(
            child: Tooltip(
              message: dominantHandWeaponModifierDescription,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    dominantHandModifierIndex = i;
                    updateCanValidate();
                  });
                },
                style: TextButton.styleFrom(
                  foregroundColor: modifierSet
                    ? theme.colorScheme.onPrimary
                    : theme.disabledColor,
                  backgroundColor: modifierSet
                    ? theme.colorScheme.primary
                    : null,
                  textStyle: theme.textTheme.bodySmall,
                  padding: const EdgeInsets.all(8.0),
                  minimumSize: Size.zero,
                ),
                child: Text(
                  '${dominantHandWeaponModifier > 0 ? "+" : ""}'
                  '${dominantHandWeaponModifier.toString()}',
                ),
              ),
            ),
          ),
        );
      }
    }

    if(showWeakHand) {
      if(weakHandWeaponModifier == 0) {
        ret.add(
          SizedBox.shrink()
        );
      }
      else {
        ret.add(
          Center(
            child: Tooltip(
              message: weakHandWeaponModifierDescription,
              child: TextButton(
                onPressed: null,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.onPrimary,
                  backgroundColor: theme.colorScheme.primary,
                  textStyle: theme.textTheme.bodySmall,
                  padding: const EdgeInsets.all(8.0),
                  minimumSize: Size.zero,
                ),
                child: Text(
                  '${weakHandWeaponModifier > 0 ? "+" : ""}'
                  '${weakHandWeaponModifier.toString()}',
                ),
              ),
            ),
          ),
        );
      }
    }

    return ret;
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    var engagementRangeEntries = <DropdownMenuEntry<WeaponRange?>>[
      DropdownMenuEntry(value: null, label: 'Pas engagé')
    ];
    for(var r in WeaponRange.values) {
      engagementRangeEntries.add(
        DropdownMenuEntry(value: r, label: r.title)
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          spacing: 12.0,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.entity.name,
                  style: theme.textTheme.bodyLarge!
                    .copyWith(fontWeight: FontWeight.bold),
                ),
                DropdownMenu<WeaponRange?>(
                  label: Text(
                    'Distance de combat',
                    style: theme.textTheme.bodySmall,
                  ),
                  textStyle: theme.textTheme.bodySmall,
                  inputDecorationTheme: const InputDecorationTheme(
                    border: OutlineInputBorder(),
                    isCollapsed: true,
                    constraints: BoxConstraints(maxHeight: 36.0),
                    contentPadding: EdgeInsets.all(12.0),
                  ),
                  dropdownMenuEntries: engagementRangeEntries,
                  onSelected: (WeaponRange? r) {
                    setState(() {
                      selectedEngagementRange = r;
                      updateForEngagementRange();
                    });
                  },
                ),
                Text(
                  'Initiative : ${widget.entity.initiative}',
                  style: theme.textTheme.bodySmall,
                ),
                Text(
                  'Mod. blessures : ${widget.entity.damageMalus()}',
                  style: theme.textTheme.bodySmall,
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(CustomIcons.d10),
                      tooltip: "Tirer les initiatives",
                      onPressed: () {
                        setState(() {
                          for(var i = 0; i < widget.dice; ++i) {
                            dominantHandDieResults[i] = Random().nextInt(10) + 1;
                          }

                          if(showWeakHand) {
                            weakHandDieResult = Random().nextInt(10) + 1;
                          }

                          updateCanValidate();
                        });
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.check),
                      tooltip: validationErrors.isEmpty
                        ? "Valider"
                        : "Impossible de valider :\n  * ${validationErrors.join('\n  * ')}",
                      onPressed: validationErrors.isNotEmpty ? null : () {
                        var dhInit = <ActionInitiative>[];
                        ActionInitiative? whInit;

                        for(var i = 0; i < widget.dice; ++i) {
                          if(!dominantHandKeptDice[i]) continue;

                          dhInit.add(buildActionInitiative(index: i)!);
                        }

                        if(showWeakHand) {
                          whInit = buildActionInitiative(weakHand: true);
                        }

                        widget.onDone(
                          TurnInitiative(
                            dominantHand: dhInit,
                            weakHand: whInit,
                          )
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black54),
                borderRadius: BorderRadius.circular(4.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Table(
                  defaultColumnWidth: IntrinsicColumnWidth(),
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: [
                    TableRow(
                      children: [
                        SizedBox.shrink(),
                        for(var i = 0; i < widget.dice; ++i)
                          Center(
                            child: Padding(
                              padding: _initiativeTableCellPadding,
                              child: Text(
                                'Dé ${i+1}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ),
                        if(showWeakHand)
                          Center(
                            child: Padding(
                              padding: _initiativeTableCellPadding,
                              child: Text(
                                'Main faible',
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ),
                      ],
                    ),
                    TableRow(
                      children: [
                        Text(
                          'Jet',
                          style: theme.textTheme.bodySmall,
                        ),
                        for(var i = 0; i < widget.dice; ++i)
                          Center(
                            child: Padding(
                              padding: _initiativeTableCellPadding,
                              child: DiceRollInputWidget(
                                initialValue: dominantHandDieResults[i],
                                onValueSelected: (int v) {
                                  setState(() {
                                    dominantHandDieResults[i] = v;
                                    updateCanValidate();
                                  });
                                },
                              ),
                            ),
                          ),
                        if(showWeakHand)
                          Center(
                            child: Padding(
                              padding: _initiativeTableCellPadding,
                              child: DiceRollInputWidget(
                                initialValue: weakHandDieResult,
                                onValueSelected: (int v) {
                                  setState(() {
                                    weakHandDieResult = v;
                                    updateCanValidate();
                                  });
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                    if(dominantHandWeaponModifier != 0 || weakHandWeaponModifier != 0)
                      TableRow(
                        children: [
                          Text(
                            'Mod. arme',
                            style: theme.textTheme.bodySmall,
                          ),
                          ...createWeaponModifierRowWidgets(),
                        ]
                      ),
                    TableRow(
                      children: [
                        Text(
                          'Total',
                          style: theme.textTheme.bodySmall,
                        ),
                        for(var i = 0; i < widget.dice; ++i)
                          Center(
                            child: Padding(
                              padding: _initiativeTableCellPadding,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4.0),
                                child: Material(
                                  color: dominantHandKeptDice[i] ? theme.colorScheme.tertiary : theme.disabledColor,
                                  child: InkWell(
                                    onTap: widget.dice == widget.entity.initiative ? null : () {
                                      setState(() {
                                        dominantHandKeptDice[i] = !dominantHandKeptDice[i];
                                        updateCanValidate();
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                                      child: Center(
                                        child: Text(
                                          dominantHandDieResults[i] == null
                                            ? '?'
                                            : buildActionInitiative(index: i)!.value.toString(),
                                          style: theme.textTheme.bodyLarge!
                                            .copyWith(color: theme.colorScheme.onTertiary),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if(showWeakHand)
                          Center(
                            child: Padding(
                              padding: _initiativeTableCellPadding,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.tertiaryFixed,
                                  borderRadius: BorderRadius.circular(4.0),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                                  child: Text(
                                    weakHandDieResult == null
                                      ? '?'
                                      : buildActionInitiative(weakHand: true)!.value.toString(),
                                    style: theme.textTheme.bodyLarge!
                                      .copyWith(color: theme.colorScheme.onTertiaryFixed),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ]
                    ),
                  ],
                )
              ),
            ),
          ],
        ),
      ),
    );
  }
}