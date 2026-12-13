import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/habits/data/models/habit_model.dart';
import 'package:life_os/features/habits/presentation/providers/habits_provider.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/home/domain/daily_score.dart';
import 'package:life_os/features/home/presentation/providers/local_daily_score.dart';
import 'package:life_os/features/tasks/data/models/task_model.dart';
import 'package:life_os/features/tasks/presentation/providers/tasks_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final today = DateTime(2026, 12, 13, 12);
  TaskModel task(String id, DateTime date, bool done) => TaskModel(
    id: id,
    title: id,
    priority: 'low',
    isCompleted: done,
    date: date,
  );
  HabitModel habit(String id, List<String> dates) =>
      HabitModel(id: id, title: id, completedDates: dates);

  test('counts only today, once per activity, using the civil time zone', () {
    final score = calculateDailyScore(
      now: today.toUtc(),
      tasks: [
        task('done', DateTime(2026, 12, 13, 23, 59).toUtc(), true),
        task('done', today, true),
        task('open', today, false),
        task('overdue', DateTime(2026, 12, 12, 23, 59), true),
        task('next', DateTime(2026, 12, 14), true),
      ],
      habits: [
        habit('reading', ['2026-12-13', '2026-12-13']),
        habit('gym', ['2026-12-13', '2026-12-12']),
        habit('music', ['2026-12-13', '2026-12-14']),
      ],
    );
    expect(score, (tasks: 2, completedTasks: 1, habits: 3, completedHabits: 3));
    expect(score.fraction, .8);
  });

  test('distinguishes no activities from pending activities at zero', () {
    expect(
      calculateDailyScore(now: today, tasks: [], habits: []).fraction,
      isNull,
    );
    expect(
      calculateDailyScore(
        now: today,
        tasks: [],
        habits: [
          habit('gym', ['2026-12-12', '2026-12-14']),
        ],
      ).fraction,
      0,
    );
  });

  testWidgets('reacts to toggle, undo and the next day', (tester) async {
    var clock = today;
    final tasks = StreamController<List<TaskModel>>(sync: true);
    final habits = StreamController<List<HabitModel>>(sync: true);
    final container = ProviderContainer(
      overrides: [
        healthDayClockProvider.overrideWithValue(() => clock),
        tasksStreamProvider.overrideWith((ref) => tasks.stream),
        habitsStreamProvider.overrideWith((ref) => habits.stream),
      ],
    );
    final sub = container.listen(localDailyScoreProvider, (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pump();
    final pending = [task('work', today, false)];
    tasks.add(pending);
    habits.add([habit('gym', [])]);
    await tester.pump();
    expect(sub.read().requireValue.fraction, 0);

    habits.add([
      habit('gym', ['2026-12-13']),
    ]);
    await tester.pump();
    expect(sub.read().requireValue.fraction, .5);
    tasks.add([task('work', today, true)]);
    await tester.pump();
    expect(sub.read().requireValue.fraction, 1);
    tasks.add(pending);
    habits.add([habit('gym', [])]);
    await tester.pump();
    expect(sub.read().requireValue.fraction, 0);

    clock = DateTime(2026, 12, 14);
    await tester.pump(const Duration(seconds: 30));
    await tester.pump();
    expect(sub.read().requireValue, (
      tasks: 0,
      completedTasks: 0,
      habits: 1,
      completedHabits: 0,
    ));
    sub.close();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    unawaited(tasks.close());
    unawaited(habits.close());
  });
}
