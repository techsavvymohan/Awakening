import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int level;

  @HiveField(3)
  int currentXP;

  @HiveField(4)
  int totalXP;

  @HiveField(5)
  String rank;

  @HiveField(6)
  int streakDays;

  @HiveField(7)
  DateTime? lastActiveDate;

  @HiveField(8)
  bool isPremium;

  @HiveField(9)
  Map<String, int> stats;

  @HiveField(10)
  List<String> unlockedAchievements;

  @HiveField(11)
  int totalQuestsCompleted;

  @HiveField(12)
  DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    this.level = 1,
    this.currentXP = 0,
    this.totalXP = 0,
    this.rank = 'Novice',
    this.streakDays = 0,
    this.lastActiveDate,
    this.isPremium = false,
    Map<String, int>? stats,
    List<String>? unlockedAchievements,
    this.totalQuestsCompleted = 0,
    DateTime? createdAt,
  })  : stats = stats ??
            {
              'strength': 1,
              'endurance': 1,
              'agility': 1,
              'discipline': 1,
              'knowledge': 1,
              'wealth': 1,
              'health': 1,
            },
        unlockedAchievements = unlockedAchievements ?? [],
        createdAt = createdAt ?? DateTime.now();
}
