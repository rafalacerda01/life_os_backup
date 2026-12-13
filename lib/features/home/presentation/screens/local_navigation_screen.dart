import 'package:flutter/material.dart';
import 'package:life_os/core/theme/life_motion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/onboarding/presentation/official_entry_presentation.dart';
import 'package:life_os/features/settings/presentation/local_profile_screen.dart';

import '../providers/local_daily_score.dart';
import 'home_screen.dart';
import 'local_module.dart';
import 'local_navigation_preferences.dart';
import 'orbital_assembly.dart';

typedef LocalModulePageBuilder =
    Widget Function(BuildContext context, LocalModule module);

class LocalNavigationShell extends ConsumerStatefulWidget {
  const LocalNavigationShell({
    required this.page,
    required this.startOnDashboard,
    super.key,
  });

  final LocalModulePageBuilder page;
  final bool startOnDashboard;

  @override
  ConsumerState<LocalNavigationShell> createState() =>
      _LocalNavigationShellState();
}

class _LocalNavigationShellState extends ConsumerState<LocalNavigationShell>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final _scaffold = GlobalKey<ScaffoldState>();
  late final AnimationController _orbital;
  late final AnimationController _moduleMotion;
  final _visited = <LocalModule>{};
  int? _handledReveal;
  bool _playing = false;
  bool _drawerOpen = false;

  Animation<double>? _homeMotion(LocalModule current) {
    final reveal = OfficialEntryReveal.of(context);
    final admitted = reveal != null && LocalProfileVisibility.of(context);
    final routeIsCurrent = ModalRoute.isCurrentOf(context) ?? true;
    final onHome =
        current == LocalModule.home && routeIsCurrent && !_drawerOpen;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Consume the reveal even when it presents another authorized route.
    if (admitted && reveal != _handledReveal) {
      _handledReveal = reveal;
      if (onHome && !reduceMotion) {
        _playing = true;
        _orbital.forward(from: 0);
      }
    }
    if (_playing && (!admitted || !onHome || reduceMotion)) {
      _orbital.stop();
      _playing = false;
    }
    return _playing ? _orbital.view : null;
  }

  @override
  void initState() {
    super.initState();
    _orbital = AnimationController(
      vsync: this,
      duration: OrbitalAssembly.duration,
    );
    _moduleMotion = AnimationController(
      vsync: this,
      duration: lifeTransitionDuration,
      value: 1,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(localActivityDayProvider);
    }
    if (_playing &&
        (state == AppLifecycleState.hidden ||
            state == AppLifecycleState.paused)) {
      _orbital.stop();
      setState(() => _playing = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _moduleMotion.dispose();
    _orbital.dispose();
    super.dispose();
  }

  late LocalModule _selected = widget.startOnDashboard
      ? LocalModule.home
      : LocalModule.tasks;

  @override
  Widget build(BuildContext context) {
    final shortcuts =
        ref.watch(localNavigationProvider).asData?.value ??
        LocalModule.defaults;
    final tabs = [LocalModule.home, ...shortcuts];
    final current = tabs.contains(_selected) ? _selected : LocalModule.home;
    final homeMotion = _homeMotion(current);
    final compactLabels =
        MediaQuery.sizeOf(context).width /
            MediaQuery.textScalerOf(context).scale(1) <
        350;

    _visited.add(current);

    void select(LocalModule module) {
      if (module == current) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _moduleMotion.value = 1;
      } else {
        _moduleMotion.forward(from: 0);
      }
      setState(() => _selected = module);
    }

    void open(String route) {
      final navigator = Navigator.of(context);
      _scaffold.currentState?.closeDrawer();
      final module = tabs.where((tab) => tab.route == route).firstOrNull;
      if (module != null) {
        select(module);
      } else {
        navigator.pushNamed(route);
      }
    }

    return PopScope(
      canPop:
          current == LocalModule.home ||
          (_scaffold.currentState?.isDrawerOpen ?? false),
      onPopInvokedWithResult: (popped, _) {
        if (!popped && current != LocalModule.home) {
          if (_scaffold.currentState?.isDrawerOpen ?? false) {
            _scaffold.currentState?.closeDrawer();
          } else {
            select(LocalModule.home);
          }
        }
      },
      child: Scaffold(
        key: _scaffold,
        drawer: _LocalDrawer(onOpen: open),
        onDrawerChanged: (opened) => setState(() => _drawerOpen = opened),
        body: LifeEntrance(
          progress: _moduleMotion,
          child: IndexedStack(
            index: tabs.indexOf(current),
            children: [
              for (final tab in tabs)
                TickerMode(
                  key: ValueKey(tab),
                  enabled: tab == current,
                  child: ExcludeFocus(
                    excluding: tab != current,
                    child: !_visited.contains(tab)
                        ? const SizedBox.shrink()
                        : tab == LocalModule.home
                        ? HomeScreen(
                            onOpenMenu: () =>
                                _scaffold.currentState?.openDrawer(),
                            orbitalProgress: homeMotion,
                          )
                        : Builder(
                            builder: (context) => widget.page(context, tab),
                          ),
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: tabs.length == 1
            ? SafeArea(
                top: false,
                child: TextButton.icon(
                  onPressed: () => select(LocalModule.home),
                  icon: Icon(LocalModule.home.icon),
                  label: Text(LocalModule.home.title),
                ),
              )
            : NavigationBar(
                selectedIndex: tabs.indexOf(current),
                onDestinationSelected: (index) => select(tabs[index]),
                labelBehavior: compactLabels
                    ? NavigationDestinationLabelBehavior.onlyShowSelected
                    : NavigationDestinationLabelBehavior.alwaysShow,
                destinations: [
                  for (final tab in tabs)
                    NavigationDestination(
                      icon: Icon(tab.icon),
                      label: tab.title,
                    ),
                ],
              ),
      ),
    );
  }
}

class _LocalDrawer extends StatelessWidget {
  const _LocalDrawer({required this.onOpen});
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget destination(String title, IconData icon, String route) => ListTile(
      leading: Icon(icon, color: theme.colorScheme.secondary),
      title: Text(title),
      onTap: () => onOpen(route),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    const groups = <String, List<(String, IconData, String)>>{
      'Acompanhamento': [
        ('Minhas análises', Icons.insights_outlined, '/analytics'),
        ('Notificações', Icons.notifications_none_rounded, '/notifications'),
      ],
      'Preferências': [
        ('Perfil e Ajustes', Icons.manage_accounts_outlined, '/profile'),
        ('Segurança e privacidade', Icons.shield_outlined, '/profile/privacy'),
        ('Life OS Premium', Icons.workspace_premium_outlined, '/premium'),
        ('Suporte', Icons.support_agent_outlined, '/support'),
      ],
    };

    return Drawer(
      backgroundColor: theme.colorScheme.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  const LifeIcon(Icons.space_dashboard_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Life OS',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar menu',
                    onPressed: () => Scaffold.of(context).closeDrawer(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 10, 4),
              child: LifeSectionTitle('Organização'),
            ),
            destination(
              'Todos os módulos',
              Icons.grid_view_rounded,
              '/modules',
            ),
            for (final module in LocalModule.valuesForShortcuts)
              destination(module.title, module.icon, module.route),
            for (final group in groups.entries) ...[
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 10, 4),
                child: LifeSectionTitle(group.key),
              ),
              for (final item in group.value)
                destination(item.$1, item.$2, item.$3),
            ],
          ],
        ),
      ),
    );
  }
}

class LocalModuleCatalog extends StatelessWidget {
  const LocalModuleCatalog({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Todos os módulos')),
    body: ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: LocalModule.values.length - 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final module = LocalModule.values[index + 1];
        return LifePanel(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: LifeIcon(module.icon),
            title: Text(
              module.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(module.description),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).pushNamed(module.route),
          ),
        );
      },
    ),
  );
}
