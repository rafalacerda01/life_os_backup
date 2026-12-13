import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'local_app_theme.dart';

enum LifeTheme {
  original(
    'original',
    'Life OS Original',
    'Azul profundo e violeta elétrico',
    false,
    0xFF070B14,
    0xFF11182E,
    0xFFB026FF,
    0xFF5D0EFF,
    0xFFD9A7FF,
    0xFFFFFFFF,
    0xB3FFFFFF,
  ),
  light(
    'pure_light',
    'Pure Light',
    'Luz natural e azul nítido',
    false,
    0xFFF4F7FB,
    0xFFFFFFFF,
    0xFF205AD6,
    0xFF133DA5,
    0xFF1746B0,
    0xFF111827,
    0xFF415269,
  ),
  midnight(
    'midnight_amoled',
    'Midnight AMOLED',
    'Preto absoluto e azul elétrico',
    false,
    0xFF000000,
    0xFF0D1117,
    0xFF239AFF,
    0xFF67C5FF,
    0xFF80C8FF,
    0xFFF5F7FA,
    0xFFABBBCB,
  ),
  aurora(
    'aurora_borealis',
    'Aurora Borealis',
    'Verde aurora, ciano e violeta',
    true,
    0xFF07111F,
    0xFF101C32,
    0xFF46F5B0,
    0xFF38CFF5,
    0xFFC3A2FF,
    0xFFF4FBFF,
    0xFFB3C6DE,
  ),
  gold(
    'royal_gold',
    'Royal Gold',
    'Bronze e reflexos de ouro',
    true,
    0xFF100D09,
    0xFF1D1810,
    0xFFD4AF37,
    0xFFF5D77A,
    0xFFF5D77A,
    0xFFF6EEDD,
    0xFFD1C2A7,
  ),
  ocean(
    'ocean_infinity',
    'Ocean Infinity',
    'Turquesa sobre azul-petróleo',
    true,
    0xFF031923,
    0xFF082C3C,
    0xFF20E3D2,
    0xFF00B8E6,
    0xFF77E5FF,
    0xFFEAF9FC,
    0xFFAFD3DB,
  );

  const LifeTheme(
    this.id,
    this.title,
    this.description,
    this.premium,
    this.bg,
    this.panel,
    this.keyColor,
    this.start,
    this.detail,
    this.ink,
    this.muted,
  );
  final String id, title, description;
  final bool premium;
  final int bg, panel, keyColor, start, detail, ink, muted;
  static LifeTheme? parse(Object? id) =>
      values.where((t) => t.id == id).firstOrNull;
  Color surface(Color originalColor) => this == original ? originalColor : card;
  Color subtle(Color originalColor) =>
      this == original ? originalColor : subtitle;
  Color tone(Color originalColor, Color lightColor) =>
      this == light ? lightColor : originalColor;
  Color get success => tone(const Color(0xff45e6a3), const Color(0xff006443));
  Color get danger => tone(const Color(0xffff5c70), const Color(0xffab183a));
  Color get income => tone(const Color(0xff69e6b6), const Color(0xff006443));
  Color get expense => tone(const Color(0xffff6b8a), const Color(0xffab183a));
  Color originalAccent(Color value) => this == original ? value : accent;
  Color get health => tone(const Color(0xff10b981), const Color(0xff007054));
  Color get mood => tone(const Color(0xffc58cff), const Color(0xff6630ac));
  Color get hydration => tone(const Color(0xff5ea8ff), const Color(0xff1558ae));
  Color get medication =>
      tone(const Color(0xff63d6b0), const Color(0xff006349));
  Color get cycle => tone(const Color(0xfff08bb3), const Color(0xffaa255e));
  Color get attention => tone(Colors.amberAccent, const Color(0xff894700));
  Color get information => tone(Colors.blueAccent, const Color(0xff1649a4));
  Color get warning => tone(Colors.redAccent, const Color(0xffab183a));
  Color get glow => this == aurora ? const Color(0xff9b5cff) : gradient;
  Color get background => Color(bg);
  Color get card => Color(panel);
  Color get accent => Color(keyColor);
  Color get gradient => Color(start);
  Color get secondary => Color(detail);
  Color get text => Color(ink);
  Color get subtitle => Color(muted);
  Color get onAction =>
      this == light || this == original ? Colors.white : Colors.black;
  ThemeData build({String? fontFamily}) {
    final base = localAppTheme(
      background: background,
      surface: card,
      accent: accent,
      readableAccent: secondary,
      text: text,
      fontFamily: fontFamily,
      lightMode: this == light,
    );
    final scheme = base.colorScheme;
    return base.copyWith(
      extensions: [LifePalette(this)],
      colorScheme: this == original
          ? scheme
          : scheme.copyWith(
              onSurfaceVariant: subtitle,
              onPrimary: onAction,
              onSecondary: onAction,
              outline: subtitle,
            ),
      snackBarTheme: this == original
          ? null
          : SnackBarThemeData(
              backgroundColor: card,
              contentTextStyle: TextStyle(color: text),
              actionTextColor: secondary,
            ),
      appBarTheme: base.appBarTheme.copyWith(systemOverlayStyle: overlay),
      progressIndicatorTheme: this == original
          ? null
          : ProgressIndicatorThemeData(
              color: accent,
              linearTrackColor: accent.withValues(alpha: .16),
            ),
      cardTheme: this == light
          ? base.cardTheme.copyWith(
              elevation: 2,
              shadowColor: const Color(0x24283D65),
              surfaceTintColor: Colors.transparent,
            )
          : null,
    );
  }

  SystemUiOverlayStyle get overlay =>
      (this == light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
          .copyWith(
            systemNavigationBarColor: background,
            systemNavigationBarIconBrightness: this == light
                ? Brightness.dark
                : Brightness.light,
          );
}

class LifePalette extends ThemeExtension<LifePalette> {
  const LifePalette(this.theme);
  final LifeTheme theme;
  @override
  LifePalette copyWith({LifeTheme? theme}) => LifePalette(theme ?? this.theme);
  @override
  LifePalette lerp(LifePalette? other, double t) =>
      t < .5 ? this : other ?? this;
}

extension LifeColors on BuildContext {
  LifeTheme get life =>
      Theme.of(this).extension<LifePalette>()?.theme ?? LifeTheme.original;
}
