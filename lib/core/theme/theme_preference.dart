import 'dart:convert';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';
import 'life_theme.dart';

final themeAccessProvider = Provider<bool>(
  (ref) => ref.watch(planLimitsProvider) == PlanLimits.premium,
);
final themePreferenceProvider = NotifierProvider<ThemePreference, LifeTheme>(
  ThemePreference.new,
);
final themeNoticeProvider = StateProvider<bool>((ref) => false);

class ThemePreference extends Notifier<LifeTheme> {
  static const key = 'life_os.appearance.v1';
  LifeTheme _free = LifeTheme.original;
  int _revision = 0;
  bool _alive = true;
  Future<void> _pending = Future.value();
  @override
  LifeTheme build() {
    ref.onDispose(() => _alive = false);
    ref.listen(themeAccessProvider, (_, allowed) {
      if (!allowed && state.premium) _revoke();
    });
    _restore();
    return LifeTheme.original;
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_alive || _revision != 0) return;
      final raw = prefs.getString(key);
      if (raw == null) return;
      final data = jsonDecode(raw);
      if (data is! Map) return;
      final last = LifeTheme.parse(data['free']);
      if (last != null && !last.premium) _free = last;
      final saved = LifeTheme.parse(data['active']) ?? _free;
      if (saved.premium && !ref.read(themeAccessProvider)) {
        _revoke();
        return;
      }
      state = saved;
      if (!saved.premium) _free = saved;
    } catch (_) {
      /* Invalid preferences never prevent local startup. */
    }
  }

  void _revoke() {
    ref.read(themeNoticeProvider.notifier).state = true;
    apply(_free);
  }

  Future<bool> apply(LifeTheme value) async {
    if (value.premium && !ref.read(themeAccessProvider)) return false;
    _revision++;
    if (!value.premium) _free = value;
    state = value;
    final payload = jsonEncode({'active': value.id, 'free': _free.id});
    bool saved = false;
    _pending = _pending.then((_) async {
      try {
        saved = await (await SharedPreferences.getInstance()).setString(
          key,
          payload,
        );
      } catch (_) {
        saved = false;
      }
    });
    await _pending;
    return saved;
  }
}
