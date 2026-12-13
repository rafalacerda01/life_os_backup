import 'package:life_os/core/theme/life_theme.dart';
import 'package:flutter/material.dart';
import 'package:life_os/features/health/presentation/cycle/cycle_date_picker.dart';
import 'package:life_os/core/services/local_system_handoff.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/health/presentation/cycle/cycle_setup_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/domain/cycle_forecast.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/health/services/local_medication_reminder.dart';
import 'package:life_os/features/settings/data/local_profile_settings.dart';

const _notice =
    'As previsões do ciclo menstrual, ovulação e janela fértil são estimativas. Não devem ser utilizadas como método contraceptivo, diagnóstico médico ou substituição de orientação profissional.';
const _cycleBackground = Color(0xFF070B14);

const _surface = Color(0xFF11182E);

enum _CycleArea {
  overview('Meu ciclo', Icons.spa_outlined),
  calendar('Calendário', Icons.calendar_month_outlined),
  period('Registrar menstruação', Icons.water_drop_outlined),
  record('Como estou hoje?', Icons.edit_calendar_outlined),
  history('Histórico', Icons.bar_chart_rounded),
  settings('Configurações', Icons.settings_outlined);

  const _CycleArea(this.label, this.icon);
  final String label;
  final IconData icon;
}

final _cycleRepository = Provider.autoDispose<CycleRepository>((ref) {
  final auth = ref.watch(localProfileDeviceAuthProvider);
  return CycleRepository(
    ref.watch(databaseProvider),
    authenticate: () async {
      final confirmed = await LocalSystemHandoff.run(
        () => auth.authenticateDevice(
          reason:
              'Confirme o bloqueio do dispositivo para abrir o acompanhamento.',
          persistAcrossBackgrounding: false,
        ),
      );
      return confirmed && await awaitLocalDeviceForeground();
    },
    clock: ref.watch(healthDayClockProvider),
    reminders: ref.watch(localMedicationReminderProvider),
  );
});

class LocalCycleScreen extends ConsumerStatefulWidget {
  const LocalCycleScreen({super.key});

  @override
  ConsumerState<LocalCycleScreen> createState() => _LocalCycleScreenState();
}

class _LocalCycleScreenState extends ConsumerState<LocalCycleScreen>
    with WidgetsBindingObserver {
  CycleAccess? _access;
  int _generation = 0;
  bool _prompting = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _access != null && !_prompting) {
      _generation++;
      setState(() {
        _access = null;
        _message = null;
      });
    }
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _open(CycleRepository repository) async {
    final route = ModalRoute.of(context);
    if (_prompting || route?.isCurrent != true) return;
    final generation = ++_generation;
    setState(() {
      _prompting = true;
      _message = null;
    });
    try {
      final access = await repository.openAccess(
        isCurrent: () =>
            mounted && _generation == generation && route!.isActive,
      );
      if (!mounted || _generation != generation) return;
      if (route?.isCurrent != true ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        _generation++;
        return;
      }
      setState(() {
        _access = access;
        if (access == null)
          _message =
              'Acesso bloqueado. Confirme a credencial do Android para continuar.';
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Acompanhamento indisponível.');
    } finally {
      if (mounted) setState(() => _prompting = false);
    }
  }

  Future<void> _protect(
    CycleRepository repository,
    CycleAccess access,
    bool enabled,
  ) async {
    if (_prompting || ModalRoute.of(context)?.isCurrent != true) return;
    setState(() {
      _prompting = true;
      _message = null;
    });
    try {
      final changed = await repository.changeProtection(access, enabled);
      if (mounted) {
        _message = changed
            ? (enabled
                  ? 'Proteção adicional ativada.'
                  : 'Proteção adicional desativada.')
            : 'A credencial do Android não foi confirmada.';
      }
    } catch (_) {
      if (mounted) _message = 'Não foi possível atualizar a proteção.';
    } finally {
      _generation++;
      if (mounted)
        setState(() {
          _prompting = false;
          _access = null;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(_cycleRepository);
    final access = _access;
    return Theme(
      data: context.life != LifeTheme.original
          ? Theme.of(context)
          : localAppTheme(
              background: _cycleBackground,
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              surface: _surface,
              accent: context.life.cycle,
              readableAccent: const Color(0xFFFBC1D8),
              text: const Color(0xFFF8E7F1),
            ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Ciclo menstrual')),
        body: !_prompting && access != null
            ? _CycleWorkspace(
                repository: repository,
                access: access,
                now: ref.watch(healthDayClockProvider),
                onProtect: (enabled) => _protect(repository, access, enabled),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _prompting
                      ? const CircularProgressIndicator()
                      : SingleChildScrollView(
                          child: LifePanel(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const LifeIcon(Icons.shield_outlined),
                                const SizedBox(height: 12),
                                const Text(
                                  'Acompanhamento privado neste dispositivo.',
                                  textAlign: TextAlign.center,
                                ),
                                if (_message != null)
                                  Semantics(
                                    liveRegion: true,
                                    child: Text(_message!),
                                  ),
                                const SizedBox(height: 14),
                                FilledButton(
                                  onPressed: () => _open(repository),
                                  child: const Text('Abrir acompanhamento'),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
      ),
    );
  }
}

class _CycleWorkspace extends StatefulWidget {
  const _CycleWorkspace({
    required this.repository,
    required this.access,
    required this.now,
    required this.onProtect,
  });

  final CycleRepository repository;
  final CycleAccess access;
  final DateTime Function() now;
  final ValueChanged<bool> onProtect;

  @override
  State<_CycleWorkspace> createState() => _CycleWorkspaceState();
}

class _CycleWorkspaceState extends State<_CycleWorkspace> {
  late Stream<CycleSnapshot> _stream = widget.repository.watch(widget.access);
  late DateTime _selected = cycleCivilDate(widget.now());
  late DateTime _month = DateTime.utc(_selected.year, _selected.month);
  bool _busy = false;
  bool _settingUp = false;
  _CycleArea _area = _CycleArea.overview;
  _CycleArea _editorOrigin = _CycleArea.overview;
  _PeriodAction _periodAction = _PeriodAction.start;
  int _reminderRevision = 0;
  String? _message;
  CycleRepository get _repository => widget.repository;
  CycleAccess get _access => widget.access;

  Future<void> _run(
    Future<void> Function() operation, {
    String? success,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await operation();
      if (mounted) {
        // Read the committed state even when the native database's watch
        // notification is delayed or coalesced during a transactional write.
        final confirmed = _repository.watch(_access);
        setState(() {
          _stream = confirmed;
          _message = success;
        });
      }
    } on ArgumentError catch (error) {
      if (mounted) setState(() => _message = error.message as String);
    } catch (_) {
      if (mounted)
        setState(() => _message = 'Não foi possível concluir a alteração.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm(
    String title,
    Future<void> Function() operation, {
    String? success,
  }) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (mounted && accepted == true) await _run(operation, success: success);
  }

  void _select(DateTime date) => setState(() {
    _selected = date;
    _month = DateTime.utc(date.year, date.month);
  });

  void _openRecord(DateTime day, {_PeriodAction? periodAction}) {
    if (day.isAfter(cycleCivilDate(widget.now()))) return;
    setState(() {
      _editorOrigin = _area;
      _message = null;
      _selected = cycleCivilDate(day);
      _month = DateTime.utc(day.year, day.month);
      _area = periodAction == null ? _CycleArea.record : _CycleArea.period;
      if (periodAction != null) _periodAction = periodAction;
    });
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<CycleSnapshot>(
    stream: _stream,
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return const Center(child: Text('Acompanhamento indisponível.'));
      if (!snapshot.hasData)
        return const Center(child: CircularProgressIndicator());
      final value = snapshot.requireData;
      final config = value.configuration;
      final notice = _message == null
          ? null
          : Semantics(liveRegion: true, child: Text(_message!));
      if (_settingUp && config != null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (config == null) {
        return CycleSetupScreen(
          today: cycleCivilDate(widget.now()),
          saving: _busy,
          message: _message,
          onFinish: (options, protect) async {
            setState(() => _settingUp = true);
            try {
              await _run(() async {
                await _repository.activate(_access, setup: options);
                if (!mounted) return;
                if (protect) {
                  widget.onProtect(true);
                } else {
                  setState(() => _stream = _repository.watch(_access));
                }
              });
            } finally {
              if (mounted) setState(() => _settingUp = false);
            }
          },
        );
      }
      if (!config.enabled) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Acompanhamento desativado',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            const Text(
              'Ative para registrar datas, fluxo, sintomas, humor e uso de anticoncepcional, conforme desejar. Os dados ficam no banco cifrado deste dispositivo. Em Configurações do ciclo você pode desativar, proteger o acesso ou excluir o histórico.',
            ),
            const SizedBox(height: 12),
            const Text(_notice),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy
                  ? null
                  : () => _run(() => _repository.activate(_access)),
              child: const Text('Reativar acompanhamento'),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _confirm(
                      'Excluir todo o histórico menstrual?',
                      () => _repository.deleteHistory(_access),
                      success: 'Histórico excluído.',
                    ),
              child: const Text('Excluir histórico menstrual'),
            ),
            ?notice,
          ],
        );
      }

      final today = cycleCivilDate(widget.now());
      final forecast = estimateCycle(
        today: today,
        periodStarts: value.periods.map(
          (item) => DateTime.parse(item.startDay),
        ),
        usualCycleDays: config.usualCycleDays,
        usualPeriodDays: config.usualPeriodDays,
        contraceptiveTracking: config.contraceptive,
      );
      final key = cycleDayKey(_selected);
      final ongoing = value.periods
          .where((row) => row.endDay == null)
          .firstOrNull;
      final period = value.periods
          .where(
            (row) =>
                row.startDay.compareTo(key) <= 0 &&
                (row.endDay == null
                    ? !_selected.isAfter(today)
                    : row.endDay!.compareTo(key) >= 0),
          )
          .firstOrNull;
      final record = value.days.where((row) => row.day == key).firstOrNull;
      final dateFormat = DateFormat('dd/MM/yyyy');
      final history = value.periods
          .map((row) => DateTime.parse(row.startDay))
          .toList();
      final intervals = [
        for (var i = 1; i < history.length; i++)
          cycleCivilDate(
            history[i - 1],
          ).difference(cycleCivilDate(history[i])).inDays,
      ];
      final finished = value.periods.where((row) => row.endDay != null);
      final averageDuration = finished.isEmpty
          ? null
          : finished
                    .map(
                      (row) =>
                          cycleCivilDate(DateTime.parse(row.endDay!))
                              .difference(
                                cycleCivilDate(DateTime.parse(row.startDay)),
                              )
                              .inDays +
                          1,
                    )
                    .reduce((total, days) => total + days) /
                finished.length;

      final latestStart = history.firstOrNull;
      final elapsed = latestStart == null
          ? null
          : today.difference(cycleCivilDate(latestStart)).inDays;
      final dayOfCycle =
          elapsed != null && elapsed >= 0 && elapsed < config.usualCycleDays
          ? elapsed + 1
          : null;

      final editing = _area == _CycleArea.period || _area == _CycleArea.record;
      final backTo = editing ? _editorOrigin : _CycleArea.overview;
      final periodToEdit = switch (_periodAction) {
        _PeriodAction.start => null,
        _PeriodAction.end => ongoing,
        _PeriodAction.edit => period,
      };

      void open(_CycleArea area) => setState(() {
        _area = area;
        _message = null;
      });

      return PopScope(
        canPop: _area == _CycleArea.overview,
        onPopInvokedWithResult: (popped, _) {
          if (!popped && _area != _CycleArea.overview) open(backTo);
        },
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_area != _CycleArea.overview)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _busy ? null : () => open(backTo),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(backTo.label),
                    ),
                  ),
                ),
              Expanded(
                child: ListView(
                  key: ValueKey(_area),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 26),
                  children: [
                    if (!editing && _area != _CycleArea.overview)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LifeSectionTitle(_area.label),
                      ),
                    if (notice != null &&
                        _area != _CycleArea.record &&
                        _area != _CycleArea.period)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: notice,
                      ),
                    if (_area == _CycleArea.overview) ...[
                      _CycleSummary(
                        today: today,
                        dayOfCycle: dayOfCycle,
                        cycleLength: config.usualCycleDays,
                        latestStart: latestStart,
                        forecast: forecast,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _openRecord(
                          today,
                          periodAction: ongoing == null
                              ? _PeriodAction.start
                              : _PeriodAction.end,
                        ),
                        icon: const Icon(Icons.water_drop_outlined),
                        label: Text(
                          ongoing == null
                              ? 'Registrar menstruação'
                              : 'Registrar término',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _openRecord(today),
                        icon: const Icon(Icons.edit_calendar_outlined),
                        label: const Text('Como estou hoje?'),
                      ),
                      const SizedBox(height: 10),
                      LifePanel(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final area in [
                              _CycleArea.calendar,
                              _CycleArea.history,
                              _CycleArea.settings,
                            ])
                              ListTile(
                                leading: LifeIcon(area.icon),
                                title: Text(area.label),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => open(area),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text('Sobre as estimativas'),
                        children: const [
                          Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Text(_notice),
                          ),
                        ],
                      ),
                    ],
                    if (_area == _CycleArea.calendar) ...[
                      _CycleCalendar(
                        month: _month,
                        selected: _selected,
                        today: today,
                        periods: value.periods,
                        days: value.days,
                        forecast: forecast,
                        onSelect: _select,
                        onMonth: (delta) => setState(
                          () => _month = DateTime.utc(
                            _month.year,
                            _month.month + delta,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      LifePanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            LifeSectionTitle(dateFormat.format(_selected)),
                            const SizedBox(height: 7),
                            if (period != null)
                              Text(
                                'Menstruação registrada a partir de ${dateFormat.format(DateTime.parse(period.startDay))}.',
                              ),
                            if (record != null)
                              Text(
                                [
                                  if (record.flow != null)
                                    'Fluxo ${record.flow}',
                                  if (record.mood != null) record.mood!,
                                  if (record.symptoms != null) record.symptoms!,
                                  if (record.contraceptiveTaken)
                                    'Uso de anticoncepcional registrado',
                                ].join(' · '),
                              ),
                            if (period == null && record == null)
                              const Text('Sem registros para esta data.'),
                            if (forecast != null &&
                                !_selected.isBefore(forecast.nextPeriod) &&
                                !_selected.isAfter(forecast.predictedPeriodEnd))
                              const Text(
                                'Data dentro da próxima menstruação estimada.',
                              ),
                            if (!_selected.isAfter(today)) ...[
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: () => _openRecord(
                                  _selected,
                                  periodAction: period == null
                                      ? _PeriodAction.start
                                      : _PeriodAction.edit,
                                ),
                                child: Text(
                                  period == null
                                      ? 'Registrar menstruação nesta data'
                                      : 'Editar menstruação',
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () => _openRecord(_selected),
                                child: Text(
                                  record == null
                                      ? 'Como estou neste dia?'
                                      : 'Editar registro do dia',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (_area == _CycleArea.period &&
                        _periodAction != _PeriodAction.start &&
                        periodToEdit == null)
                      const Text(
                        'Menstruação indisponível. Volte e selecione um registro existente.',
                      )
                    else if (_area == _CycleArea.period)
                      _PeriodEditor(
                        key: ValueKey((
                          _periodAction,
                          key,
                          periodToEdit?.startDay,
                          periodToEdit?.endDay,
                        )),
                        day: _selected,
                        today: today,
                        period: periodToEdit,
                        action: _periodAction,
                        busy: _busy,
                        onSave: (start, end) => _run(
                          () async {
                            await _repository.savePeriod(
                              _access,
                              start,
                              end,
                              previousStart: periodToEdit?.startDay,
                            );
                            if (!mounted) return;
                            setState(() {
                              if (_editorOrigin != _CycleArea.calendar ||
                                  _periodAction == _PeriodAction.start) {
                                _selected = cycleCivilDate(
                                  DateTime.parse(
                                    _periodAction == _PeriodAction.end
                                        ? end!
                                        : start,
                                  ),
                                );
                                _month = DateTime.utc(
                                  _selected.year,
                                  _selected.month,
                                );
                              }
                              _area = _editorOrigin;
                            });
                          },
                          success: switch (_periodAction) {
                            _PeriodAction.start => 'Início registrado.',
                            _PeriodAction.end => 'Término registrado.',
                            _PeriodAction.edit => 'Menstruação atualizada.',
                          },
                        ),
                        onDelete:
                            _periodAction != _PeriodAction.edit ||
                                periodToEdit == null
                            ? null
                            : () => _confirm(
                                'Excluir a menstruação registrada?',
                                () => _repository.deletePeriod(
                                  _access,
                                  periodToEdit.startDay,
                                ),
                              ),
                      ),
                    if (_area == _CycleArea.record) ...[
                      LifeSectionTitle('Como estou hoje?'),
                      const SizedBox(height: 6),
                      Text('Registro em ${dateFormat.format(_selected)}'),
                      const SizedBox(height: 8),
                      if (_area == _CycleArea.record)
                        _DailyEditor(
                          key: ValueKey((key, record, config.contraceptive)),
                          record: record,
                          tracking: config.contraceptive,
                          busy: _busy,
                          onSave: (flow, symptoms, mood, taken) =>
                              _run(() async {
                                await _repository.saveDay(
                                  _access,
                                  key,
                                  flow: flow,
                                  symptoms: symptoms,
                                  mood: mood,
                                  contraceptiveTaken: taken,
                                );
                                if (mounted)
                                  setState(() => _area = _editorOrigin);
                              }, success: 'Registro do dia salvo.'),
                          onDelete: record == null
                              ? null
                              : () => _confirm(
                                  'Excluir o registro deste dia?',
                                  () => _repository.deleteDay(_access, key),
                                ),
                        ),
                    ],
                    if (notice != null &&
                        (_area == _CycleArea.record ||
                            _area == _CycleArea.period))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: notice,
                      ),
                    if (_area == _CycleArea.history) ...[
                      LifePanel(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(
                                '${value.periods.length} menstruações registradas',
                              ),
                            ),
                            if (intervals.isNotEmpty)
                              ListTile(
                                title: Text(
                                  'Intervalo médio observado de ${(intervals.reduce((a, b) => a + b) / intervals.length).toStringAsFixed(1)} dias',
                                ),
                              ),
                            if (averageDuration != null)
                              ListTile(
                                title: Text(
                                  'Duração média registrada de ${averageDuration.toStringAsFixed(1)} dias',
                                ),
                              ),
                            if (value.periods.isNotEmpty) const Divider(),
                            for (final row in value.periods)
                              ListTile(
                                title: Text(
                                  'Menstruação em ${dateFormat.format(DateTime.parse(row.startDay))}',
                                ),
                                subtitle: Text(
                                  row.endDay == null
                                      ? 'Sem término registrado'
                                      : 'Término em ${dateFormat.format(DateTime.parse(row.endDay!))} · ${cycleCivilDate(DateTime.parse(row.endDay!)).difference(cycleCivilDate(DateTime.parse(row.startDay))).inDays + 1} dias registrados',
                                ),
                                onTap: () => _openRecord(
                                  cycleCivilDate(DateTime.parse(row.startDay)),
                                  periodAction: _PeriodAction.edit,
                                ),
                              ),
                            if (value.days.isNotEmpty) ...[
                              const Divider(),
                              const ListTile(
                                title: LifeSectionTitle('Registros do dia'),
                              ),
                            ],
                            for (final row in [
                              ...value.days,
                            ]..sort((a, b) => b.day.compareTo(a.day)))
                              ListTile(
                                title: Text(
                                  dateFormat.format(DateTime.parse(row.day)),
                                ),
                                subtitle: Text(
                                  [
                                    if (row.flow != null) 'Fluxo ${row.flow}',
                                    if (row.mood != null) row.mood!,
                                    if (row.symptoms != null) row.symptoms!,
                                    if (row.contraceptiveTaken)
                                      'Uso de anticoncepcional registrado',
                                  ].join(' · '),
                                ),
                                onTap: () => _openRecord(
                                  cycleCivilDate(DateTime.parse(row.day)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (_area == _CycleArea.settings) ...[
                      LifePanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _CycleDurationForm(
                              key: ValueKey((
                                config.usualCycleDays,
                                config.usualPeriodDays,
                              )),
                              config: config,
                              busy: _busy,
                              onSave: (cycle, period) => _run(
                                () => _repository.configure(
                                  _access,
                                  cycle,
                                  period,
                                ),
                                success: 'Configuração atualizada.',
                              ),
                            ),
                            SwitchListTile(
                              title: const Text('Controle de anticoncepcional'),
                              subtitle: const Text(
                                'Este registro é pessoal e não confirma proteção contraceptiva.',
                              ),
                              value: config.contraceptive,
                              onChanged: _busy
                                  ? null
                                  : (enabled) => _run(
                                      () =>
                                          _repository.setContraceptiveTracking(
                                            _access,
                                            enabled,
                                          ),
                                    ),
                            ),
                            SwitchListTile(
                              title: const Text('Exigir credencial do Android'),
                              subtitle: const Text(
                                'Proteja o calendário, o histórico e as configurações com PIN ou biometria do dispositivo.',
                              ),
                              value: config.protected,
                              onChanged: _busy ? null : widget.onProtect,
                            ),
                            if (_repository.supportsReminders)
                              for (final purpose in CycleReminderPurpose.values)
                                if (purpose !=
                                        CycleReminderPurpose.contraceptive ||
                                    config.contraceptive)
                                  _reminderForm(
                                    purpose,
                                    value.reminders
                                        .where(
                                          (row) => row.purpose == purpose.name,
                                        )
                                        .firstOrNull,
                                  ),
                            ListTile(
                              title: const Text('Desativar acompanhamento'),
                              subtitle: const Text(
                                'Mantém o histórico e cancela os lembretes.',
                              ),
                              onTap: _busy
                                  ? null
                                  : () => _confirm(
                                      'Desativar acompanhamento e cancelar os lembretes?',
                                      () => _repository.deactivate(_access),
                                    ),
                            ),
                            ListTile(
                              title: const Text('Excluir histórico menstrual'),
                              subtitle: const Text(
                                'Remove registros e cancela os lembretes.',
                              ),
                              onTap: _busy
                                  ? null
                                  : () => _confirm(
                                      'Excluir todo o histórico menstrual?',
                                      () => _repository.deleteHistory(_access),
                                      success: 'Histórico excluído.',
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _reminderForm(
    CycleReminderPurpose purpose,
    CycleReminderEntry? entry,
  ) => _CycleReminderForm(
    key: ValueKey((purpose, entry?.opaqueId, entry?.minute, _reminderRevision)),
    purpose: purpose,
    entry: entry,
    status: () => _repository.reminderStatus(_access, purpose),
    busy: _busy,
    onSave: (minute, message) => _run(() async {
      final scheduled = await _repository.scheduleReminder(
        _access,
        purpose,
        minute,
        message,
      );
      if (mounted) {
        setState(() {
          _reminderRevision++;
          if (!scheduled) _message = 'Permissão de notificações não concedida.';
        });
      }
    }),
    onCancel: entry == null
        ? null
        : () => _run(
            () => _repository.cancelReminder(_access, purpose),
            success: 'Lembrete cancelado.',
          ),
  );
}

class _CycleSummary extends StatelessWidget {
  const _CycleSummary({
    required this.today,
    required this.dayOfCycle,
    required this.cycleLength,
    required this.latestStart,
    required this.forecast,
  });
  final DateTime today;
  final int? dayOfCycle;
  final int cycleLength;
  final DateTime? latestStart;
  final CycleForecast? forecast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final scheduled = forecast;
    final day = dayOfCycle;
    final ovulation = scheduled?.ovulation;
    final phase = ovulation == null
        ? null
        : today == ovulation
        ? 'Ovulação estimada para hoje'
        : today.isBefore(ovulation)
        ? 'Fase estimada anterior à ovulação'
        : 'Fase estimada posterior à ovulação';
    final date = DateFormat('dd/MM/yyyy');
    return LifePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const LifeIcon(Icons.spa_outlined),
              const SizedBox(width: 12),
              Expanded(child: Text('Meu ciclo', style: text.headlineSmall)),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Área privada deste dispositivo.'),
          if (latestStart == null) ...[
            const SizedBox(height: 12),
            Text(
              'Seu primeiro registro começa pela data.',
              style: text.titleMedium,
            ),
          ],
          if (day != null) ...[
            const SizedBox(height: 24),
            Center(
              child: Semantics(
                label: 'Dia $day do ciclo',
                child: ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 142,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CircularProgressIndicator(
                            value: day / cycleLength,
                            strokeWidth: 8,
                            color: colors.primary,
                            backgroundColor: colors.outlineVariant,
                          ),
                        ),
                        Text('$day', style: text.headlineMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const ExcludeSemantics(
              child: Text('Dia do ciclo', textAlign: TextAlign.center),
            ),
          ],
          const SizedBox(height: 16),
          if (latestStart != null)
            Text('Último início registrado em ${date.format(latestStart!)}'),
          if (scheduled == null)
            const Text(
              'Próxima menstruação indisponível com os registros atuais.',
            )
          else ...[
            Text(
              'Próxima menstruação estimada em ${date.format(scheduled.nextPeriod)}',
              style: text.titleMedium,
            ),
            if (phase != null)
              Text(phase, style: TextStyle(color: colors.secondary)),
            if (scheduled.fertileFrom != null)
              Text(
                'Janela fértil estimada de ${date.format(scheduled.fertileFrom!)} a ${date.format(scheduled.fertileThrough!)}',
              ),
          ],
        ],
      ),
    );
  }
}

class _CycleCalendar extends StatelessWidget {
  const _CycleCalendar({
    required this.month,
    required this.selected,
    required this.today,
    required this.periods,
    required this.days,
    required this.forecast,
    required this.onSelect,
    required this.onMonth,
  });

  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final List<CyclePeriod> periods;
  final List<CycleDailyRecord> days;
  final CycleForecast? forecast;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onMonth;

  @override
  Widget build(BuildContext context) {
    final offset = month.weekday - 1;
    final count = DateTime.utc(month.year, month.month + 1, 0).day;
    final loggedDays = {for (final row in days) row.day};
    return Card(
      color: context.life.card,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mês anterior',
                  onPressed: month.year <= 1900 && month.month == 1
                      ? null
                      : () => onMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    DateFormat('MMMM yyyy', 'pt_BR').format(month),
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  tooltip: 'Próximo mês',
                  onPressed: month.year >= 2100 && month.month == 12
                      ? null
                      : () => onMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Row(
              children: [
                for (final name in ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'])
                  Expanded(child: Center(child: Text(name))),
              ],
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent:
                    MediaQuery.textScalerOf(context).scale(12) * 2 + 26,
              ),
              itemCount: count + offset,
              itemBuilder: (context, index) {
                if (index < offset) return const SizedBox.shrink();
                final day = DateTime.utc(
                  month.year,
                  month.month,
                  index - offset + 1,
                );
                final key = cycleDayKey(day);
                final event = periods.any(
                  (row) =>
                      row.startDay.compareTo(key) <= 0 &&
                      (row.endDay == null
                          ? row.startDay == key
                          : row.endDay!.compareTo(key) >= 0),
                );
                final predicted =
                    forecast != null &&
                    _inRange(
                      day,
                      forecast!.nextPeriod,
                      forecast!.predictedPeriodEnd,
                    );
                final ovulation = day == forecast?.ovulation;
                final fertile =
                    forecast?.fertileFrom != null &&
                    _inRange(
                      day,
                      forecast!.fertileFrom!,
                      forecast!.fertileThrough!,
                    );
                final logged = loggedDays.contains(key);
                final markers = [
                  if (event)
                    (
                      label: 'menstruação registrada',
                      color: context.life.cycle,
                    ),
                  if (predicted)
                    (
                      label: 'menstruação prevista',
                      color: context.life.tone(
                        Colors.pinkAccent.shade100,
                        const Color(0xff952854),
                      ),
                    ),
                  if (ovulation)
                    (label: 'ovulação estimada', color: context.life.attention),
                  if (fertile)
                    (
                      label: 'janela fértil estimada',
                      color: Colors.purpleAccent,
                    ),
                  if (logged)
                    (
                      label: 'registro diário',
                      color: context.life.tone(
                        const Color(0xffbda2ed),
                        const Color(0xff64349c),
                      ),
                    ),
                ];
                final label = [
                  DateFormat('dd/MM/yyyy').format(day),
                  if (day == today) 'hoje',
                  if (markers.isEmpty) 'sem registros ou estimativas',
                  ...markers.map((marker) => marker.label),
                ].join(', ');
                return Semantics(
                  label: label,
                  selected: selected == day,
                  button: true,
                  excludeSemantics: true,
                  onTap: () => onSelect(day),
                  child: InkWell(
                    onTap: () => onSelect(day),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: selected == day
                            ? Border.all(color: context.life.cycle, width: 2)
                            : day == today
                            ? Border.all(
                                color: context.life.tone(
                                  const Color(0xffbda2ed),
                                  const Color(0xff64349c),
                                ),
                              )
                            : predicted
                            ? Border.all(
                                color: context.life.cycle.withValues(alpha: .5),
                              )
                            : null,
                        borderRadius: BorderRadius.circular(8),
                        color: event
                            ? context.life.cycle.withValues(alpha: 0.24)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${day.day}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Wrap(
                            spacing: 2,
                            children: [
                              for (final marker in markers.take(3))
                                _Dot(marker.color),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              children: [
                _legend(context.life.cycle, 'Menstruação registrada'),
                _legend(
                  context.life.tone(
                    Colors.pinkAccent.shade100,
                    const Color(0xff952854),
                  ),
                  'Menstruação prevista',
                ),
                _legend(context.life.attention, 'Ovulação estimada'),
                _legend(Colors.purpleAccent, 'Janela fértil estimada'),
                _legend(
                  context.life.tone(
                    const Color(0xffbda2ed),
                    const Color(0xff64349c),
                  ),
                  'Registro diário',
                ),
                _legend(
                  context.life.tone(
                    const Color(0xffbda2ed),
                    const Color(0xff64349c),
                  ),
                  'Contorno lilás · Hoje',
                ),
                _legend(
                  context.life.cycle,
                  'Contorno rosa forte · Selecionado',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _inRange(DateTime date, DateTime from, DateTime to) =>
      !date.isBefore(from) && !date.isAfter(to);
  Widget _legend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _Dot(color),
      const SizedBox(width: 4),
      Flexible(child: Text(label)),
    ],
  );
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) =>
      Icon(Icons.circle, color: color, size: 5);
}

enum _PeriodAction { start, end, edit }

enum _PeriodField { start, end }

class _PeriodEditor extends StatefulWidget {
  const _PeriodEditor({
    super.key,
    required this.day,
    required this.today,
    required this.period,
    required this.action,
    required this.busy,
    required this.onSave,
    this.onDelete,
  });

  final DateTime day;
  final DateTime today;
  final CyclePeriod? period;
  final _PeriodAction action;
  final bool busy;
  final void Function(String, String?) onSave;
  final VoidCallback? onDelete;

  @override
  State<_PeriodEditor> createState() => _PeriodEditorState();
}

class _PeriodEditorState extends State<_PeriodEditor> {
  late DateTime _start = widget.period == null
      ? cycleCivilDate(widget.day)
      : cycleCivilDate(DateTime.parse(widget.period!.startDay));
  late DateTime? _end = widget.action == _PeriodAction.end
      ? cycleCivilDate(widget.day)
      : widget.period?.endDay == null
      ? null
      : cycleCivilDate(DateTime.parse(widget.period!.endDay!));
  _PeriodField? _editing;
  bool _showEnd = false;

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('dd/MM/yyyy');
    final action = widget.action;
    final end = _end;
    final invalid = end?.isBefore(_start) ?? false;
    final editing = _editing;
    final endField = editing == _PeriodField.end;
    final canEdit = !widget.busy && editing == null;
    final title = switch (action) {
      _PeriodAction.start => 'Registrar início',
      _PeriodAction.end => 'Registrar término',
      _PeriodAction.edit => 'Editar menstruação',
    };
    return LifePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LifeSectionTitle(title),
          const SizedBox(height: 7),
          if (action == _PeriodAction.start)
            const Text('Você pode registrar o término em outro dia.'),
          if (action == _PeriodAction.end)
            Text('Início registrado em ${format.format(_start)}.'),
          if (action != _PeriodAction.end)
            OutlinedButton.icon(
              onPressed: canEdit
                  ? () => setState(() => _editing = _PeriodField.start)
                  : null,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Início · ${format.format(_start)}'),
            ),
          if (action != _PeriodAction.start || _showEnd || end != null)
            OutlinedButton.icon(
              onPressed: canEdit
                  ? () => setState(() => _editing = _PeriodField.end)
                  : null,
              icon: const Icon(Icons.event_available_outlined),
              label: Text(
                end == null
                    ? 'Escolher término'
                    : 'Término · ${format.format(end)}',
              ),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: canEdit
                    ? () => setState(() {
                        _showEnd = true;
                        _editing = _PeriodField.end;
                      })
                    : null,
                child: const Text('Já terminou? Informar término'),
              ),
            ),
          if (editing != null) ...[
            const SizedBox(height: 8),
            if (endField)
              Text('Escolha entre ${format.format(_start)} e hoje.'),
            CycleDatePicker(
              key: ValueKey(editing),
              initialDate: endField ? end ?? _start : _start,
              firstDate: endField ? _start : DateTime.utc(1900),
              lastDate: widget.today,
              onConfirm: (date) => setState(() {
                if (endField) {
                  _end = date;
                } else {
                  _start = date;
                }
                _editing = null;
              }),
              onCancel: () => setState(() {
                _editing = null;
                if (end == null) _showEnd = false;
              }),
            ),
          ],
          if (end != null && action != _PeriodAction.end && editing == null)
            TextButton(
              onPressed: canEdit
                  ? () => setState(() {
                      _end = null;
                      _showEnd = false;
                    })
                  : null,
              child: const Text('Remover término'),
            ),
          if (invalid)
            Semantics(
              liveRegion: true,
              child: Text(
                'Escolha um término a partir do início ou remova o término.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: canEdit && !invalid
                ? () => widget.onSave(
                    cycleDayKey(_start),
                    end == null ? null : cycleDayKey(end),
                  )
                : null,
            child: Text(switch (action) {
              _PeriodAction.start => 'Salvar início',
              _PeriodAction.end => 'Salvar término',
              _PeriodAction.edit => 'Salvar alterações',
            }),
          ),
          if (widget.onDelete != null)
            TextButton(
              onPressed: canEdit ? widget.onDelete : null,
              child: const Text('Excluir menstruação'),
            ),
        ],
      ),
    );
  }
}

class _DailyEditor extends StatefulWidget {
  const _DailyEditor({
    super.key,
    required this.record,
    required this.tracking,
    required this.busy,
    required this.onSave,
    this.onDelete,
  });
  final CycleDailyRecord? record;
  final bool tracking;
  final bool busy;
  final void Function(String?, String, String, bool) onSave;
  final VoidCallback? onDelete;

  @override
  State<_DailyEditor> createState() => _DailyEditorState();
}

class _DailyEditorState extends State<_DailyEditor> {
  late String? _flow = widget.record?.flow;
  late final _symptoms = TextEditingController(text: widget.record?.symptoms);
  late final _mood = TextEditingController(text: widget.record?.mood);
  late bool _taken = widget.record?.contraceptiveTaken ?? false;
  static const _noSymptoms = 'Sem sintomas';
  static const _moods = ['Bem', 'Tranquila', 'Sensível', 'Irritada', 'Triste'];
  static const _suggestions = [
    _noSymptoms,
    'Cólicas',
    'Dor de cabeça',
    'Inchaço',
    'Cansaço',
    'Acne',
    'Sensibilidade',
  ];

  List<String> get _selectedSymptoms => _symptoms.text
      .split(' · ')
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toList();

  @override
  void dispose() {
    _symptoms.dispose();
    _mood.dispose();
    super.dispose();
  }

  void _toggleSymptom(String symptom, bool selected) {
    final tokens = _selectedSymptoms;
    if (selected && symptom == _noSymptoms) {
      tokens
        ..clear()
        ..add(_noSymptoms);
    } else if (selected) {
      tokens
        ..remove(_noSymptoms)
        ..add(symptom);
    } else {
      tokens.remove(symptom);
    }
    final updated = tokens.join(' · ');
    if (updated.length > 500) return;
    setState(() => _symptoms.text = updated);
  }

  Widget _group(String title, List<Widget> children) => LifePanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LifeSectionTitle(title),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final disabled = widget.busy;
    final symptoms = _selectedSymptoms;
    final hasEntry =
        _flow != null ||
        _mood.text.trim().isNotEmpty ||
        _symptoms.text.trim().isNotEmpty ||
        _taken;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _group('Sintomas', [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final symptom in _suggestions)
                FilterChip(
                  label: Text(symptom),
                  selected: symptoms.contains(symptom),
                  onSelected: disabled
                      ? null
                      : (selected) => _toggleSymptom(symptom, selected),
                ),
            ],
          ),
        ]),
        const SizedBox(height: 10),
        _group('Fluxo', [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final flow in <String?>[null, ...CycleRepository.flows])
                ChoiceChip(
                  label: Text(flow ?? 'Não informado'),
                  selected: _flow == flow,
                  onSelected: disabled
                      ? null
                      : (_) => setState(() => _flow = flow),
                ),
            ],
          ),
        ]),
        const SizedBox(height: 10),
        _group('Humor', [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final mood in _moods)
                ChoiceChip(
                  label: Text(mood),
                  selected: _mood.text == mood,
                  onSelected: disabled
                      ? null
                      : (selected) =>
                            setState(() => _mood.text = selected ? mood : ''),
                ),
            ],
          ),
        ]),
        const SizedBox(height: 10),
        ExpansionTile(
          title: const Text('Mais detalhes'),
          initiallyExpanded:
              (_mood.text.isNotEmpty && !_moods.contains(_mood.text)) ||
              symptoms.any((symptom) => !_suggestions.contains(symptom)),
          children: [
            const SizedBox(height: 8),
            TextField(
              controller: _mood,
              enabled: !disabled,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Humor em suas palavras',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _symptoms,
              enabled: !disabled,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Sintomas e observações',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        if (widget.tracking || _taken) ...[
          const SizedBox(height: 10),
          _group('Anticoncepcional', [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Uso de anticoncepcional registrado'),
              value: _taken,
              onChanged: disabled
                  ? null
                  : (value) => setState(() => _taken = value ?? false),
            ),
          ]),
        ],
        const SizedBox(height: 12),
        FilledButton(
          onPressed: disabled || !hasEntry
              ? null
              : () => widget.onSave(_flow, _symptoms.text, _mood.text, _taken),
          child: const Text('Salvar registro do dia'),
        ),
        if (widget.onDelete != null)
          TextButton(
            onPressed: disabled ? null : widget.onDelete,
            child: const Text('Excluir registro do dia'),
          ),
      ],
    );
  }
}

class _CycleDurationForm extends StatefulWidget {
  const _CycleDurationForm({
    super.key,
    required this.config,
    required this.busy,
    required this.onSave,
  });
  final CycleConfiguration config;
  final bool busy;
  final void Function(int, int) onSave;

  @override
  State<_CycleDurationForm> createState() => _CycleDurationFormState();
}

class _CycleDurationFormState extends State<_CycleDurationForm> {
  late String _cycle = widget.config.usualCycleDays == 0
      ? ''
      : widget.config.usualCycleDays.toString();
  late String _period = widget.config.usualPeriodDays == 0
      ? ''
      : widget.config.usualPeriodDays.toString();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextFormField(
        initialValue: _cycle,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Duração média do ciclo em dias',
        ),
        onChanged: (value) => _cycle = value,
      ),
      TextFormField(
        initialValue: _period,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Duração da menstruação em dias',
        ),
        onChanged: (value) => _period = value,
      ),
      FilledButton(
        onPressed: widget.busy
            ? null
            : () => widget.onSave(
                int.tryParse(_cycle.trim()) ?? 0,
                int.tryParse(_period.trim()) ?? 0,
              ),
        child: const Text('Salvar durações'),
      ),
    ],
  );
}

class _CycleReminderForm extends StatefulWidget {
  const _CycleReminderForm({
    super.key,
    required this.purpose,
    required this.entry,
    required this.status,
    required this.busy,
    required this.onSave,
    this.onCancel,
  });
  final CycleReminderPurpose purpose;
  final CycleReminderEntry? entry;
  final Future<MedicationReminderStatus?> Function() status;
  final bool busy;
  final void Function(int, String) onSave;
  final VoidCallback? onCancel;

  @override
  State<_CycleReminderForm> createState() => _CycleReminderFormState();
}

class _CycleReminderFormState extends State<_CycleReminderForm> {
  late String _time = widget.entry == null
      ? ''
      : '${(widget.entry!.minute ~/ 60).toString().padLeft(2, '0')}:${(widget.entry!.minute % 60).toString().padLeft(2, '0')}';
  late String _message = widget.entry?.message ?? '';
  late final _status = widget.status();
  bool _invalid = false;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(
      widget.purpose == CycleReminderPurpose.personal
          ? 'Lembrete pessoal'
          : 'Lembrete de anticoncepcional',
    ),
    children: [
      const Text(
        'A notificação externa é genérica. O texto abaixo fica disponível neste módulo.',
      ),
      if (widget.entry != null)
        FutureBuilder<MedicationReminderStatus?>(
          future: _status,
          builder: (context, snapshot) {
            if (!snapshot.hasError &&
                snapshot.connectionState != ConnectionState.done)
              return const SizedBox.shrink();
            final state = snapshot.data;
            return Text(
              state?.armed == true &&
                      state?.allowed == true &&
                      state?.minuteOfDay == widget.entry?.minute
                  ? (state?.exact == true
                        ? 'Lembrete ativo'
                        : 'Lembrete ativo. A entrega pode atrasar.')
                  : 'Lembrete sem entrega confirmada. Confira a permissão e salve novamente.',
            );
          },
        ),
      TextFormField(
        initialValue: _time,
        keyboardType: TextInputType.datetime,
        decoration: InputDecoration(
          labelText: 'Horário diário (HH:MM)',
          errorText: _invalid ? 'Informe um horário válido.' : null,
        ),
        onChanged: (value) => _time = value,
      ),
      TextFormField(
        initialValue: _message,
        maxLength: 120,
        decoration: const InputDecoration(
          labelText: 'Texto para exibição dentro do módulo',
        ),
        onChanged: (value) => _message = value,
      ),
      FilledButton(
        onPressed: widget.busy
            ? null
            : () {
                final match = RegExp(
                  r'^([01]?\d|2[0-3]):([0-5]\d)$',
                ).firstMatch(_time.trim());
                setState(() => _invalid = match == null);
                if (match != null)
                  widget.onSave(
                    int.parse(match[1]!) * 60 + int.parse(match[2]!),
                    _message,
                  );
              },
        child: const Text('Salvar lembrete'),
      ),
      if (widget.onCancel != null)
        TextButton(
          onPressed: widget.busy ? null : widget.onCancel,
          child: const Text('Cancelar lembrete'),
        ),
    ],
  );
}
