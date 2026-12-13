import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/core/theme/life_theme.dart';
import 'package:life_os/core/theme/theme_preference.dart';

class ThemeStudio extends ConsumerStatefulWidget {
  const ThemeStudio({super.key});
  @override
  ConsumerState<ThemeStudio> createState() => _StudioState();
}

class _StudioState extends ConsumerState<ThemeStudio> {
  LifeTheme? selection;
  Future<void> apply(LifeTheme item) async {
    setState(() => selection = item);
    final saved = await ref.read(themePreferenceProvider.notifier).apply(item);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? 'Tema aplicado · ${item.title}'
                : 'Não foi possível salvar o tema.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(themePreferenceProvider);
    final chosen = selection ?? active;
    final premium = ref.watch(themeAccessProvider);
    final locked = chosen.premium && !premium;
    return Scaffold(
      appBar: AppBar(title: const Text('Temas')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    active.secondary.withValues(alpha: .16),
                    active.card,
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LifeIcon(Icons.palette_outlined),
                    const SizedBox(height: 12),
                    Text(
                      'Life OS Theme Studio',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Experimente as seis paletas antes de escolher sua favorita.',
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Em uso · ${active.title}',
                      style: TextStyle(
                        color: active.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (ref.watch(themeNoticeProvider))
              ListTile(
                title: const Text(
                  'Autorização Premium indisponível. Restauramos um tema gratuito.',
                ),
                trailing: IconButton(
                  tooltip: 'Dispensar',
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      ref.read(themeNoticeProvider.notifier).state = false,
                ),
              ),
            for (final item in LifeTheme.values) ...[
              const SizedBox(height: 14),
              Semantics(
                selected: item == chosen,
                inMutuallyExclusiveGroup: true,
                child: Material(
                  color: active.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      width: item == chosen ? 2 : 1,
                      color: item == chosen
                          ? active.secondary
                          : Theme.of(context).dividerColor,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => setState(() => selection = item),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Sample(item, small: true),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: LifeSectionTitle(item.title)),
                              Icon(
                                item == chosen
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: active.secondary,
                              ),
                            ],
                          ),
                          Text(item.description),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (item.premium && !premium)
                                const Icon(Icons.lock_outline, size: 18),
                              Text(
                                item.premium
                                    ? (premium
                                          ? 'Premium'
                                          : 'Premium · bloqueado')
                                    : 'Free',
                              ),
                              if (item == active) const Text('✓ Aplicado'),
                              if (item == chosen) const Text('Selecionado'),
                            ],
                          ),
                          if (item == chosen) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                OutlinedButton(
                                  onPressed: () => showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    builder: (_) =>
                                        _Sample(item, locked: locked),
                                  ),
                                  child: const Text('Pré-visualizar'),
                                ),
                                FilledButton(
                                  onPressed: locked || chosen == active
                                      ? null
                                      : () => apply(chosen),
                                  child: const Text('Aplicar'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: active == LifeTheme.original
                  ? null
                  : () => apply(LifeTheme.original),
              icon: const Icon(Icons.restore),
              label: const Text('Restaurar Life OS Original'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sample extends StatelessWidget {
  const _Sample(this.item, {this.small = false, this.locked = false});
  final LifeTheme item;
  final bool small, locked;
  @override
  Widget build(BuildContext context) {
    final line = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: [item.gradient, item.accent]),
      ),
      child: const SizedBox(height: 8, width: 88),
    );
    if (small)
      return ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: item.background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 32,
                child: CircularProgressIndicator(
                  value: .72,
                  color: item.accent,
                  backgroundColor: item.card,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    line,
                    const SizedBox(height: 8),
                    Container(height: 5, width: 56, color: item.subtitle),
                  ],
                ),
              ),
              Icon(Icons.auto_awesome, color: item.secondary),
            ],
          ),
        ),
      );
    return Theme(
      data: item.build(
        fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
      ),
      child: Material(
        color: item.background,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: LifeSectionTitle(item.title)),
                    const CloseButton(),
                  ],
                ),
                Text(
                  locked
                      ? 'Prévia · requer Premium'
                      : 'Prévia · dados de exemplo',
                ),
                const SizedBox(height: 20),
                const LifePanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LifeIcon(Icons.calendar_today_outlined),
                      SizedBox(height: 12),
                      LifeSectionTitle('Meu dia'),
                      Text('3 de 4 atividades'),
                      SizedBox(height: 12),
                      LinearProgressIndicator(value: .75),
                    ],
                  ),
                ),
                IgnorePointer(
                  child: CheckboxListTile(
                    value: true,
                    onChanged: (_) {},
                    title: const Text('Pausa para leitura'),
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Voltar à galeria'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
