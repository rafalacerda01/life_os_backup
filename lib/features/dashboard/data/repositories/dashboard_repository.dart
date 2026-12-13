import 'dart:math' as math;
import 'package:life_os/features/home/domain/daily_score.dart';

import 'package:life_os/features/finance/domain/transaction_amount.dart';
import 'package:life_os/features/dashboard/data/models/dashboard_model.dart';

class DashboardRepository {
  DashboardModel generateDashboard({
    required List<dynamic> transactions,
    required dynamic studyData,
    required dynamic healthData,
    required List<dynamic> taskList,
    required List<dynamic> medicationsList,
    int waterGoalMl = 3000,
    DailyScore? dailyScore,
  }) {
    final totals = totalTransactionsInCents(
      transactions.map(
        (transaction) => (
          type: transaction.type as String,
          amount: transaction.amount as num,
        ),
      ),
    );
    final balanceCents = totals.income - totals.expense;

    // 2. Cálculos de produtividade e scores
    final rawStudyProgress = (studyData?.progress as num?)?.toDouble() ?? 0.0;
    if (!rawStudyProgress.isFinite) {
      throw const FormatException('Progresso de estudo inválido.');
    }
    final studyProgress = rawStudyProgress.clamp(0.0, 1.0).toDouble();
    double studyRatio = studyProgress * 100;
    double productivityScore = 0.0;

    bool hasTasks = taskList.isNotEmpty;
    bool hasStudyGoals =
        studyProgress > 0.0 || (studyData != null && studyData.reviewQueue > 0);
    final hasProductivityData = hasTasks || hasStudyGoals;

    if (!hasTasks && !hasStudyGoals) {
      productivityScore = 0.0;
    } else if (!hasTasks) {
      productivityScore = studyRatio.clamp(0.0, 100.0);
    } else if (!hasStudyGoals) {
      final completed = taskList.where((t) => t.isCompleted).length;
      double taskCompletionRatio = (completed / taskList.length) * 100;
      productivityScore = taskCompletionRatio.clamp(0.0, 100.0);
    } else {
      final completed = taskList.where((t) => t.isCompleted).length;
      double taskCompletionRatio = (completed / taskList.length) * 100;

      productivityScore = ((taskCompletionRatio * 0.7) + (studyRatio * 0.3))
          .clamp(0.0, 100.0);
    }

    // 3. Cálculos de Saúde e Finanças (Scores)
    final double waterScore = _calculateWaterScore(healthData, waterGoalMl);
    final double moodScore = _calculateMoodScore(healthData);
    final hasWaterData = _hasWaterData(healthData);
    final hasMoodData = _hasMoodData(healthData);
    final hasHealthData = hasWaterData || hasMoodData;
    final double healthScore;
    if (hasWaterData && hasMoodData) {
      healthScore = waterScore + moodScore;
    } else if (hasWaterData) {
      healthScore = waterScore / 50 * 100;
    } else if (hasMoodData) {
      healthScore = moodScore / 50 * 100;
    } else {
      healthScore = 0.0;
    }

    final hasFinancialData = totals.count > 0;
    final double financialScore = totals.income > 0
        ? ((balanceCents / totals.income) * 100).clamp(0.0, 100.0)
        : 0.0;

    return DashboardModel(
      productivityScore: dailyScore == null
          ? productivityScore
          : (dailyScore.fraction ?? 0) * 100,
      hasProductivityData: dailyScore == null
          ? hasProductivityData
          : dailyScore.fraction != null,
      healthScore: healthScore.clamp(0.0, 100.0),
      hasHealthData: hasHealthData,
      financialScore: financialScore,
      hasFinancialData: hasFinancialData,
      studyStreak: studyData?.streak ?? 0,
      studyReviewQueue: studyData?.reviewQueue ?? 0,
      studyProgress: studyProgress,
      activeMedications: medicationsList.length,
      mood: healthData?.mood ?? "—",
      financeBalance: balanceCents / 100,
      transactionsCount: totals.count,
    );
  }

  double _calculateWaterScore(dynamic healthData, int waterGoalMl) {
    final rawWaterIntake = healthData?.waterIntakeMl;
    final waterIntakeMl = _readPositiveInt(rawWaterIntake, fallback: 0);

    final goal = waterGoalMl > 0 ? waterGoalMl : 3000;
    return ((waterIntakeMl.clamp(0, goal) / goal) * 50).toDouble();
  }

  double _calculateMoodScore(dynamic healthData) {
    final mood = healthData?.mood?.toString().trim();

    switch (mood) {
      case 'Radiante':
        return 50.0;
      case 'Focado':
        return 40.0;
      case 'Neutro':
        return 30.0;
      case 'Cansado':
        return 20.0;
      case 'Estressado':
        return 10.0;
      case null:
      case '':
      case '—':
      case 'Sem registro':
        return 0.0;
      default:
        return 0.0;
    }
  }

  bool _hasWaterData(dynamic healthData) {
    return _readPositiveInt(healthData?.waterIntakeMl, fallback: 0) > 0;
  }

  bool _hasMoodData(dynamic healthData) {
    final mood = healthData?.mood?.toString().trim() ?? '';
    return mood.isNotEmpty && mood != '—' && mood != 'Sem registro';
  }

  int _readPositiveInt(dynamic value, {required int fallback}) {
    if (value is num && value.isFinite) {
      return math.max(0, value.toInt());
    }

    return math.max(0, int.tryParse(value?.toString() ?? '') ?? fallback);
  }
}
