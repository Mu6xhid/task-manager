import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

class TimeOfDayAdapter extends TypeAdapter<TimeOfDay> {
  @override
  final int typeId = 1;

  @override
  TimeOfDay read(BinaryReader reader) {
    final totalMinutes = reader.readInt();
    final clampedMinutes = totalMinutes.clamp(
      0,
      TimeOfDay.hoursPerDay * TimeOfDay.minutesPerHour - 1,
    );

    return TimeOfDay(
      hour: clampedMinutes ~/ TimeOfDay.minutesPerHour,
      minute: clampedMinutes % TimeOfDay.minutesPerHour,
    );
  }

  @override
  void write(BinaryWriter writer, TimeOfDay obj) {
    final totalMinutes = obj.hour * TimeOfDay.minutesPerHour + obj.minute;
    writer.writeInt(totalMinutes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeOfDayAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
