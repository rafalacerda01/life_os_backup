import 'package:flutter/material.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'providers/check_in_provider.dart';
import 'package:life_os/core/services/emulator_account_runtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/checkin_controller.dart';

class CheckInScreen extends ConsumerWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Escuta o estado atual vindo do Controller
    final isLocal =
        ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst;
    final state = ref.watch(checkInControllerProvider);
    // 2. Acesso aos métodos do Controller (sem disparar rebuilds)
    final controller = ref.read(checkInControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Check-in de Estado')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            LifePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LifeIcon(Icons.tune_rounded),
                  const SizedBox(height: 12),
                  Text(
                    'Como você está hoje?',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Registre sua percepção de energia, foco e motivação de 1 a 5.',
                  ),
                ],
              ),
            ),
            if (isLocal)
              const _LocalCheckInHistory()
            else if (ref.watch(emulatorAccountRuntimeProvider) != null)
              ref
                  .watch(checkInHistoryProvider)
                  .when(
                    data: (entries) => Text(
                      entries.isEmpty
                          ? 'Sem registros anteriores.'
                          : 'Último registro: ${entries.first.energy} / ${entries.first.focus} / ${entries.first.motivation}',
                      key: const ValueKey('checkin-history'),
                    ),
                    loading: () => const Text('Carregando registros…'),
                    error: (e, s) => const Text('Histórico indisponível.'),
                  ),
            const SizedBox(height: 30),

            // Reagindo e enviando ações para o Controller
            _buildSliderRow(
              Icons.bolt_outlined,
              'Energia',
              "Nível de Energia ⚡",
              state.energy,
              controller.updateEnergy,
            ),
            const SizedBox(height: 24),
            _buildSliderRow(
              Icons.center_focus_strong_outlined,
              'Foco',
              "Capacidade de Foco 🎯",
              state.focus,
              controller.updateFocus,
            ),
            const SizedBox(height: 24),
            _buildSliderRow(
              Icons.rocket_launch_outlined,
              'Motivação',
              "Motivação Interna 🚀",
              state.motivation,
              controller.updateMotivation,
            ),
            const SizedBox(height: 18),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5D0EFF),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              // Desabilita o botão se estiver carregando
              onPressed: state.isLoading
                  ? null
                  : () {
                      // Dispara a lógica de negócio no controller
                      controller.submitCheckIn(
                        onSuccess: () {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Check-in salvo."),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          if (!isLocal &&
                              ref.read(emulatorAccountRuntimeProvider) ==
                                  null &&
                              Navigator.canPop(context))
                            Navigator.pop(context);
                        },
                        onError: () {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Não foi possível registrar seu check-in. Tente novamente.",
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                      );
                    },
              child: state.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      "Registrar Métricas",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderRow(
    IconData icon,
    String title,
    String keyLabel,
    double value,
    ValueChanged<double> onChanged,
  ) => LifePanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            LifeIcon(icon),
            const SizedBox(width: 10),
            Expanded(child: LifeSectionTitle(title)),
            Text('${value.round()}/5'),
          ],
        ),
        Semantics(
          label: title,
          child: Slider(
            key: ValueKey(keyLabel),
            value: value,
            min: 1,
            max: 5,
            divisions: 4,
            label: '${value.round()} de 5',
            semanticFormatterCallback: (value) => '${value.round()} de 5',
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  );
}

class _LocalCheckInHistory extends ConsumerWidget {
  const _LocalCheckInHistory();
  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      Expanded(
        child: ref
            .watch(checkInHistoryProvider)
            .when(
              data: (entries) => Text(
                entries.isEmpty
                    ? 'Sem registros anteriores.'
                    : 'Último registro: ${entries.first.energy} / ${entries.first.focus} / ${entries.first.motivation}',
                key: const ValueKey('checkin-history'),
                maxLines: 2,
              ),
              loading: () => const Text('Carregando registros…'),
              error: (error, stack) => const Text('Histórico indisponível.'),
            ),
      ),
      TextButton(
        key: const ValueKey('checkin-open-history'),
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (sheetContext) => SizedBox(
            height: MediaQuery.sizeOf(context).height * .65,
            child: SafeArea(
              child: Consumer(
                builder: (context, ref, child) => ref
                    .watch(checkInHistoryProvider)
                    .when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, stack) =>
                          const Center(child: Text('Histórico indisponível.')),
                      data: (entries) => entries.isEmpty
                          ? const LifeStatus(
                              icon: Icons.history_rounded,
                              message:
                                  'Sem check-ins registrados. Salve o primeiro para iniciar sua linha do tempo.',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              itemCount: entries.length,
                              itemBuilder: (context, index) {
                                final entry = entries[index];
                                final day = entry.createdAt.toLocal();
                                final firstOnDay =
                                    index == 0 ||
                                    !DateUtils.isSameDay(
                                      day,
                                      entries[index - 1].createdAt.toLocal(),
                                    );
                                final l10n = MaterialLocalizations.of(context);
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (firstOnDay)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        child: LifeSectionTitle(
                                          l10n.formatFullDate(day),
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: LifePanel(
                                        padding: EdgeInsets.zero,
                                        child: ListTile(
                                          leading: const LifeIcon(
                                            Icons.monitor_heart_outlined,
                                          ),
                                          title: Text(
                                            l10n.formatTimeOfDay(
                                              TimeOfDay.fromDateTime(day),
                                            ),
                                          ),
                                          subtitle: Text(
                                            'Energia ${entry.energy.round()} · Foco ${entry.focus.round()} · Motivação ${entry.motivation.round()}',
                                          ),
                                          trailing: IconButton(
                                            key: ValueKey(
                                              'checkin-delete-${entry.id}',
                                            ),
                                            tooltip: 'Excluir check-in',
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            onPressed: () async {
                                              final confirmed =
                                                  await showDialog<bool>(
                                                    context: context,
                                                    builder: (context) =>
                                                        AlertDialog(
                                                          title: const Text(
                                                            'Excluir check-in',
                                                          ),
                                                          content: Text(
                                                            'Excluir o registro local de ${entry.id}?',
                                                          ),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                    context,
                                                                    false,
                                                                  ),
                                                              child: const Text(
                                                                'Cancelar',
                                                              ),
                                                            ),
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                    context,
                                                                    true,
                                                                  ),
                                                              child: const Text(
                                                                'Excluir',
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                  );
                                              if (confirmed != true ||
                                                  !context.mounted)
                                                return;
                                              try {
                                                await ref
                                                    .read(
                                                      checkInRepositoryProvider,
                                                    )
                                                    .deleteLocalDailyMetrics(
                                                      entry.id,
                                                    );
                                              } catch (error) {
                                                if (context.mounted)
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Não foi possível excluir o registro. Tente novamente.',
                                                      ),
                                                    ),
                                                  );
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
              ),
            ),
          ),
        ),
        child: const Text('Histórico'),
      ),
    ],
  );
}
