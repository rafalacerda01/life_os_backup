import 'package:flutter/material.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';
import 'package:life_os/core/services/local_system_handoff.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:life_os/features/settings/data/local_profile_settings.dart';
import 'package:life_os/core/theme/life_panel.dart';

class LocalProfileScreen extends ConsumerStatefulWidget {
  const LocalProfileScreen({super.key});

  @override
  ConsumerState<LocalProfileScreen> createState() => _LocalProfileScreenState();
}

class _LocalProfileScreenState extends ConsumerState<LocalProfileScreen> {
  bool _saving = false;

  Future<void> _update(Future<bool> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final saved = await action();
      if (mounted) {
        _notify(saved ? 'Alteração salva.' : 'A alteração não foi confirmada.');
      }
    } catch (_) {
      if (mounted) _notify('Não foi possível salvar a alteração.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _notify(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _editName(String currentName) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(currentName: currentName),
    );
    if (!mounted || name == null) return;
    await _update(
      () => ref.read(localProfileSettingsProvider.notifier).setName(name),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Perfil e ajustes')),
    body: ref
        .watch(localProfileSettingsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => LifeStatus(
            icon: Icons.manage_accounts_outlined,
            message: 'Não foi possível abrir seu perfil.',
            onRetry: () => ref.invalidate(localProfileSettingsProvider),
          ),
          data: (settings) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              LifePanel(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 27,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      foregroundColor: Theme.of(
                        context,
                      ).colorScheme.onPrimaryContainer,
                      child: settings.displayName.trim().isEmpty
                          ? const Icon(Icons.person_outline_rounded)
                          : Text(
                              settings.displayName
                                  .trim()
                                  .characters
                                  .first
                                  .toUpperCase(),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.displayName.isEmpty
                                ? 'Perfil local'
                                : settings.displayName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ref.watch(planLimitsProvider).marketInsights
                                ? 'Plano atual: Premium'
                                : 'Plano atual: Free',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const LifeSectionTitle('Perfil e aparência'),
              const SizedBox(height: 8),
              LifePanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Nome de exibição'),
                      enabled: !_saving,
                      onTap: () => _editName(settings.displayName),
                    ),
                    const Divider(),
                    _destination(
                      'Aparência e navegação',
                      Icons.view_sidebar_outlined,
                      '/profile/navigation',
                    ),
                    const Divider(),
                    _destination(
                      'Planos Free e Premium',
                      Icons.workspace_premium_outlined,
                      '/premium',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const LifeSectionTitle('Segurança e privacidade'),
              const SizedBox(height: 8),
              LifePanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.lock_outline_rounded),
                      title: const Text('Bloqueio do dispositivo'),
                      subtitle: const Text(
                        'Use a biometria ou o PIN do Android para abrir o Life OS.',
                      ),
                      value: settings.requireDeviceUnlock,
                      onChanged: _saving
                          ? null
                          : (enabled) => _update(
                              () => ref
                                  .read(localProfileSettingsProvider.notifier)
                                  .setDeviceLock(enabled),
                            ),
                    ),
                    const Divider(),
                    _destination(
                      'Privacidade e dados locais',
                      Icons.shield_outlined,
                      '/profile/privacy',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const LifeSectionTitle('Notificações'),
              const SizedBox(height: 8),
              LifePanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _destination(
                      'Lembrete de tarefas',
                      Icons.alarm_outlined,
                      '/profile/task-reminder',
                    ),
                    const Divider(height: 1),
                    _destination(
                      'Central de Notificações',
                      Icons.notifications_outlined,
                      '/notifications',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const LifeSectionTitle('Suporte'),
              const SizedBox(height: 8),
              LifePanel(
                padding: EdgeInsets.zero,
                child: _destination(
                  'Ajuda e suporte',
                  Icons.support_agent,
                  '/support',
                ),
              ),
            ],
          ),
        ),
  );

  Widget _destination(String title, IconData icon, String route) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right_rounded),
    enabled: !_saving,
    onTap: () => Navigator.of(context).pushNamed(route),
  );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.currentName});
  final String currentName;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _form = GlobalKey<FormState>();
  String _name = '';

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nome de exibição'),
    content: Form(
      key: _form,
      child: TextFormField(
        initialValue: widget.currentName,
        key: const Key('local-profile-name'),
        decoration: const InputDecoration(labelText: 'Nome'),
        maxLength: 60,
        textCapitalization: TextCapitalization.words,
        validator: (value) =>
            LocalProfileSettingsStore.validDisplayName(value?.trim() ?? '')
            ? null
            : 'O nome contém caracteres inválidos.',
        onSaved: (value) => _name = value?.trim() ?? '',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (!_form.currentState!.validate()) return;
          _form.currentState!.save();
          Navigator.of(context).pop(_name);
        },
        child: const Text('Salvar'),
      ),
    ],
  );
}

/// Owns access to every route in the local Navigator, including dialogs.
/// Exposes the existing app-lock presentation state to visual transitions.
class LocalProfileVisibility extends InheritedWidget {
  const LocalProfileVisibility({
    required this.visible,
    required super.child,
    super.key,
  });

  final bool visible;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LocalProfileVisibility>()
          ?.visible ??
      true;

  @override
  bool updateShouldNotify(LocalProfileVisibility oldWidget) =>
      visible != oldWidget.visible;
}

class LocalProfileAppLock extends ConsumerStatefulWidget {
  const LocalProfileAppLock({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<LocalProfileAppLock> createState() =>
      _LocalProfileAppLockState();
}

class _LocalProfileAppLockState extends ConsumerState<LocalProfileAppLock>
    with WidgetsBindingObserver {
  bool _requesting = false;
  bool _denied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.hidden ||
            state == AppLifecycleState.paused) &&
        ref.read(localProfileUnlockedProvider)) {
      ref.read(localProfileUnlockedProvider.notifier).lock();
    }
  }

  Future<void> _unlock() async {
    if (_requesting) return;
    setState(() => _requesting = true);
    final result = await ref
        .read(localProfileUnlockedProvider.notifier)
        .confirm('Confirme o bloqueio do dispositivo para abrir o Life OS.');
    if (!mounted) return;
    setState(() {
      _denied = !result;
      _requesting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(localProfileSettingsProvider);
    final unlocked = ref.watch(localProfileUnlockedProvider);
    final values = settings.asData?.value;
    final visible =
        values != null &&
        values.onboardingComplete &&
        (!values.requireDeviceUnlock || unlocked);
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: !visible,
          child: ExcludeFocus(
            excluding: !visible,
            child: TickerMode(
              enabled: visible,
              child: LocalProfileVisibility(
                visible: visible,
                child: widget.child,
              ),
            ),
          ),
        ),
        if (values?.onboardingComplete == false)
          HeroControllerScope.none(
            child: Navigator(
              key: const ValueKey('local-welcome'),
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const _LocalWelcome(),
              ),
            ),
          )
        else if (!visible)
          Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (settings.isLoading)
                        const CircularProgressIndicator()
                      else if (settings.hasError) ...[
                        const Text(
                          'Não foi possível abrir as configurações locais.',
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () =>
                              ref.invalidate(localProfileSettingsProvider),
                          child: const Text('Tentar novamente'),
                        ),
                      ] else ...[
                        const Icon(Icons.lock_outline_rounded, size: 40),
                        const SizedBox(height: 12),
                        Text(
                          'Life OS bloqueado',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (_denied)
                          const Text(
                            'O bloqueio do Android não foi confirmado.',
                          ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _requesting ? null : _unlock,
                          child: const Text('Desbloquear'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LocalWelcome extends ConsumerStatefulWidget {
  const _LocalWelcome();

  @override
  ConsumerState<_LocalWelcome> createState() => _LocalWelcomeState();
}

class _LocalWelcomeState extends ConsumerState<_LocalWelcome> {
  final _form = GlobalKey<FormState>();
  String _name = '';
  bool _saving = false;
  bool _error = false;

  Future<void> _complete() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = false;
    });
    try {
      final saved = await ref
          .read(localProfileSettingsProvider.notifier)
          .finishOnboarding(_name);
      if (mounted && !saved) setState(() => _error = true);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/branding/life_os_mark.png',
                width: 64,
                height: 64,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Boas-vindas ao Life OS',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            const Text(
              'Organize sua rotina e acompanhe seus registros no mesmo lugar. Seu perfil fica neste dispositivo, com armazenamento criptografado e acesso offline.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Em Perfil e ajustes, você pode ativar o bloqueio com a credencial do Android. O Ciclo menstrual tem uma proteção independente.',
            ),
            const SizedBox(height: 24),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Nome ou apelido (opcional)',
              ),
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              enabled: !_saving,
              onChanged: (value) => _name = value,
              validator: (value) =>
                  LocalProfileSettingsStore.validDisplayName(
                    value?.trim() ?? '',
                  )
                  ? null
                  : 'Use um nome sem quebras de linha ou caracteres de controle.',
              onFieldSubmitted: (_) => _complete(),
            ),
            if (_error)
              Semantics(
                liveRegion: true,
                child: const Text(
                  'Não foi possível salvar o perfil. Tente novamente.',
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _complete,
              child: Text(_saving ? 'Salvando perfil…' : 'Abrir o Life OS'),
            ),
          ],
        ),
      ),
    ),
  );
}

class LocalPrivacyScreen extends StatelessWidget {
  const LocalPrivacyScreen({super.key});

  Future<void> _openAndroidSettings(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Abrir Ajustes do Android?'),
        content: const Text(
          'Os Ajustes abrem a página do Life OS. A limpeza em Armazenamento '
          'apaga o perfil local e os registros desta instalação. Confira o '
          'usuário Android antes de limpar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Abrir Ajustes do Android'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    var opened = false;
    try {
      opened = await LocalSystemHandoff.run(
        openAppSettings,
        didOpen: (opened) => opened,
      );
    } on Exception catch (_) {
      // Keep the navigation failure on this screen.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir os Ajustes.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Privacidade e dados')),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          LifePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LifeIcon(Icons.shield_outlined),
                const SizedBox(height: 12),
                Text(
                  'Seus dados, seu dispositivo.',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final (icon, title, body) in const [
            (
              Icons.phone_android_outlined,
              'Dados neste dispositivo',
              'Seu perfil e os registros ficam nesta instalação do Life OS.',
            ),
            (
              Icons.enhanced_encryption_outlined,
              'Banco de dados criptografado',
              'O banco local usa criptografia. O Android protege o acesso à chave no dispositivo.',
            ),
            (
              Icons.lock_outline,
              'Proteção do aplicativo',
              'Você pode exigir a credencial do Android para abrir o Life OS. O sistema oferece PIN ou biometria conforme o aparelho.',
            ),
            (
              Icons.spa_outlined,
              'Privacidade menstrual',
              'O Ciclo tem proteção independente. Os registros menstruais ficam fora da Home, dos contadores gerais e do conteúdo visível das notificações.',
            ),
            (
              Icons.cloud_off_outlined,
              'Sincronização e backup',
              'Esta versão funciona offline, sem sincronização remota ou backup em nuvem. Se o aparelho for perdido, danificado ou tiver os dados limpos, você pode perder os registros.',
            ),
            (
              Icons.manage_accounts_outlined,
              'Gerenciamento de dados',
              'Alterar seu nome preserva seus registros. Você pode editar e excluir registros individuais dentro dos respectivos módulos.',
            ),
            (
              Icons.description_outlined,
              'Termos e política de privacidade',
              'Os documentos de lançamento estão em revisão. Esta tela reúne as orientações de privacidade da versão local.',
            ),
          ]) ...[
            _PrivacyCard(icon: icon, title: title, description: body),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          LifePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 8),
                const LifeSectionTitle('Exclusão de dados'),
                const SizedBox(height: 8),
                const Text(
                  'A opção Limpar dados nos Ajustes do Android apaga o perfil e os registros desta instalação. Confira o usuário Android antes de confirmar.',
                ),
                if (Theme.of(context).platform == TargetPlatform.android) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _openAndroidSettings(context),
                    icon: const Icon(Icons.settings_outlined),
                    label: const Text('Abrir Ajustes do Android'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({
    required this.icon,
    required this.title,
    required this.description,
  });
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => LifePanel(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LifeIcon(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LifeSectionTitle(title),
              const SizedBox(height: 4),
              Text(description),
            ],
          ),
        ),
      ],
    ),
  );
}
