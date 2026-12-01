import 'package:flutter/material.dart';
import 'package:life_os/core/services/local_system_handoff.dart';
import 'package:flutter/services.dart';
import 'package:life_os/core/theme/life_panel.dart';

class LocalSupportScreen extends StatelessWidget {
  const LocalSupportScreen({super.key});

  static const email = 'suportelifeos318@gmail.com';
  static const _platform = MethodChannel('lifeos.official_local_candidate');

  Future<void> _copy(BuildContext context) async {
    try {
      await Clipboard.setData(const ClipboardData(text: email));
      if (context.mounted) _feedback(context, 'E-mail copiado.');
    } on PlatformException catch (_) {
      if (context.mounted)
        _feedback(context, 'Selecione o endereço para copiá-lo.');
    }
  }

  Future<void> _compose(BuildContext context, String purpose) async {
    try {
      final opened = await LocalSystemHandoff.run(
        () => _platform.invokeMethod<bool>('composeSupportEmail', purpose),
        didOpen: (opened) => opened == true,
      );
      if (opened == true) return;
    } on PlatformException catch (_) {
      // O endereço continua selecionável e disponível para cópia.
    } on MissingPluginException catch (_) {
      // A variante sem a ponte Android também oferece o endereço.
    }
    if (context.mounted) {
      _feedback(
        context,
        'Aplicativo de e-mail indisponível. Você pode copiar o endereço.',
      );
    }
  }

  void _feedback(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Suporte')),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          LifePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LifeIcon(Icons.support_agent_outlined),
                const SizedBox(height: 12),
                Text(
                  'Fale com o Life OS',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const SelectableText(email),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _copy(context),
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text('Copiar e-mail'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LifePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LifeSectionTitle('Abrir aplicativo de e-mail'),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => _compose(context, 'problem'),
                  icon: const Icon(Icons.bug_report_outlined),
                  label: const Text('Relatar um problema'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _compose(context, 'suggestion'),
                  icon: const Icon(Icons.lightbulb_outline),
                  label: const Text('Sugerir uma melhoria'),
                ),
                const SizedBox(height: 8),
                const Text(
                  'O rascunho abre no seu aplicativo de e-mail. Você escolhe o que escrever e quando enviar.',
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
