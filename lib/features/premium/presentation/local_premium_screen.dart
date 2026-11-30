import 'package:flutter/material.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';

/// Local product information. There is no purchasing or entitlement action.
class LocalPremiumScreen extends StatelessWidget {
  const LocalPremiumScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Planos Free e Premium')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        LifePanel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: LifeIcon(Icons.workspace_premium_outlined),
            title: Text('Plano atual: Free'),
            subtitle: Text(
              'A contratação e a restauração de compras estão indisponíveis nesta versão.',
            ),
          ),
        ),
        SizedBox(height: 16),
        _PlanCard(title: 'Free', limits: PlanLimits.free),
        SizedBox(height: 12),
        _PlanCard(title: 'Premium', limits: PlanLimits.premium),
        SizedBox(height: 12),
        ListTile(
          title: Text('Nos dois planos'),
          subtitle: Text(
            'Foco e Check-in sem limite de uso. Criptografia, funcionamento offline e proteção com a credencial do Android.',
          ),
        ),
        ListTile(
          title: Text('Se o acesso Premium terminar'),
          subtitle: Text(
            'Os dados permanecem no dispositivo. Você pode escolher quais listas continuam disponíveis para edição dentro do limite Free.',
          ),
        ),
      ],
    ),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.title, required this.limits});

  final String title;
  final PlanLimits limits;

  String _quota(QuotaLimit limit) =>
      limit.mode == QuotaMode.unlimited ? 'Sem limite' : '${limit.maximum}';

  @override
  Widget build(BuildContext context) => LifePanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final row in [
          ('Tarefas ativas', limits.tasks),
          ('Hábitos', limits.habits),
          ('Metas', limits.goals),
          ('Disciplinas', limits.subjects),
          ('Medicamentos', limits.medications),
          ('Transações financeiras ativas', limits.transactions),
          ('Listas de Mercado', limits.marketLists),
          ('Itens por lista', limits.marketListItems),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text(row.$1)),
                const SizedBox(width: 8),
                Text(
                  _quota(row.$2),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Text(
          limits.marketInsights
              ? 'Histórico completo de compras, gráficos mensais, comparativos e estatísticas do Mercado.'
              : 'Histórico detalhado e gráficos mensais do Mercado reservados ao Premium.',
        ),
        const SizedBox(height: 8),
        Text(
          limits.analyticsAdvanced
              ? 'Análises avançadas previstas para o Premium. Ainda indisponíveis nesta versão.'
              : 'Análises básicas.',
        ),
      ],
    ),
  );
}
