import 'dart:convert';

/// Identity of the supported inbox producers, independent of display text.
abstract final class NotificationOccurrence {
  static String? key({
    required String id,
    required String moduleType,
    required DateTime? dueDate,
  }) {
    if (dueDate == null) return null;
    if (!_supported(moduleType, id)) {
      // Future/legacy types need an explicit occurrence contract before dismiss.
      return null;
    }
    return jsonEncode([1, id, moduleType, dueDate.microsecondsSinceEpoch]);
  }

  static DateTime? preciseDueDate(String? key, String id) {
    if (!isKeyForId(key, id)) return null;
    final parts = jsonDecode(key!) as List;
    return parts[3] is int
        ? DateTime.fromMicrosecondsSinceEpoch(parts[3] as int)
        : null;
  }

  static bool isKeyForId(Object? value, String id) {
    if (value is! String) return false;
    try {
      final parts = jsonDecode(value);
      if (parts is! List ||
          parts.length != 4 ||
          parts[0] != 1 ||
          parts[1] != id) {
        return false;
      }
      return parts[3] is int && _supported(parts[2], id);
    } on FormatException {
      return false;
    }
  }

  static bool isCommitment(String module, String id) =>
      (module == 'habits' && id.startsWith('habit_')) ||
      (module == 'studies' &&
          (id.startsWith('exam_') || id == 'study_review_daily')) ||
      (module == 'tasks' && id.startsWith('task_due_'));

  static bool _supported(Object? module, String id) =>
      (module is String && isCommitment(module, id)) ||
      (module == 'health' && id.startsWith('health_med_'));
}
