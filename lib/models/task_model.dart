import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  TimeOfDay startTime;

  @HiveField(5)
  TimeOfDay endTime;

  @HiveField(6)
  String category;

  @HiveField(7)
  String status;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.category,
    this.status = 'To Do',
  });
}
