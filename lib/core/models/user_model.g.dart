// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      name: fields[1] as String,
      level: fields[2] == null ? 1 : fields[2] as int,
      currentXP: fields[3] == null ? 0 : fields[3] as int,
      totalXP: fields[4] == null ? 0 : fields[4] as int,
      rank: fields[5] == null ? 'Novice' : fields[5] as String,
      streakDays: fields[6] == null ? 0 : fields[6] as int,
      lastActiveDate: fields[7] as DateTime?,
      isPremium: fields[8] == null ? false : fields[8] as bool,
      stats: (fields[9] as Map?)?.cast<String, int>(),
      unlockedAchievements: (fields[10] as List?)?.cast<String>(),
      totalQuestsCompleted: fields[11] == null ? 0 : fields[11] as int,
      createdAt: fields[12] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.level)
      ..writeByte(3)
      ..write(obj.currentXP)
      ..writeByte(4)
      ..write(obj.totalXP)
      ..writeByte(5)
      ..write(obj.rank)
      ..writeByte(6)
      ..write(obj.streakDays)
      ..writeByte(7)
      ..write(obj.lastActiveDate)
      ..writeByte(8)
      ..write(obj.isPremium)
      ..writeByte(9)
      ..write(obj.stats)
      ..writeByte(10)
      ..write(obj.unlockedAchievements)
      ..writeByte(11)
      ..write(obj.totalQuestsCompleted)
      ..writeByte(12)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
