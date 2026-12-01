import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';

class LocalPremiumScreen extends StatelessWidget {
  const LocalPremiumScreen({this.plan = PlanLimits.free, super.key});

  final PlanLimits plan;
  static const monthlyCents = 1990;
  static const annualCents = 17990;
  static final _currency = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
  );

  static String _money(int cents) => _currency.format(cents / 100);
  static String _quota(QuotaLimit limit) => limit.mode == QuotaMode.unlimited
      ? 'Sem limite'
      : limit.maximum.toString();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    const annualAtMonthlyPrice = monthlyCents * 12;
    const savings = annualAtMonthlyPrice - annualCents;
    final percent = NumberFormat.decimalPatternDigits(
      locale: 'pt_BR',
      decimalDigits: 1,
    ).format(savings * 100 / annualAtMonthlyPrice);
    final rows = <(String, String, String)>[
      for (final (label, free, premium) in [
        ('Tarefas ativas', PlanLimits.free.tasks, PlanLimits.premium.tasks),
        ('Hábitos', PlanLimits.free.habits, PlanLimits.premium.habits),
        ('Metas', PlanLimits.free.goals, PlanLimits.premium.goals),
        ('Disciplinas', PlanLimits.free.subjects, PlanLimits.premium.subjects),
        (
          'Medicamentos',
          PlanLimits.free.medications,
          PlanLimits.premium.medications,
        ),
        (
          'Transações financeiras ativas',
          PlanLimits.free.transactions,
          PlanLimits.premium.transactions,
        ),
        (
          'Listas de Mercado',
          PlanLimits.free.marketLists,
          PlanLimits.premium.marketLists,
        ),
        (
          'Itens por lista',
          PlanLimits.free.marketListItems,
          PlanLimits.premium.marketListItems,
        ),
      ])
        (label, _quota(free), _quota(premium)),
      for (final label in [
        'Histórico detalhado de compras',
        'Gráficos mensais de compras',
      ])
        (
          label,
          PlanLimits.free.marketInsights ? 'Sim' : 'Não',
          PlanLimits.premium.marketInsights ? 'Sim' : 'Não',
        ),
      (
        'Análises',
        'Básicas',
        PlanLimits.premium.analyticsAdvanced
            ? 'Básicas disponíveis. Avançadas ainda indisponíveis.'
            : 'Básicas',
      ),
      ('Foco', 'Ilimitado', 'Ilimitado'),
      ('Check-in', 'Ilimitado', 'Ilimitado'),
      for (final label in [
        'Criptografia e segurança',
        'Funcionamento offline',
        'Navegação personalizada',
      ])
        (label, 'Sim', 'Sim'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Life OS Premium')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            LifePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LifeIcon(Icons.workspace_premium_outlined),
                  const SizedBox(height: 14),
                  Text(
                    'Mais possibilidades. A mesma privacidade.',
                    style: text.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plan.marketInsights
                        ? 'Plano atual: Premium'
                        : 'Plano atual: Free',
                    style: text.titleMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final monthly = _PriceCard(
                  name: 'Mensal',
                  price: '${_money(monthlyCents)} por mês',
                  icon: Icons.calendar_view_month_outlined,
                );
                final annual = _PriceCard(
                  name: 'Anual',
                  price: '${_money(annualCents)} por ano',
                  icon: Icons.event_available_outlined,
                  detail:
                      '${_money((annualCents / 12).round())} por mês em média, com cobrança anual integral.',
                  saving:
                      'Economize ${_money(savings)} ($percent%) em relação a doze mensalidades que somam ${_money(annualAtMonthlyPrice)}.',
                );
                return constraints.maxWidth >=
                        600 * MediaQuery.textScalerOf(context).scale(14) / 14
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: monthly),
                          const SizedBox(width: 12),
                          Expanded(child: annual),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [monthly, const SizedBox(height: 10), annual],
                      );
              },
            ),
            const SizedBox(height: 14),
            LifePanel(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LifeIcon(Icons.lock_outline),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Contratação indisponível no momento.',
                      style: text.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const LifeSectionTitle('Comparar Free e Premium'),
            const SizedBox(height: 8),
            LifePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, row) in rows.indexed) ...[
                    if (index > 0) const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.$1, style: text.titleSmall),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: Text('Free · ${row.$2}')),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Premium · ${row.$3}',
                                  style: TextStyle(color: colors.secondary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            const LifePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LifeSectionTitle('Se o acesso Premium terminar'),
                  SizedBox(height: 8),
                  Text(
                    'Seus dados ficam no dispositivo. Você pode escolher quais listas de Mercado continuarão disponíveis para edição dentro do limite Free.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({
    required this.name,
    required this.price,
    required this.icon,
    this.detail,
    this.saving,
  });
  final String name;
  final String price;
  final IconData icon;
  final String? detail;
  final String? saving;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LifePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LifeIcon(icon),
              const SizedBox(width: 10),
              Expanded(child: LifeSectionTitle(name)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            price,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: saving == null ? null : theme.colorScheme.secondary,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (detail case final detail?) ...[
            const SizedBox(height: 5),
            Text(detail),
          ],
          if (saving case final saving?) ...[
            const SizedBox(height: 7),
            Text(saving),
          ],
        ],
      ),
    );
  }
}
