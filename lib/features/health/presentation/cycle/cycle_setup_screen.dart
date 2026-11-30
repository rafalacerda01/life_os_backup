import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/domain/cycle_forecast.dart';

class CycleSetupScreen extends StatefulWidget {
  const CycleSetupScreen({
    required this.today,
    required this.saving,
    required this.onFinish,
    this.message,
    super.key,
  });

  final DateTime today;
  final bool saving;
  final void Function(CycleActivationOptions options, bool protect) onFinish;
  final String? message;

  @override
  State<CycleSetupScreen> createState() => _CycleSetupScreenState();
}

class _CycleSetupScreenState extends State<CycleSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _start = TextEditingController();
  final _period = TextEditingController();
  final _cycle = TextEditingController();
  int _step = 0;
  bool _track = false;
  bool _protect = false;

  @override
  void dispose() {
    _start.dispose();
    _period.dispose();
    _cycle.dispose();
    super.dispose();
  }

  DateTime? _date(String text) {
    if (text.trim().isEmpty) return null;
    try {
      return DateFormat('dd/MM/yyyy').parseStrict(text.trim(), true);
    } on FormatException {
      return null;
    }
  }

  String? _duration(String? value, int min, int max) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    final length = int.tryParse(raw);
    return length != null && length >= min && length <= max
        ? null
        : 'Use um número de $min a $max ou deixe em branco.';
  }

  void _next() {
    if (!_form.currentState!.validate()) return;
    if (_step < 4) {
      setState(() => _step++);
      return;
    }
    final start = _date(_start.text);
    widget.onFinish((
      lastStart: start == null ? null : cycleDayKey(start),
      usualCycleDays: int.tryParse(_cycle.text.trim()),
      usualPeriodDays: int.tryParse(_period.text.trim()),
      contraceptiveTracking: _track,
    ), _protect);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const titles = [
      'Seu acompanhamento, seu ritmo',
      'Último início menstrual',
      'Durações habituais',
      'Suas preferências',
      'Começar acompanhamento',
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        Semantics(
          label: 'Etapa ${_step + 1} de 5',
          child: LinearProgressIndicator(
            value: (_step + 1) / 5,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 18),
        LifePanel(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: LifeIcon(
                    _step == 0
                        ? Icons.shield_outlined
                        : Icons.calendar_month_outlined,
                  ),
                ),
                const SizedBox(height: 12),
                Text(titles[_step], style: theme.textTheme.headlineSmall),
                const SizedBox(height: 10),
                ...switch (_step) {
                  0 => const [
                    Text(
                      'Os registros ficam no banco criptografado deste dispositivo. Você decide o que acompanhar e pode proteger ou excluir os dados nas configurações do módulo.',
                    ),
                  ],
                  1 => [
                    const Text(
                      'Se não souber a data, deixe este campo em branco.',
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _start,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: 'Data de início (DD/MM/AAAA)',
                      ),
                      validator: (value) {
                        final raw = value?.trim() ?? '';
                        if (raw.isEmpty) return null;
                        final date = _date(raw);
                        return date == null || date.isAfter(widget.today)
                            ? 'Informe uma data válida até hoje ou deixe em branco.'
                            : null;
                      },
                    ),
                  ],
                  2 => [
                    const Text(
                      'Preencha somente as durações que você conhece.',
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _period,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Menstruação em dias',
                      ),
                      validator: (value) => _duration(value, 1, 10),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _cycle,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Ciclo em dias',
                      ),
                      validator: (value) => _duration(value, 21, 45),
                    ),
                  ],
                  3 => [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Controle de anticoncepcional'),
                      value: _track,
                      onChanged: (enabled) => setState(() => _track = enabled),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Exigir credencial do Android'),
                      subtitle: const Text(
                        'O Android pedirá sua confirmação ao concluir.',
                      ),
                      value: _protect,
                      onChanged: (enabled) =>
                          setState(() => _protect = enabled),
                    ),
                  ],
                  _ => const [
                    Text(
                      'Você poderá registrar seu dia ou abrir o calendário. As estimativas aparecem quando os registros permitem.',
                    ),
                  ],
                },
                if (widget.message case final message?) ...[
                  const SizedBox(height: 10),
                  Semantics(liveRegion: true, child: Text(message)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: widget.saving ? null : _next,
                  child: Text(
                    widget.saving
                        ? 'Salvando…'
                        : _step == 4
                        ? 'Concluir configuração'
                        : 'Continuar',
                  ),
                ),
                if (_step > 0)
                  TextButton(
                    onPressed: widget.saving
                        ? null
                        : () => setState(() => _step--),
                    child: const Text('Voltar etapa'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
