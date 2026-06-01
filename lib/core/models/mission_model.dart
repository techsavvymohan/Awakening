import 'package:hive/hive.dart';

part 'mission_model.g.dart';

@HiveType(typeId: 1)
class MissionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String category;

  @HiveField(4)
  int xpReward;

  @HiveField(5)
  bool isCompleted;

  @HiveField(6)
  String difficulty;

  @HiveField(7)
  String statKey;

  @HiveField(8)
  int statGain;

  @HiveField(9)
  DateTime date;

  @HiveField(10)
  bool isPremium;

  @HiveField(11)
  String? targetValue;

  MissionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.xpReward,
    this.isCompleted = false,
    required this.difficulty,
    required this.statKey,
    required this.statGain,
    required this.date,
    this.isPremium = false,
    this.targetValue,
  });
}
