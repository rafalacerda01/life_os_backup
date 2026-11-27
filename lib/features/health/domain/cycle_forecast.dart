// A civil date is stored as yyyy-mm-dd. UTC is used only for calendar
// arithmetic, so DST and timezone changes cannot move an existing record.
DateTime cycleCivilDate(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day);
String cycleDayKey(DateTime day) =>
    cycleCivilDate(day).toIso8601String().substring(0, 10);

typedef CycleForecast = ({
  DateTime nextPeriod,
  DateTime predictedPeriodEnd,
  DateTime? ovulation,
  DateTime? fertileFrom,
  DateTime? fertileThrough,
});

CycleForecast? estimateCycle({
  required DateTime today,
  required Iterable<DateTime> periodStarts,
  required int usualCycleDays,
  required int usualPeriodDays,
  required bool contraceptiveTracking,
}) {
  final day = cycleCivilDate(today);
  final starts = periodStarts.map(cycleCivilDate).toSet().toList()..sort();
  if (starts.length < 3 ||
      starts.last.isAfter(day) ||
      usualCycleDays < 21 ||
      usualCycleDays > 45 ||
      usualPeriodDays < 1 ||
      usualPeriodDays > 10 ||
      usualPeriodDays >= usualCycleDays) {
    return null;
  }

  final intervals = [
    for (
      var i = starts.length > 6 ? starts.length - 5 : 1;
      i < starts.length;
      i++
    )
      starts[i].difference(starts[i - 1]).inDays,
  ]..sort();
  final observed = intervals[intervals.length ~/ 2];
  if (intervals.first < 21 ||
      intervals.last > 45 ||
      intervals.last - intervals.first > 4 ||
      (usualCycleDays - observed).abs() > 4 ||
      day.difference(starts.last).inDays >= observed) {
    return null;
  }

  final next = starts.last.add(Duration(days: observed));
  final canEstimateFertility =
      !contraceptiveTracking &&
      intervals.length >= 3 &&
      intervals.first >= 26 &&
      intervals.last <= 32 &&
      intervals.last - intervals.first <= 3 &&
      usualCycleDays >= 26 &&
      usualCycleDays <= 32;
  final ovulation = canEstimateFertility
      ? next.subtract(const Duration(days: 14))
      : null;
  return (
    nextPeriod: next,
    predictedPeriodEnd: next.add(Duration(days: usualPeriodDays - 1)),
    ovulation: ovulation,
    fertileFrom: ovulation?.subtract(const Duration(days: 5)),
    fertileThrough: ovulation?.add(const Duration(days: 1)),
  );
}
