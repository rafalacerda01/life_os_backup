import 'package:life_os/core/theme/life_theme.dart';
import 'dart:math' as math;
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/core/services/emulator_account_runtime.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:life_os/features/focus/data/repositories/focus_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/features/focus/presentation/providers/providers/focus_provider.dart';
import 'package:life_os/features/focus/presentation/providers/screens/target_selection_screen.dart';
import 'package:life_os/features/circles/domain/entities/challenge_entity.dart';
import 'package:life_os/features/circles/presentation/circle_focus_contribution_provider.dart';

class FocusScreen extends ConsumerWidget {
  const FocusScreen({super.key});

  static const Color _green = Color(0xFF34D399);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusState = ref.watch(focusProvider);

    final offline =
        ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst;
    final activeCircleIdAsync =
        offline || ref.watch(emulatorAccountRuntimeProvider) != null
        ? const AsyncData<String?>(null)
        : ref.watch(activeCircleIdForFocusProvider);
    final activeCircleId = activeCircleIdAsync.asData?.value;

    final circleChallengesAsync = activeCircleId == null
        ? null
        : ref.watch(circleChallengeWindowsProvider(activeCircleId));

    final circleChallenges =
        circleChallengesAsync?.asData?.value ?? const <CircleChallengeWindow>[];

    final eligibleCircleChallengeCount = _eligibleCircleChallengeCount(
      focusState,
      circleChallenges,
    );

    final minutes = (focusState.durationRemaining ~/ 60).toString().padLeft(
      2,
      '0',
    );

    final seconds = (focusState.durationRemaining % 60).toString().padLeft(
      2,
      '0',
    );

    final hasTarget = focusState.activeTargetId != null;
    final isBreak = focusState.isBreak;

    return Scaffold(
      backgroundColor: context.life.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompactHeight = constraints.maxHeight < 700;

            final timerSize = math.min(
              constraints.maxWidth - 72,
              isCompactHeight ? 250.0 : 290.0,
            );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20,
                isCompactHeight ? 12 : 20,
                20,
                28,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      constraints.maxHeight - (isCompactHeight ? 40 : 56),
                ),
                child: Column(
                  children: [
                    _buildHeader(context, focusState),

                    SizedBox(height: isCompactHeight ? 18 : 26),

                    _buildTargetCard(context, focusState),

                    if (eligibleCircleChallengeCount > 0) ...[
                      SizedBox(height: isCompactHeight ? 12 : 16),
                      _buildCircleContributionBanner(
                        context,
                        eligibleCircleChallengeCount,
                      ),
                    ],

                    SizedBox(height: isCompactHeight ? 18 : 24),

                    _buildSessionType(context, isBreak: isBreak),

                    SizedBox(height: isCompactHeight ? 12 : 18),

                    _buildTimer(
                      context,
                      focusState: focusState,
                      minutes: minutes,
                      seconds: seconds,
                      size: timerSize,
                    ),

                    SizedBox(height: isCompactHeight ? 18 : 26),

                    _buildDurationSection(context, ref, focusState),

                    SizedBox(height: isCompactHeight ? 18 : 26),

                    _buildControls(
                      context,
                      ref,
                      focusState,
                      hasTarget: hasTarget,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // HEADER
  // ===========================================================================

  Widget _buildHeader(BuildContext context, FocusState focusState) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FOCUS',
                style: TextStyle(
                  color: context.life.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                focusState.isBreak ? 'Hora de respirar' : 'Hora de focar',
                style: TextStyle(
                  color: context.life.text,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),

        _buildStatusBadge(context, focusState),
      ],
    );
  }

  Widget _buildStatusBadge(BuildContext context, FocusState focusState) {
    final isActive = focusState.isRunning;

    final Color statusColor;

    if (!isActive) {
      statusColor = context.life.subtle(Colors.white38);
    } else if (focusState.isBreak) {
      statusColor = _green;
    } else {
      statusColor = context.life.accent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: context.life.surface(const Color(0xFF0E1526)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.life.text.withValues(alpha: 0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.55),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            isActive
                ? (focusState.isVerified ? 'VERIFICADO' : 'LOCAL')
                : 'PRONTO',
            style: TextStyle(
              color: isActive
                  ? context.life.text
                  : context.life.subtle(const Color(0xFF9CA3AF)),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TARGET
  // ===========================================================================

  Widget _buildTargetCard(BuildContext context, FocusState focusState) {
    final hasTarget = focusState.activeTargetId != null;
    final isTargetLocked = focusState.targetLocked || focusState.isRunning;

    return GestureDetector(
      onTap: isTargetLocked
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TargetSelectionScreen(),
                ),
              );
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.life.surface(const Color(0xFF0E1526)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasTarget
                ? context.life
                      .originalAccent(const Color(0xFF7C3AED))
                      .withValues(alpha: 0.55)
                : context.life.text.withValues(alpha: 0.07),
          ),
          boxShadow: hasTarget
              ? [
                  BoxShadow(
                    color: context.life
                        .originalAccent(const Color(0xFF7C3AED))
                        .withValues(alpha: 0.10),
                    blurRadius: 24,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: hasTarget
                    ? context.life
                          .originalAccent(const Color(0xFF7C3AED))
                          .withValues(alpha: 0.14)
                    : context.life.text.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                hasTarget
                    ? Icons.track_changes_rounded
                    : Icons.add_task_rounded,
                color: hasTarget
                    ? context.life.accent
                    : context.life.subtle(Colors.white38),
                size: 23,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasTarget ? 'ALVO ATUAL' : 'NENHUM ALVO SELECIONADO',
                    style: TextStyle(
                      color: hasTarget
                          ? context.life.accent
                          : context.life.subtle(const Color(0xFF9CA3AF)),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    focusState.activeTargetTitle ??
                        'Selecione uma tarefa ou matéria',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: hasTarget
                          ? context.life.text
                          : context.life.subtle(Colors.white54),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: context.life.text.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isTargetLocked
                    ? Icons.lock_outline_rounded
                    : Icons.chevron_right_rounded,
                color: context.life.subtle(Colors.white54),
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _eligibleCircleChallengeCount(
    FocusState focusState,
    List<CircleChallengeWindow> challenges,
  ) {
    if (focusState.isBreak ||
        focusState.isRunning ||
        focusState.activeTargetType == null) {
      return 0;
    }

    final durationSeconds = focusState.durationRemaining;

    if (!isVerifiedFocusDuration(durationSeconds)) {
      return 0;
    }

    final acceptedTypes = switch (focusState.activeTargetType!) {
      FocusTargetType.task => <ChallengeType>{ChallengeType.focusMinutes},
      FocusTargetType.subject => <ChallengeType>{
        ChallengeType.focusMinutes,
        ChallengeType.studyMinutes,
      },
    };

    return countEligibleCircleChallenges(
      challenges: challenges,
      acceptedTypes: acceptedTypes,
      sessionDurationSeconds: durationSeconds,
    );
  }

  Widget _buildCircleContributionBanner(
    BuildContext context,
    int challengeCount,
  ) {
    final challengeLabel = challengeCount == 1
        ? '1 desafio ativo'
        : '$challengeCount desafios ativos';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: context.life
            .originalAccent(const Color(0xFF7C3AED))
            .withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.life.accent.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.life.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.groups_rounded,
              color: context.life.accent,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONTRIBUIÇÃO PARA O CÍRCULO',
                  style: TextStyle(
                    color: context.life.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Esta sessão pode contribuir para '
                  '$challengeLabel do seu Círculo.',
                  style: TextStyle(
                    color: context.life.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Após a conclusão verificada, o progresso é '
                  'creditado automaticamente.',
                  style: TextStyle(
                    color: context.life.subtle(const Color(0xFF9CA3AF)),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // ===========================================================================
  // FOCO / PAUSA
  // ===========================================================================

  Widget _buildSessionType(BuildContext context, {required bool isBreak}) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: context.life.surface(const Color(0xFF0E1526)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.life.text.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _sessionBadge(
            context,
            label: 'FOCO',
            active: !isBreak,
            color: context.life.accent,
          ),
          _sessionBadge(
            context,
            label: 'PAUSA',
            active: isBreak,
            color: _green,
          ),
        ],
      ),
    );
  }

  Widget _sessionBadge(
    BuildContext context, {
    required String label,
    required bool active,
    required Color color,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? color : context.life.subtle(Colors.white38),
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // ===========================================================================
  // TIMER
  // ===========================================================================

  Widget _buildTimer(
    BuildContext context, {
    required FocusState focusState,
    required String minutes,
    required String seconds,
    required double size,
  }) {
    final isBreak = focusState.isBreak;

    final progressColor = isBreak ? _green : context.life.accent;

    final progress = _calculateProgress(focusState);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // -------------------------------------------------------------------
          // ANEL DE FUNDO
          // -------------------------------------------------------------------
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              color: context.life.text.withValues(alpha: 0.055),
            ),
          ),

          // -------------------------------------------------------------------
          // PROGRESSO REAL
          // -------------------------------------------------------------------
          SizedBox(
            width: size,
            height: size,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: progress, end: progress),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  color: progressColor,
                );
              },
            ),
          ),

          // -------------------------------------------------------------------
          // GLOW
          // -------------------------------------------------------------------
          Container(
            width: size - 34,
            height: size - 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.life.surface(const Color(0xFF111A2E)),
              boxShadow: [
                BoxShadow(
                  color: progressColor.withValues(alpha: 0.13),
                  blurRadius: 35,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),

          // -------------------------------------------------------------------
          // BORDA INTERNA
          // -------------------------------------------------------------------
          Container(
            width: size - 48,
            height: size - 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: progressColor.withValues(alpha: 0.08)),
            ),
          ),

          // -------------------------------------------------------------------
          // CONTEÚDO
          // -------------------------------------------------------------------
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isBreak ? Icons.self_improvement_rounded : Icons.bolt_rounded,
                color: progressColor,
                size: 22,
              ),

              const SizedBox(height: 8),

              Text(
                '$minutes:$seconds',
                style: TextStyle(
                  color: context.life.text,
                  fontSize: size >= 270 ? 48 : 42,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'monospace',
                  letterSpacing: -2,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                isBreak
                    ? 'PAUSA'
                    : focusState.isRunning
                    ? 'MANTENHA O FOCO'
                    : 'PRONTO PARA COMEÇAR',
                style: TextStyle(
                  color: isBreak ? _green : context.life.subtle(Colors.white54),
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  color: progressColor.withValues(alpha: 0.75),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // PROGRESSO REAL
  // ===========================================================================

  double _calculateProgress(FocusState focusState) {
    if (focusState.isBreak) {
      const breakDuration = 300;

      if (focusState.durationRemaining <= 0) {
        return 1;
      }

      return (1 - (focusState.durationRemaining / breakDuration)).clamp(
        0.0,
        1.0,
      );
    }

    /*
     * O provider mantém internamente:
     *
     * _timerDurationInSeconds
     *
     * Porém esse valor é privado.
     *
     * Como a FocusScreen só recebe FocusState, usamos o valor
     * atual da sessão para estimar o progresso visual.
     *
     * Para o progresso matematicamente perfeito, o ideal seria
     * expor o total no FocusState.
     */

    const presetDurations = [60, 180, 600, 1500, 2700];

    final remaining = focusState.durationRemaining;

    if (remaining <= 0) {
      return 1;
    }

    /*
     * Identifica o preset correspondente ao tempo restante.
     */
    int total = presetDurations.last;

    for (final duration in presetDurations) {
      if (remaining <= duration) {
        total = duration;
        break;
      }
    }

    return (1 - (remaining / total)).clamp(0.0, 1.0);
  }

  // ===========================================================================
  // DURAÇÃO
  // ===========================================================================

  Widget _buildDurationSection(
    BuildContext context,
    WidgetRef ref,
    FocusState focusState,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.life.surface(const Color(0xFF0E1526)),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.life.text.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'DURAÇÃO DA SESSÃO',
                  style: TextStyle(
                    color: context.life.subtle(Colors.white70),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              if (focusState.isRunning)
                Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 13,
                      color: context.life.subtle(Colors.white30),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'BLOQUEADO',
                      style: TextStyle(
                        color: context.life.subtle(Colors.white30),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
            ],
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: _buildDurationChip(
                  context,
                  ref,
                  focusState,
                  label: '1m',
                  minutes: 1,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _buildDurationChip(
                  context,
                  ref,
                  focusState,
                  label: '3m',
                  minutes: 3,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _buildDurationChip(
                  context,
                  ref,
                  focusState,
                  label: '10m',
                  minutes: 10,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _buildDurationChip(
                  context,
                  ref,
                  focusState,
                  label: '25m',
                  minutes: 25,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _buildDurationChip(
                  context,
                  ref,
                  focusState,
                  label: '45m',
                  minutes: 45,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDurationChip(
    BuildContext context,
    WidgetRef ref,
    FocusState focusState, {
    required String label,
    required int minutes,
  }) {
    final currentMinutes = focusState.durationRemaining ~/ 60;

    final isSelected = currentMinutes == minutes && !focusState.isBreak;

    final isLocked = focusState.isRunning;

    return GestureDetector(
      onTap: isLocked
          ? null
          : () {
              ref.read(focusProvider.notifier).setCustomDuration(minutes);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? context.life
                    .originalAccent(const Color(0xFF7C3AED))
                    .withValues(alpha: 0.20)
              : context.life.text.withValues(alpha: 0.035),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? context.life.accent.withValues(alpha: 0.75)
                : context.life.text.withValues(alpha: 0.055),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isLocked
                ? context.life.text.withValues(alpha: .24)
                : isSelected
                ? context.life.text
                : context.life.subtle(Colors.white60),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // CONTROLES
  // ===========================================================================

  Widget _buildControls(
    BuildContext context,
    WidgetRef ref,
    FocusState focusState, {
    required bool hasTarget,
  }) {
    final canPlay = hasTarget || focusState.isBreak;
    final local =
        ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst;
    final notifier = ref.read(focusProvider.notifier);
    final started = notifier.hasStartedLocalSession;
    final controlLabel = focusState.saveFailed
        ? 'Tentar salvar novamente'
        : !canPlay
        ? 'Selecione um alvo para começar'
        : focusState.isRunning
        ? 'Pausar sessão'
        : local && started
        ? 'Retomar sessão'
        : 'Iniciar sessão';

    return Column(
      children: [
        Semantics(
          label: controlLabel,
          button: true,
          child: GestureDetector(
            onTap: canPlay
                ? () {
                    final notifier = ref.read(focusProvider.notifier);

                    if (focusState.isRunning) {
                      notifier.pauseTimer();
                    } else {
                      notifier.startTimer();
                    }
                  }
                : () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: context.life.text,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Selecione uma tarefa ou matéria primeiro.',
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: context.life.surface(
                          const Color(0xFF111A2E),
                        ),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: canPlay
                    ? context.life.accent
                    : context.life.text.withValues(alpha: 0.06),
                boxShadow: canPlay
                    ? [
                        BoxShadow(
                          color: context.life.accent.withValues(alpha: 0.28),
                          blurRadius: 28,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                focusState.isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: canPlay
                    ? context.life.text
                    : context.life.text.withValues(alpha: .24),
                size: 38,
              ),
            ),
          ),
        ),
        const SizedBox(height: 13),

        ExcludeSemantics(
          child: Text(
            controlLabel.toUpperCase(),
            style: TextStyle(
              color: hasTarget
                  ? context.life.subtle(Colors.white54)
                  : context.life.subtle(Colors.white30),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ),

        if (focusState.saveFailed)
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Não foi possível salvar a sessão. Tente novamente ou redefina.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.life.subtle(Colors.white70)),
            ),
          ),
        const SizedBox(height: 12),

        TextButton.icon(
          onPressed: () {
            ref.read(focusProvider.notifier).resetTimer();
          },
          style: TextButton.styleFrom(
            foregroundColor: context.life.subtle(Colors.white54),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          icon: const Icon(Icons.restart_alt_rounded, size: 18),
          label: const Text(
            'Redefinir sessão',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        if (local) ...[
          if (started)
            TextButton(
              onPressed: () async {
                final cancel = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Cancelar a sessão atual?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Continuar sessão'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Cancelar sessão'),
                      ),
                    ],
                  ),
                );
                if (context.mounted && cancel == true)
                  notifier.cancelLocalSession();
              },
              child: const Text('Cancelar sessão'),
            ),
          TextButton(
            onPressed: () {
              final history = ref
                  .read(focusRepositoryProvider)
                  .watchLocalHistory();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _FocusHistory(history: history),
                ),
              );
            },
            child: const Text('Histórico de Foco'),
          ),
        ],
      ],
    );
  }
}

class _FocusHistory extends StatelessWidget {
  const _FocusHistory({required this.history});
  final Stream<List<LocalFocusRecord>> history;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Histórico de Foco')),
    body: StreamBuilder<List<LocalFocusRecord>>(
      stream: history,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return const Center(child: Text('Histórico indisponível.'));
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final records = snapshot.requireData;
        if (records.isEmpty)
          return const Center(child: Text('Nenhuma sessão concluída.'));
        final format = DateFormat('dd/MM/yyyy HH:mm');
        return ListView.builder(
          itemCount: records.length,
          itemBuilder: (context, index) {
            final entry = records[index];
            final log = entry.log;
            final fallback = log.targetType == 'TASK' ? 'Tarefa' : 'Disciplina';
            return ListTile(
              title: Text(entry.title ?? fallback),
              subtitle: Text(
                format.format(
                  DateTime.fromMillisecondsSinceEpoch(log.timestamp),
                ),
              ),
              trailing: Text(
                Duration(
                  seconds: log.durationSeconds,
                ).toString().split('.').first,
              ),
            );
          },
        );
      },
    ),
  );
}
