import 'package:life_os/core/theme/life_theme.dart';
import 'package:flutter/material.dart';

/// The same entry for every profile. The destination owns access to private data.
class PrivateCycleCard extends StatelessWidget {
  const PrivateCycleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = dark ? const Color(0xFF241729) : const Color(0xFFFFF2F7);
    final edge = dark ? const Color(0xFF9A567C) : const Color(0xFFAC5479);
    final accent = dark ? const Color(0xFFF08BB3) : const Color(0xFF922A57);
    final highlight = dark ? const Color(0xFFFBC1D8) : const Color(0xFF622143);
    final lilac = dark ? const Color(0xFFBDA2ED) : const Color(0xFF674D8E);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: edge),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            surface,
            Color.lerp(surface, lilac, 0.12)!,
            dark ? context.life.background : const Color(0xFFF9EDF8),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: edge),
                      gradient: RadialGradient(
                        colors: [accent.withValues(alpha: 0.20), surface],
                      ),
                    ),
                    child: Icon(Icons.spa_outlined, color: accent, size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Meu ciclo',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: highlight,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Seu corpo, seu ritmo.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: highlight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: lilac,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Área privada',
                    style: theme.textTheme.labelMedium?.copyWith(color: lilac),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: dark
                      ? const Color(0xFF472637)
                      : context.life.text,
                  foregroundColor: highlight,
                  side: BorderSide(color: edge),
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
                onPressed: () =>
                    Navigator.of(context).pushNamed('/health/cycle'),
                child: const Text(
                  'Acessar meu ciclo',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
