import 'package:flutter/material.dart' show DateUtils;
import 'package:intl/intl.dart';
import 'package:life_os/features/habits/data/models/habit_model.dart';
import 'package:life_os/features/tasks/data/models/task_model.dart';

typedef DailyScore = ({
  int tasks,
  int completedTasks,
  int habits,
  int completedHabits,
});

extension DailyScoreProgress on DailyScore {
  double? get fraction => tasks + habits == 0
      ? null
      : (completedTasks + completedHabits) / (tasks + habits);
}

DailyScore calculateDailyScore({
  required Iterable<TaskModel> tasks,
  required Iterable<HabitModel> habits,
  required DateTime now,
}) {
  final day = now.toLocal();
  final dateKey = DateFormat('yyyy-MM-dd').format(day);
  final plannedTasks = {
    for (final task in tasks)
      if (DateUtils.isSameDay(task.date.toLocal(), day)) task.id: task,
  };
  final plannedHabits = {for (final habit in habits) habit.id: habit};
  return (
    tasks: plannedTasks.length,
    completedTasks: plannedTasks.values
        .where((task) => task.isCompleted)
        .length,
    habits: plannedHabits.length,
    completedHabits: plannedHabits.values
        .where((habit) => habit.completedDates.contains(dateKey))
        .length,
  );
}
