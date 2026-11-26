import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/health/services/local_medication_reminder.dart';

class LocalMedicationReminderDialog extends ConsumerStatefulWidget {
  const LocalMedicationReminderDialog({required this.medication, super.key});

  final Medication medication;

  @override
  ConsumerState<LocalMedicationReminderDialog> createState() =>
      _LocalMedicationReminderDialogState();
}

class _LocalMedicationReminderDialogState
    extends ConsumerState<LocalMedicationReminderDialog> {
  late Future<MedicationReminderStatus> _status = _readStatus();
  bool _busy = false;
  String? _message;

  Future<MedicationReminderStatus> _readStatus() => ref
      .read(localMedicationReminderProvider)!
      .status(widget.medication.firestoreId);

  Future<void> _apply(Future<bool> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final accepted = await action();
      if (!accepted)
        _message =
            'Permita as notificações do Life OS no Android para agendar.';
    } on PlatformException catch (error) {
      _message = error.code == 'HEALTH_REMINDER_EXPIRED'
          ? 'O próximo horário está fora do período do medicamento.'
          : 'Não foi possível atualizar o lembrete. Confira o estado e tente novamente.';
    } catch (_) {
      _message =
          'Não foi possível atualizar o lembrete. Confira o estado e tente novamente.';
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _status = _readStatus();
        });
      }
    }
  }

  Future<void> _pickTime(int? minute) async {
    final selected = await showTimePicker(
      context: context,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
      initialTime: minute == null
          ? TimeOfDay.now()
          : TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    if (!mounted || selected == null) return;
    await _apply(
      () => ref
          .read(healthRepositoryProvider)
          .scheduleLocalMedicationReminder(
            widget.medication.firestoreId,
            selected.hour * 60 + selected.minute,
          ),
    );
  }

  Future<void> _cancel() => _apply(() async {
    await ref
        .read(localMedicationReminderProvider)!
        .cancel(widget.medication.firestoreId);
    return true;
  });

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Lembrete de medicamento'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<MedicationReminderStatus>(
            future: _status,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LinearProgressIndicator();
              }
              final status = snapshot.data;
              if (status == null)
                return const Text('Não foi possível consultar o lembrete.');
              final minute = status.minuteOfDay;
              final time = minute == null
                  ? null
                  : MaterialLocalizations.of(context).formatTimeOfDay(
                      TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
                      alwaysUse24HourFormat: true,
                    );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(switch ((time, status.armed, status.allowed)) {
                    (null, _, _) => 'Nenhum lembrete agendado.',
                    (final String hour, _, false) =>
                      'Horário salvo às $hour. Notificações desativadas.',
                    (final String hour, false, true) =>
                      'Horário salvo às $hour. Agende novamente para rearmar.',
                    (final String hour, true, true) => 'Todos os dias às $hour',
                  }),
                  if (!status.exact)
                    const Text('O Android pode atrasar o aviso.'),
                  FilledButton(
                    onPressed: _busy ? null : () => _pickTime(minute),
                    child: Text(
                      minute == null ? 'Agendar lembrete' : 'Alterar horário',
                    ),
                  ),
                  if (minute != null)
                    TextButton(
                      onPressed: _busy ? null : _cancel,
                      child: const Text('Cancelar lembrete'),
                    ),
                ],
              );
            },
          ),
          if (_message case final message?)
            Semantics(liveRegion: true, child: Text(message)),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
    ],
  );
}
