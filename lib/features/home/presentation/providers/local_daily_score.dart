import 'dart:async';

import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/features/habits/presentation/providers/habits_provider.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/tasks/presentation/providers/tasks_provider.dart';

import '../../domain/daily_score.dart';

final localActivityDayProvider = Provider.autoDispose<DateTime>((ref) {
  final now = ref.watch(healthDayClockProvider);
  ({DateTime day, Duration offset}) calendar() {
    final local = now().toLocal();
    return (day: DateUtils.dateOnly(local), offset: local.timeZoneOffset);
  }

  final current = calendar();
  void check() {
    if (calendar() != current) ref.invalidateSelf();
  }

  final listener = _DayResumeObserver(check);
  WidgetsBinding.instance.addObserver(listener);
  final timer = Timer.periodic(const Duration(seconds: 30), (_) => check());
  ref.onDispose(() => WidgetsBinding.instance.removeObserver(listener));
  ref.onDispose(timer.cancel);
  return current.day;
});

class _DayResumeObserver with WidgetsBindingObserver {
  _DayResumeObserver(this.check);

  final VoidCallback check;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }
}

final localDailyScoreProvider = Provider.autoDispose<AsyncValue<DailyScore>>((
  ref,
) {
  final day = ref.watch(localActivityDayProvider);
  final tasks = ref.watch(tasksStreamProvider);
  final habits = ref.watch(habitsStreamProvider);
  if (tasks.hasError) return AsyncError(tasks.error!, tasks.stackTrace!);
  if (habits.hasError) return AsyncError(habits.error!, habits.stackTrace!);
  if (!tasks.hasValue || !habits.hasValue) return const AsyncLoading();
  return AsyncData(
    calculateDailyScore(
      tasks: tasks.requireValue,
      habits: habits.requireValue,
      now: day,
    ),
  );
});
