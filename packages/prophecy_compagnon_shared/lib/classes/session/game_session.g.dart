// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GameSession _$GameSessionFromJson(Map<String, dynamic> json) => GameSession(
  uuid: json['uuid'] as String?,
  master: json['master'] as String?,
  table: GameTable.fromJson(json['table'] as Map<String, dynamic>),
  scenario: json['scenario'] == null
      ? null
      : Scenario.fromJson(json['scenario'] as Map<String, dynamic>),
  startDate: KorDate.fromJson(json['start_date'] as Map<String, dynamic>),
  scenarioDay: (json['scenario_day'] as num?)?.toInt(),
  time: json['time'] == null
      ? null
      : KorTime.fromJson(json['time'] as Map<String, dynamic>),
  entities: json['entities'] == null
      ? null
      : SessionEntities.fromJson(json['entities'] as Map<String, dynamic>),
  chat: json['chat'] == null
      ? null
      : SessionChat.fromJson(json['chat'] as Map<String, dynamic>),
  diceThrowHistory: json['dice_throw_history'] == null
      ? null
      : DiceThrowHistory.fromJson(
          json['dice_throw_history'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GameSessionToJson(GameSession instance) =>
    <String, dynamic>{
      'uuid': instance.uuid,
      'master': instance.master,
      'table': instance.table.toJson(),
      'scenario': instance.scenario?.toJson(),
      'start_date': instance.startDate.toJson(),
      'scenario_day': instance.scenarioDay,
      'time': instance.time.toJson(),
      'entities': instance.entities.toJson(),
      'chat': instance.chat.toJson(),
      'dice_throw_history': instance.diceThrowHistory.toJson(),
    };
