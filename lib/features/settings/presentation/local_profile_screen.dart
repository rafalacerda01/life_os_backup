import 'package:flutter/material.dart';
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
                    const LifeIcon(Icons.person_outline_rounded),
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
                          const Text('Plano atual: Free'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const LifeSectionTitle('Perfil e navegação'),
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
              const LifeSectionTitle('Lembretes'),
              const SizedBox(height: 8),
              LifePanel(
                padding: EdgeInsets.zero,
                child: _destination(
                  'Lembrete de tarefas',
                  Icons.notifications_outlined,
                  '/profile/task-reminder',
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
            child: TickerMode(enabled: visible, child: widget.child),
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
      opened = await openAppSettings();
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
    appBar: AppBar(title: const Text('Privacidade e dados locais')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const ListTile(
          title: Text('Dados neste dispositivo'),
          subtitle: Text(
            'O Life OS usa um perfil local e armazena os registros em um banco criptografado. O aplicativo funciona offline e não sincroniza esses dados.',
          ),
        ),
        const ListTile(
          title: Text('Proteção de acesso'),
          subtitle: Text(
            'O bloqueio do app e o bloqueio do Ciclo são independentes. A confirmação de PIN ou biometria é feita pelo Android.',
          ),
        ),
        const ListTile(
          title: Text('Exclusão local'),
          subtitle: Text(
            'Alterar seu nome preserva os registros. Para remover todos os dados desta instalação, use as configurações de armazenamento do Life OS no Android. Confira o perfil antes de confirmar.',
          ),
        ),
        if (Theme.of(context).platform == TargetPlatform.android)
          OutlinedButton(
            onPressed: () => _openAndroidSettings(context),
            child: const Text('Abrir Ajustes do Android'),
          ),
        const ListTile(
          title: Text('Documentos e suporte'),
          subtitle: Text(
            'Os termos e a política de privacidade de lançamento estão em revisão. O canal de suporte do aplicativo ainda está indisponível.',
          ),
        ),
      ],
    ),
  );
}
