import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/domain/cycle_forecast.dart';
import 'package:life_os/features/health/presentation/cycle/cycle_date_picker.dart';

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
  final _period = TextEditingController();
  final _cycle = TextEditingController();
  DateTime? _start;
  bool _details = false;
  bool _choosingDate = false;
  bool _track = false;
  bool _protect = false;

  @override
  void dispose() {
    _period.dispose();
    _cycle.dispose();
    super.dispose();
  }

  String? _duration(String? value, int min, int max) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    final length = int.tryParse(raw);
    return length != null && length >= min && length <= max
        ? null
        : 'Use um número de $min a $max ou deixe em branco.';
  }

  void _finish() {
    if (!_form.currentState!.validate()) return;
    widget.onFinish((
      lastStart: _start == null ? null : cycleDayKey(_start!),
      usualCycleDays: int.tryParse(_cycle.text.trim()),
      usualPeriodDays: int.tryParse(_period.text.trim()),
      contraceptiveTracking: _track,
    ), _protect);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.saving;
    final start = _start;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
      children: [
        LifePanel(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: LifeIcon(Icons.shield_outlined),
                ),
                const SizedBox(height: 12),
                Text(
                  'Seu acompanhamento, seu ritmo',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Comece mesmo sem saber as datas ou as durações. Seus registros ficam protegidos neste dispositivo.',
                ),
                const SizedBox(height: 16),
                if (!_details)
                  OutlinedButton(
                    onPressed: enabled
                        ? () => setState(() => _details = true)
                        : null,
                    child: const Text('Informar agora'),
                  )
                else ...[
                  const LifeSectionTitle('Informações opcionais'),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: enabled && !_choosingDate
                        ? () => setState(() => _choosingDate = true)
                        : null,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      start == null
                          ? 'Último início menstrual'
                          : 'Último início · ${DateFormat('dd/MM/yyyy').format(start)}',
                    ),
                  ),
                  if (start != null && !_choosingDate)
                    TextButton(
                      onPressed: enabled
                          ? () => setState(() => _start = null)
                          : null,
                      child: const Text('Não sei a data'),
                    ),
                  if (_choosingDate)
                    CycleDatePicker(
                      initialDate: start ?? widget.today,
                      firstDate: DateTime.utc(1900),
                      lastDate: widget.today,
                      onConfirm: (date) => setState(() {
                        _start = date;
                        _choosingDate = false;
                      }),
                      onCancel: () => setState(() => _choosingDate = false),
                    ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _period,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Menstruação em dias',
                    ),
                    validator: (value) => _duration(value, 1, 10),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _cycle,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Ciclo em dias',
                    ),
                    validator: (value) => _duration(value, 21, 45),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Controle de anticoncepcional'),
                    value: _track,
                    onChanged: enabled
                        ? (value) => setState(() => _track = value)
                        : null,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Exigir credencial do Android'),
                    value: _protect,
                    onChanged: enabled
                        ? (value) => setState(() => _protect = value)
                        : null,
                  ),
                ],
                if (widget.message case final message?) ...[
                  const SizedBox(height: 10),
                  Semantics(liveRegion: true, child: Text(message)),
                ],
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: enabled && !_choosingDate ? _finish : null,
                  child: Text(
                    widget.saving
                        ? 'Salvando…'
                        : _details
                        ? 'Começar acompanhamento'
                        : 'Preencher depois',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
