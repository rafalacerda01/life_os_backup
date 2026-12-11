import 'dart:async';

import 'package:flutter/material.dart';
import '../commercial/checkout.dart';
import '../commercial/receipt.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';

const _background = Color(0xFF070B14);
const _surface = Color(0xFF11182E);
const _primary = Color(0xFFB026FF);
const _light = Color(0xFFE6C6FF);
const _outline = Color(0xFF49365F);

enum _Term { annual, monthly }

class LocalPremiumScreen extends StatefulWidget {
  const LocalPremiumScreen({
    this.plan = PlanLimits.free,
    this.checkout,
    super.key,
  });

  final PlanLimits plan;
  final CommercialCheckout? checkout;
  static const monthlyCents = 1990;
  static const annualCents = 17990;
  static final _currency = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
  );

  static String _money(int cents) => _currency.format(cents / 100);

  @override
  State<LocalPremiumScreen> createState() => _LocalPremiumScreenState();
}

class _LocalPremiumScreenState extends State<LocalPremiumScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _lightSweep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  );
  _Term _selected = _Term.annual;
  bool _allowMotion = false;
  bool _foreground = true;
  bool _validatingReceipt = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.checkout?.addListener(_commercialChanged);
    if (widget.checkout case final checkout?) unawaited(checkout.catalog());
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _allowMotion =
        TickerMode.of(context) &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context);
    _updateMotion();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _updateMotion();
  }

  void _updateMotion() {
    if (_allowMotion && _foreground) {
      if (!_lightSweep.isAnimating) _lightSweep.repeat();
    } else {
      _lightSweep.stop();
    }
  }

  @override
  void dispose() {
    widget.checkout?.removeListener(_commercialChanged);
    WidgetsBinding.instance.removeObserver(this);
    _lightSweep.dispose();
    super.dispose();
  }

  void _commercialChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _validateReceipt(CommercialCheckout checkout) async {
    setState(() => _validatingReceipt = true);
    await checkout.resume();
    if (!mounted) return;
    setState(() => _validatingReceipt = false);
    if (checkout.authority.needsValidationAfterReboot) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível validar agora. Tente novamente em instantes.',
          ),
        ),
      );
    }
  }

  Widget _revalidationTile(CommercialCheckout checkout) {
    return Card(
      color: _surface,
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.lock_outline, color: _light),
            title: Text('Validação Premium necessária'),
            subtitle: Text(
              'Após a reinicialização do dispositivo, precisamos confirmar a validade do seu Premium. '
              'Seus registros estão preservados. Conecte-se à internet para validar novamente sua assinatura.',
            ),
          ),
          ListTile(
            title: Text(
              _validatingReceipt
                  ? 'Validando assinatura'
                  : 'Validar assinatura',
            ),
            onTap: _validatingReceipt
                ? null
                : () => unawaited(_validateReceipt(checkout)),
          ),
          ListTile(
            title: const Text('Continuar usando o Life OS'),
            onTap: () => unawaited(Navigator.maybePop(context)),
          ),
        ],
      ),
    );
  }

  Widget _checkoutTile() {
    final checkout = widget.checkout;
    final selected = _selected == _Term.monthly
        ? CommercialPlan.monthly
        : CommercialPlan.annual;
    if (checkout != null) {
      final price = checkout.price(selected);
      final busy = switch (checkout.state) {
        CheckoutState.loading ||
        CheckoutState.validating ||
        CheckoutState.pending => true,
        _ => false,
      };
      final status = switch (checkout.state) {
        CheckoutState.loading => 'Consultando a Google Play',
        CheckoutState.pending => 'Compra pendente',
        CheckoutState.validating => 'Validando a compra',
        CheckoutState.canceled => 'Compra cancelada',
        CheckoutState.unavailable => 'Contratação indisponível',
        CheckoutState.rejected => 'Compra ainda sem autorização',
        CheckoutState.installationLimit => 'Limite de instalações atingido',
        CheckoutState.premium => 'Premium ativo',
        _ => price != null ? 'Contratar por $price' : 'Oferta indisponível',
      };
      return Column(
        children: [
          ListTile(
            tileColor: _surface,
            leading: const Icon(Icons.lock_outline, color: _light),
            title: Text(status),
            onTap: busy || price == null || checkout.authority.plan != null
                ? null
                : () => unawaited(checkout.purchase(selected)),
          ),
          ListTile(
            tileColor: _surface,
            title: const Text('Restaurar compra'),
            onTap: busy ? null : () => unawaited(checkout.restore()),
          ),
        ],
      );
    }
    return const ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      tileColor: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      leading: Icon(Icons.lock_outline, color: _light),
      title: Text('Contratação indisponível'),
      subtitle: Text(
        'A compra será disponibilizada após a integração comercial oficial.',
      ),
    );
  }

  static String _quota(QuotaLimit limit) => limit.mode == QuotaMode.unlimited
      ? 'Sem limite'
      : limit.maximum.toString();

  @override
  Widget build(BuildContext context) {
    final inherited = Theme.of(context);
    const monthly = LocalPremiumScreen.monthlyCents;
    const annual = LocalPremiumScreen.annualCents;
    const twelveMonths = monthly * 12;
    const savings = twelveMonths - annual;
    final money = LocalPremiumScreen._money;
    final checkout = widget.checkout;
    final needsValidation =
        checkout?.authority.needsValidationAfterReboot ?? false;
    final monthlyPrice = checkout == null
        ? money(monthly)
        : checkout.price(CommercialPlan.monthly) ?? 'Oferta indisponível';
    final annualPrice = checkout == null
        ? money(annual)
        : checkout.price(CommercialPlan.annual) ?? 'Oferta indisponível';
    final showApprovedComparison =
        checkout == null || checkout.matchesBrlComparison(monthly, annual);
    final percentage = NumberFormat.decimalPatternDigits(
      locale: 'pt_BR',
      decimalDigits: 1,
    ).format(savings * 100 / twelveMonths);
    const free = PlanLimits.free;
    const premium = PlanLimits.premium;
    final rows = <(String, String, String)>[
      for (final (name, ordinary, upgraded) in [
        ('Tarefas ativas', free.tasks, premium.tasks),
        ('Hábitos', free.habits, premium.habits),
        ('Metas', free.goals, premium.goals),
        ('Disciplinas', free.subjects, premium.subjects),
        ('Medicamentos', free.medications, premium.medications),
        (
          'Transações financeiras ativas',
          free.transactions,
          premium.transactions,
        ),
        ('Listas de Mercado', free.marketLists, premium.marketLists),
        ('Itens por lista', free.marketListItems, premium.marketListItems),
      ])
        (name, _quota(ordinary), _quota(upgraded)),
      for (final label in [
        'Histórico detalhado de compras',
        'Gráficos mensais de compras',
      ])
        (
          label,
          free.marketInsights ? 'Sim' : 'Não',
          premium.marketInsights ? 'Sim' : 'Não',
        ),
      ('Análises', 'Básicas', 'Básicas'),
      ('Foco', 'Ilimitado', 'Ilimitado'),
      ('Check-in', 'Ilimitado', 'Ilimitado'),
      for (final label in [
        'Criptografia e segurança',
        'Funcionamento offline',
        'Navegação personalizada',
      ])
        (label, 'Sim', 'Sim'),
    ];
    return Theme(
      data: localAppTheme(
        background: _background,
        surface: _surface,
        accent: _primary,
        readableAccent: _light,
        fontFamily: inherited.textTheme.bodyMedium?.fontFamily,
      ),
      child: Builder(
        builder: (context) {
          final text = Theme.of(context).textTheme;
          return Scaffold(
            appBar: AppBar(title: const Text('Life OS Premium')),
            body: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 670),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    children: [
                      _AuroraHeader(
                        isPremium: checkout == null
                            ? widget.plan.marketInsights
                            : checkout.authority.plan != null,
                      ),
                      const SizedBox(height: 18),
                      if (needsValidation)
                        _revalidationTile(checkout!)
                      else ...[
                        _Offer(
                          annual: true,
                          title: 'Premium anual',
                          price: annualPrice,
                          interval: 'por ano',
                          selected: _selected == _Term.annual,
                          sweep: _allowMotion ? _lightSweep : null,
                          onSelect: () =>
                              setState(() => _selected = _Term.annual),
                          details: [
                            const Text('Cobrança anual integral.'),
                            if (showApprovedComparison) ...[
                              Text(
                                'Equivalente a ${money((annual + 6) ~/ 12)} por mês.',
                              ),
                              const SizedBox(height: 12),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF271846),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Economize ${money(savings)}',
                                        style: text.titleLarge?.copyWith(
                                          color: _light,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        '$percentage% de economia',
                                        style: const TextStyle(color: _light),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        'Doze mensalidades de ${money(monthly)} totalizam ${money(twelveMonths)}.',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        _Offer(
                          annual: false,
                          title: 'Premium mensal',
                          price: monthlyPrice,
                          interval: 'por mês',
                          selected: _selected == _Term.monthly,
                          sweep: _allowMotion ? _lightSweep : null,
                          onSelect: () =>
                              setState(() => _selected = _Term.monthly),
                        ),
                        const SizedBox(height: 14),
                        _checkoutTile(),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'O que você ganha com Premium',
                        style: text.titleLarge,
                      ),
                      const SizedBox(height: 9),
                      const _Benefit(
                        icon: Icons.done_all,
                        text: 'Tarefas e transações ativas ilimitadas',
                      ),
                      _Benefit(
                        icon: Icons.auto_graph_outlined,
                        text:
                            'Até ${premium.habits.maximum} hábitos, metas, disciplinas e medicamentos por categoria',
                      ),
                      _Benefit(
                        icon: Icons.shopping_basket_outlined,
                        text:
                            'Até ${premium.marketLists.maximum} listas, com ${premium.marketListItems.maximum} itens por lista',
                      ),
                      const _Benefit(
                        icon: Icons.bar_chart_rounded,
                        text:
                            'Histórico detalhado e gráficos mensais de compras',
                      ),
                      const SizedBox(height: 12),
                      Card(
                        color: _surface,
                        child: ExpansionTile(
                          title: const Text('Comparar Free e Premium'),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            14,
                            0,
                            14,
                            10,
                          ),
                          children: [
                            for (final (index, row) in rows.indexed) ...[
                              if (index > 0) const Divider(height: 14),
                              _ComparisonRow(row: row),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Se o acesso Premium terminar, seus registros ficam no dispositivo. As listas e os itens excedentes são preservados.',
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AuroraHeader extends StatelessWidget {
  const _AuroraHeader({required this.isPremium});
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          center: Alignment(1, -1),
          radius: 1.6,
          colors: [Color(0xFF321953), Color(0xFF11182E), _background],
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: _outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/branding/life_os_mark.png',
                  width: 38,
                  height: 38,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Aurora Edition',
                    style: TextStyle(color: _light),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Premium',
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text('Sua vida. Mais possibilidades.'),
            const SizedBox(height: 12),
            Text(
              isPremium ? 'Plano atual: Premium' : 'Plano atual: Free',
              style: text.titleSmall?.copyWith(color: _light),
            ),
          ],
        ),
      ),
    );
  }
}

class _Offer extends StatelessWidget {
  const _Offer({
    required this.annual,
    required this.title,
    required this.price,
    required this.interval,
    required this.selected,
    required this.sweep,
    required this.onSelect,
    this.details = const [],
  });

  final bool annual;
  final String title;
  final String price;
  final String interval;
  final bool selected;
  final Animation<double>? sweep;
  final VoidCallback onSelect;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) {
    const corners = BorderRadius.all(Radius.circular(21));
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: corners,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: annual
                  ? const [
                      Color(0xFF281942),
                      Color(0xFF151832),
                      Color(0xFF17122C),
                    ]
                  : const [_surface, Color(0xFF141323)],
            ),
            borderRadius: corners,
            border: Border.all(
              color: selected ? const Color(0xFFC682FF) : _outline,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: InkWell(
            onTap: onSelect,
            borderRadius: corners,
            child: CustomPaint(
              foregroundPainter: sweep == null
                  ? null
                  : _CardReflection(sweep!, annual),
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          annual
                              ? Icons.auto_awesome_outlined
                              : Icons.calendar_view_month_outlined,
                          color: _light,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(title, style: theme.textTheme.titleLarge),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: _light,
                        ),
                      ],
                    ),
                    if (annual) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Melhor custo-benefício anual',
                        style: TextStyle(color: _light),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      price,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: annual ? _light : Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(interval, style: theme.textTheme.titleSmall),
                    if (details.isNotEmpty) const SizedBox(height: 8),
                    ...details,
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

class _CardReflection extends CustomPainter {
  _CardReflection(this.progress, this.annual) : super(repaint: progress);

  final Animation<double> progress;
  final bool annual;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = (progress.value + (annual ? 0 : .34)) % 1;
    if (phase > .66) return;
    final center = size.width * (phase / .66 * 1.7 - .35);
    final width = size.width * .36;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Color(annual ? 0x1AECBDFF : 0x10ECBDFF),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(center - width, 0, width * 2, size.height));
    canvas.drawRRect(
      const BorderRadius.all(Radius.circular(21)).toRRect(Offset.zero & size),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CardReflection old) =>
      old.annual != annual || old.progress != progress;
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: _light),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({required this.row});
  final (String, String, String) row;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(row.$1, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 4),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text('Free · ${row.$2}')),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Premium · ${row.$3}',
              style: const TextStyle(color: _light),
            ),
          ),
        ],
      ),
    ],
  );
}
