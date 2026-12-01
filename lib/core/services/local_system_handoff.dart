/// Classifies Android UI opened by Life OS for the entry presentation only.
/// Device authentication and lifecycle locks continue to make their own decisions.
abstract final class LocalSystemHandoff {
  static final _pending = <Object>{};
  static DateTime? _recentReturn;

  static Future<T> run<T>(
    Future<T> Function() open, {
    bool Function(T)? didOpen,
  }) async {
    final ticket = Object();
    _pending.add(ticket);
    var expectsDeparture = false;
    try {
      final result = await open();
      expectsDeparture = didOpen?.call(result) ?? true;
      return result;
    } finally {
      // Some platform calls return as soon as Android accepts the intent.
      if (_pending.remove(ticket) && expectsDeparture)
        _recentReturn = DateTime.now();
    }
  }

  static bool consumeBackground() {
    final recent = _recentReturn;
    final expected =
        _pending.isNotEmpty ||
        (recent != null &&
            DateTime.now().difference(recent) < const Duration(seconds: 1));
    clear();
    return expected;
  }

  static void clear() {
    _pending.clear();
    _recentReturn = null;
  }
}
