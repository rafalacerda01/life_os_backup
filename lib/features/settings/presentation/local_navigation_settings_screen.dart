import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/home/presentation/screens/local_module.dart';
import 'package:life_os/features/home/presentation/screens/local_navigation_preferences.dart';

class LocalNavigationSettingsScreen extends ConsumerWidget {
  const LocalNavigationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Aparência e navegação')),
    body: ref
        .watch(localNavigationProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => LifeStatus(
            icon: Icons.view_sidebar_outlined,
            message: 'Não foi possível carregar seus atalhos.',
            onRetry: () => ref.invalidate(localNavigationProvider),
          ),
          data: (shortcuts) => _ShortcutEditor(initial: shortcuts),
        ),
  );
}

class _ShortcutEditor extends ConsumerStatefulWidget {
  const _ShortcutEditor({required this.initial});
  final List<LocalModule> initial;

  @override
  ConsumerState<_ShortcutEditor> createState() => _ShortcutEditorState();
}

class _ShortcutEditorState extends ConsumerState<_ShortcutEditor> {
  late final _chosen = [...widget.initial];
  bool _saving = false;

  void _move(int from, int to) =>
      setState(() => _chosen.insert(to, _chosen.removeAt(from)));

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(localNavigationProvider.notifier).save([..._chosen]);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Atalhos salvos.')));
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível salvar seus atalhos. Tente novamente.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      const Text(
        'Início fica fixo. Escolha até quatro módulos para a barra inferior.',
      ),
      const SizedBox(height: 16),
      LifePanel(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const LifeIcon(Icons.palette_outlined),
          title: const Text('Temas'),
          subtitle: const Text('Life OS Theme Studio'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed(context, '/profile/themes'),
        ),
      ),
      const SizedBox(height: 20),
      const LifeSectionTitle('Ordem dos atalhos'),
      const SizedBox(height: 8),
      LifePanel(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            const ListTile(
              leading: Icon(Icons.home_outlined),
              title: Text('Início'),
              trailing: Icon(Icons.lock_outline),
            ),
            for (final (index, module) in _chosen.indexed) ...[
              const Divider(),
              ListTile(
                key: ValueKey(module),
                leading: Icon(module.icon),
                title: Text(module.title),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Mover ${module.title} para cima',
                      onPressed: !_saving && index > 0
                          ? () => _move(index, index - 1)
                          : null,
                      icon: const Icon(Icons.keyboard_arrow_up_rounded),
                    ),
                    IconButton(
                      tooltip: 'Mover ${module.title} para baixo',
                      onPressed: !_saving && index + 1 < _chosen.length
                          ? () => _move(index, index + 1)
                          : null,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 20),
      const LifeSectionTitle('Módulos elegíveis'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final module in LocalModule.valuesForShortcuts)
            FilterChip(
              label: Text(module.title),
              selected: _chosen.contains(module),
              onSelected:
                  _saving || (_chosen.length == 4 && !_chosen.contains(module))
                  ? null
                  : (selected) => setState(() {
                      if (selected) {
                        _chosen.add(module);
                      } else {
                        _chosen.remove(module);
                      }
                    }),
            ),
        ],
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? 'Salvando…' : 'Salvar atalhos'),
      ),
      OutlinedButton(
        onPressed: _saving
            ? null
            : () => setState(() {
                _chosen
                  ..clear()
                  ..addAll(LocalModule.defaults);
              }),
        child: const Text('Restaurar padrão'),
      ),
    ],
  );
}
