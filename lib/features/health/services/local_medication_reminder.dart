import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef MedicationReminderStatus = ({
  int? minuteOfDay,
  bool armed,
  bool allowed,
  bool exact,
});

abstract interface class MedicationReminder {
  Future<MedicationReminderStatus> status(String medicationId);
  Future<bool> requestPermission();
  Future<bool> schedule(String medicationId, int minuteOfDay, DateTime? end);
  Future<void> cancel(String medicationId);
}

final localMedicationReminderProvider = Provider<MedicationReminder?>(
  (ref) => null,
);
