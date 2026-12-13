import 'package:life_os/core/theme/life_theme.dart';
import 'package:flutter/material.dart';
import 'package:life_os/core/services/local_system_handoff.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/features/finance/presentation/providers/finance_provider.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/market/data/market_product_catalog.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';
import 'package:life_os/features/premium/presentation/local_premium_screen.dart';

final _marketRepository = Provider.autoDispose<MarketRepository>((ref) {
  return MarketRepository(ref.watch(databaseProvider));
});
final _marketLists = StreamProvider.autoDispose<MarketCatalog>((ref) {
  return ref.watch(_marketRepository).watchCatalog();
});
final _marketList = StreamProvider.autoDispose.family<List<MarketItem>, int>((
  ref,
  listId,
) {
  return ref.watch(_marketRepository).watchList(listId: listId);
});

final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
String _formatCents(int cents) => _currency.format(cents / 100);

int? _parseCents(String? value) {
  final input = value?.trim() ?? '';
  if (!RegExp(r'^[0-9]{1,10}([,.][0-9]{1,2})?$').hasMatch(input)) return null;
  final parts = input.replaceAll(',', '.').split('.');
  final cents =
      int.parse(parts.first) * 100 +
      (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
  return cents <= MarketRepository.maxTotalCents ? cents : null;
}

final _marketHistory = StreamProvider.autoDispose<List<MarketReceipt>>((ref) {
  return ref.watch(_marketRepository).watchHistory();
}, name: 'marketHistory');

final _marketMonthly = StreamProvider.autoDispose
    .family<MarketMonthlyReport, int>(
      (ref, months) => ref
          .watch(_marketRepository)
          .watchMonthlyReport(DateTime.now(), months),
      name: 'marketMonthlyReport',
    );

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  int _activeTab = 0;
  bool _busy = false;
  int? _listId;
  int _months = 6;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this)..addListener(_selectTab);
  }

  void _selectTab() {
    if (_activeTab != _tabs.index) setState(() => _activeTab = _tabs.index);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _editList(MarketCatalog catalog, [MarketList? list]) async {
    if (list == null &&
        catalog.lists.length >= catalog.limits.marketLists.maximum!) {
      if (!catalog.limits.marketInsights) {
        await _offerPremium(
          'O plano Free permite até ${PlanLimits.free.marketLists.maximum} listas. O Premium permite até ${PlanLimits.premium.marketLists.maximum}.',
        );
      } else {
        _message(
          'O limite de ${catalog.limits.marketLists.maximum} listas foi atingido.',
        );
      }
      return;
    }
    var name = list?.name ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(list == null ? 'Nova lista' : 'Editar lista'),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          maxLength: 120,
          decoration: const InputDecoration(labelText: 'Nome da lista'),
          onChanged: (value) => name = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, name),
            child: Text(list == null ? 'Criar lista' : 'Salvar lista'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    await _save((repository) async {
      if (list != null) {
        await repository.renameList(list.id, result);
        return;
      }
      final id = await repository.createList(result);
      if (mounted) setState(() => _listId = id);
    });
  }

  Future<void> _deleteList(MarketList list) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir lista de compras?'),
        content: const Text(
          'Os itens em andamento serão excluídos. Compras já concluídas e seus lançamentos serão preservados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir lista'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true)
      await _save((repository) => repository.deleteList(list.id));
  }

  Future<void> _chooseLists(MarketCatalog catalog) async {
    final selected = catalog.usableIds.toSet();
    final maximum = catalog.limits.marketLists.maximum!;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text('Listas utilizáveis ${selected.length}/$maximum'),
          content: SizedBox(
            width: double.maxFinite,
            height: 360,
            child: ListView.builder(
              itemCount: catalog.lists.length,
              itemBuilder: (context, index) {
                final list = catalog.lists[index];
                final checked = selected.contains(list.id);
                return CheckboxListTile(
                  value: checked,
                  title: Text(list.name),
                  onChanged: !checked && selected.length >= maximum
                      ? null
                      : (value) {
                          update(() {
                            if (value == true) {
                              selected.add(list.id);
                            } else {
                              selected.remove(list.id);
                            }
                          });
                        },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Salvar seleção'),
            ),
          ],
        ),
      ),
    );
    if (mounted && accepted == true)
      await _save((repository) => repository.chooseUsableLists(selected));
  }

  Future<void> _offerPremium(String feature) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Mercado Premium'),
      content: Text(
        '$feature O Premium inclui histórico detalhado e gráficos mensais. A assinatura ainda está indisponível neste aplicativo.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Fechar'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LocalPremiumScreen(
                  plan: ref.read(databaseProvider).localPlan,
                ),
              ),
            );
          },
          child: const Text('Ver planos'),
        ),
      ],
    ),
  );

  Future<void> _share(int listId) async {
    try {
      final list = await ref.read(_marketRepository).prepareShare(listId);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final text = [
        list.name,
        for (final item in list.items)
          '${item.checked ? '[x]' : '[ ]'} ${item.quantity} × ${item.name}'
              '${item.totalCents == null ? '' : ' — ${_formatCents(item.totalCents!)}'}',
      ].join('\n');
      await LocalSystemHandoff.run(
        () => const MethodChannel(
          'lifeos.official_local_candidate',
        ).invokeMethod<void>('shareMarketList', text),
      );
    } on MissingPluginException {
      if (mounted) _message('Compartilhamento indisponível neste dispositivo.');
    } catch (_) {
      if (mounted) _message('Não foi possível abrir o compartilhamento.');
    }
  }

  void _reorder(int listId, List<MarketItem> items, int from, int to) {
    if (_busy || from == to) return;
    final ids = items.map((item) => item.id).toList();
    final moved = ids.removeAt(from);
    ids.insert(to, moved);
    _save((repository) => repository.reorder(listId, ids));
  }

  Future<bool> _save(Future<void> Function(MarketRepository) action) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await action(ref.read(_marketRepository));
      return true;
    } on PlanQuotaExceeded catch (error) {
      if (mounted) {
        final plan = ref.read(databaseProvider).localPlan;
        switch (error.resource) {
          case QuotaResource.transactions:
            _message(
              'Limite de Finanças atingido. Você pode salvar a compra sem lançar a despesa.',
            );
          case QuotaResource.marketLists when !plan.marketInsights:
            await _offerPremium(
              'A capacidade de listas do plano Free foi atingida.',
            );
          case QuotaResource.marketLists:
            _message('A capacidade de listas do plano foi atingida.');
          case QuotaResource.marketListItems:
            _message(_itemLimitMessage(plan));
          default:
            _message('A capacidade de itens do plano foi atingida.');
        }
      }
      return false;
    } on MarketDuplicateItem {
      rethrow;
    } on MarketListRestricted {
      if (mounted)
        _message(
          'A lista está em modo somente leitura. Revise as listas utilizáveis.',
        );
      return false;
    } on ArgumentError catch (error) {
      if (mounted) _message(error.message as String);
      return false;
    } catch (_) {
      if (mounted) _message('Não foi possível salvar a alteração.');
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _itemLimitMessage(PlanLimits plan) {
    final name = plan.marketInsights ? 'Premium' : 'Free';
    return 'Você atingiu o limite de ${plan.marketListItems.maximum} itens desta lista no plano $name.';
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _edit(int listId, [MarketItem? item]) async {
    final result = await showDialog<({String name, int quantity, int? price})>(
      context: context,
      builder: (context) => _ItemDialog(item: item),
    );
    if (!mounted || result == null || ModalRoute.of(context)?.isCurrent != true)
      return;
    if (item != null) {
      await _save(
        (repository) => repository.editItem(
          item.id,
          name: result.name,
          quantity: result.quantity,
          unitPriceCents: result.price,
        ),
      );
      return;
    }

    Future<bool> add({required bool allowDuplicate}) => _save(
      (repository) => repository.addItem(
        listId: listId,
        name: result.name,
        quantity: result.quantity,
        unitPriceCents: result.price,
        allowDuplicate: allowDuplicate,
      ),
    );
    try {
      await add(allowDuplicate: false);
    } on MarketDuplicateItem {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: const Text('Produto já na lista'),
          content: Text(
            'Já existe um item chamado ${result.name}. Deseja adicionar uma linha separada?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Adicionar outra linha'),
            ),
          ],
        ),
      );
      if (mounted &&
          confirmed == true &&
          ModalRoute.of(context)?.isCurrent == true) {
        await add(allowDuplicate: true);
      }
    }
  }

  Future<void> _checkout(int listId, List<MarketItem> items) async {
    final selected = items.where((item) => item.checked).toList();
    final priced = selected.every((item) => item.unitPriceCents != null);
    final estimated = selected.fold(
      0,
      (total, item) => total + (item.totalCents ?? 0),
    );
    final result = await showDialog<({int cents, bool finance})>(
      context: context,
      builder: (context) =>
          _CheckoutDialog(estimated: priced ? estimated : null),
    );
    if (!mounted || result == null) return;
    final saved = await _save((repository) async {
      await repository.checkout(
        totalCents: result.cents,
        recordExpense: result.finance,
        listId: listId,
        expectedItems: selected,
      );
    });
    if (mounted && saved) _message('Compra concluída.');
  }

  @override
  Widget build(BuildContext context) {
    final premium = ref.watch(databaseProvider).localPlan.marketInsights;
    final scrollTabs =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(14) > 17.5;
    final views = TabBarView(
      controller: _tabs,
      children: [
        if (_activeTab == 0) _activeList() else const SizedBox.shrink(),
        if (_activeTab == 1)
          _activeHistory(premium)
        else
          const SizedBox.shrink(),
        if (_activeTab == 2) _activeChart(premium) else const SizedBox.shrink(),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mercado'),
        bottom: TabBar(
          isScrollable: scrollTabs,
          tabAlignment: scrollTabs ? TabAlignment.start : TabAlignment.fill,
          indicatorColor: context.life.accent,
          labelColor: Theme.of(context).colorScheme.secondary,
          controller: _tabs,
          tabs: [
            const Tab(text: 'Lista'),
            Tab(
              text: 'Histórico',
              icon: premium ? null : const Icon(Icons.lock_outline, size: 16),
            ),
            Tab(
              text: 'Gráficos',
              icon: premium ? null : const Icon(Icons.lock_outline, size: 16),
            ),
          ],
        ),
      ),
      body: views,
    );
  }

  Widget _activeList() => ref
      .watch(_marketLists)
      .when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _retry(
          'Não foi possível abrir suas listas.',
          () => ref.invalidate(_marketLists),
        ),
        data: (catalog) {
          final list =
              catalog.lists.where((entry) => entry.id == _listId).firstOrNull ??
              catalog.lists.firstOrNull;
          if (list == null) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: LifePanel(
                    child: Column(
                      children: [
                        const LifeIcon(Icons.shopping_basket_outlined),
                        const SizedBox(height: 16),
                        const LifeSectionTitle('Suas compras em um só lugar'),
                        const SizedBox(height: 8),
                        const Text(
                          'Crie uma lista para organizar os itens, marcar o que já pegou e acompanhar o total.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _busy ? null : () => _editList(catalog),
                          icon: const Icon(Icons.add),
                          label: const Text('Criar minha primeira lista'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return ref
              .watch(_marketList(list.id))
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => _retry(
                  'Não foi possível abrir a lista.',
                  () => ref.invalidate(_marketList(list.id)),
                ),
                data: (items) => _list(catalog, list, items),
              );
        },
      );

  Widget _activeHistory(bool premium) {
    if (!premium) {
      return _premiumNotice(
        'Histórico detalhado',
        'Consulte os recibos completos das compras concluídas com o Premium.',
      );
    }
    return ref
        .watch(_marketHistory)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _retry(
            'Não foi possível abrir o histórico.',
            () => ref.invalidate(_marketHistory),
          ),
          data: _history,
        );
  }

  Widget _activeChart(bool premium) {
    if (!premium) {
      return _premiumNotice(
        'Gráficos mensais',
        'Acompanhe gastos, comparações e estatísticas mensais com o Premium.',
      );
    }
    final provider = _marketMonthly(_months);
    return ref
        .watch(provider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _retry(
            'Não foi possível abrir os gráficos.',
            () => ref.invalidate(provider),
          ),
          data: _monthlyReport,
        );
  }

  Widget _premiumNotice(String title, String description) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center),
          TextButton(
            onPressed: () => _offerPremium(description),
            child: const Text('Conhecer Premium'),
          ),
        ],
      ),
    ),
  );

  Widget _monthlyReport(MarketMonthlyReport report) {
    final format = DateFormat('MMM yyyy', 'pt_BR');
    final current = report.months.last;
    final previous = report.months[report.months.length - 2];
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(14) > 17.5;

    Widget metric(String label, String value) {
      return ListTile(
        title: Text(label),
        subtitle: compact ? Text(value) : null,
        trailing: compact ? null : Text(value),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<int>(
          initialValue: _months,
          isExpanded: true,
          isDense: false,
          itemHeight: null,
          decoration: const InputDecoration(labelText: 'Período'),
          items: [
            for (final count in [3, 6, 12])
              DropdownMenuItem(
                value: count,
                child: Text('Últimos $count meses'),
              ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _months = value);
          },
        ),
        if (report.purchases == 0)
          const ListTile(title: Text('Nenhuma compra concluída neste período.'))
        else ...[
          metric('Gasto neste mês', _formatCents(current.cents)),
          metric('Mês anterior', _formatCents(previous.cents)),
          metric(
            'Variação sobre o mês anterior',
            report.changePercent == null
                ? 'Indisponível'
                : '${NumberFormat.decimalPatternDigits(locale: 'pt_BR', decimalDigits: 1).format(report.changePercent)}%',
          ),
          metric('Média mensal do período', _formatCents(report.averageCents)),
          metric('Maior gasto mensal', _formatCents(report.highestCents)),
          metric('Compras concluídas', '${report.purchases}'),
          for (final month in report.months)
            ListTile(
              title: Text(format.format(month.month)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (compact) Text(_formatCents(month.cents)),
                  LinearProgressIndicator(
                    value: report.highestCents == 0
                        ? 0
                        : month.cents / report.highestCents,
                    semanticsLabel: 'Gasto em ${format.format(month.month)}',
                    semanticsValue: _formatCents(month.cents),
                  ),
                ],
              ),
              trailing: compact ? null : Text(_formatCents(month.cents)),
            ),
        ],
      ],
    );
  }

  Future<void> _switchList(MarketCatalog catalog, MarketList current) async {
    final id = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        top: false,
        child: FractionallySizedBox(
          heightFactor: .7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: LifeSectionTitle('Selecione uma lista'),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: catalog.lists.length,
                  itemBuilder: (context, index) {
                    final entry = catalog.lists[index];
                    final selected = current.id == entry.id;
                    return ListTile(
                      selected: selected,
                      leading: Icon(
                        selected
                            ? Icons.check_circle_outline
                            : Icons.list_alt_outlined,
                      ),
                      title: Text(entry.name),
                      subtitle: catalog.usableIds.contains(entry.id)
                          ? null
                          : const Text('Somente leitura'),
                      onTap: () => Navigator.pop(context, entry.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || id == null || id == current.id) return;
    setState(() => _listId = id);
  }

  Widget _list(MarketCatalog catalog, MarketList list, List<MarketItem> items) {
    final usable = catalog.usableIds.contains(list.id);
    final listLimit = catalog.limits.marketLists.maximum!;
    final itemLimit = catalog.limits.marketListItems.maximum!;
    final checked = items.where((item) => item.checked).length;
    final total = items.fold(0, (sum, item) => sum + (item.totalCents ?? 0));
    final missing = items.any((item) => item.unitPriceCents == null);
    final checkedTotal = items
        .where((item) => item.checked && item.totalCents != null)
        .fold<int?>(null, (sum, item) => (sum ?? 0) + item.totalCents!);
    final markedWithoutPrice = items.any(
      (item) => item.checked && item.totalCents == null,
    );
    return CustomScrollView(
      key: PageStorageKey(('market-list', list.id)),
      slivers: [
        SliverToBoxAdapter(
          child: _MarketOverview(
            total: total,
            hasPrice:
                items.isEmpty ||
                items.any((item) => item.unitPriceCents != null),
            partial: missing,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: LifePanel(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextButton(
                    onPressed: _busy ? null : () => _switchList(catalog, list),
                    child: Row(
                      children: [
                        const Icon(Icons.list_alt_outlined),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Trocar lista'),
                              Text(
                                list.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.expand_more),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _editList(catalog),
                        icon: const Icon(Icons.playlist_add),
                        label: const Text('Nova lista'),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Opções da lista',
                        enabled: !_busy,
                        onSelected: (action) {
                          switch (action) {
                            case 'edit':
                              _editList(catalog, list);
                            case 'delete':
                              _deleteList(list);
                            case 'choose':
                              _chooseLists(catalog);
                          }
                        },
                        itemBuilder: (_) => [
                          if (usable)
                            const PopupMenuItem(
                              value: 'edit',
                              child: Text('Editar lista'),
                            ),
                          if (catalog.canChoose)
                            const PopupMenuItem(
                              value: 'choose',
                              child: Text('Escolher listas utilizáveis'),
                            ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Excluir lista'),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Compartilhar lista',
                        onPressed: _busy || !usable || items.isEmpty
                            ? null
                            : () => _share(list.id),
                        icon: const Icon(Icons.share_outlined),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.life.surface(const Color(0xFF121625)),
              border: Border.all(
                color: context.life.surface(const Color(0xff2b2940)),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Listas ${catalog.lists.length}/$listLimit · Itens ${items.length}/$itemLimit',
                ),
                if (!usable)
                  const Text('Lista preservada em modo somente leitura.'),
                if (usable && items.length >= itemLimit) ...[
                  const SizedBox(height: 8),
                  Text(
                    items.length > itemLimit
                        ? 'Lista acima do limite atual de $itemLimit itens. Seus itens foram preservados e continuam disponíveis para edição. Você pode adicionar novamente quando a lista tiver menos de $itemLimit.'
                        : _itemLimitMessage(catalog.limits),
                  ),
                  if (!catalog.limits.marketInsights)
                    Text(
                      'Premium comporta até ${PlanLimits.premium.marketListItems.maximum} itens por lista.',
                    ),
                ],
                const SizedBox(height: 4),
                Text('$checked de ${items.length} itens marcados'),
                if (checkedTotal != null)
                  Text(
                    '${markedWithoutPrice ? 'Estimativa dos marcados com preço' : 'Estimativa dos marcados'} ${_formatCents(checkedTotal)}',
                  ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
                  tween: Tween(
                    end: items.isEmpty ? 0.0 : checked / items.length,
                  ),
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    color: context.life.accent,
                    backgroundColor: context.life.surface(
                      const Color(0xff2b2940),
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy || !usable
                        ? null
                        : () {
                            if (items.length >= itemLimit) {
                              _message(_itemLimitMessage(catalog.limits));
                            } else {
                              _edit(list.id);
                            }
                          },
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar item'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: !_busy && usable && checked > 0
                        ? () => _checkout(list.id, items)
                        : null,
                    child: const Text('Finalizar compra'),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (items.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('Sua lista está vazia.')),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverReorderableList(
              itemCount: items.length,
              proxyDecorator: (child, index, animation) => AnimatedBuilder(
                animation: animation,
                child: child,
                builder: (context, child) => Material(
                  key: const ValueKey('market-reorder-proxy'),
                  color: context.life.surface(const Color(0xFF121625)),
                  surfaceTintColor: Colors.transparent,
                  elevation: MediaQuery.disableAnimationsOf(context)
                      ? 0
                      : animation.value * 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: context.life.surface(const Color(0xff2b2940)),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: child,
                ),
              ),
              onReorder: (from, to) =>
                  _reorder(list.id, items, from, to > from ? to - 1 : to),
              itemBuilder: (context, index) {
                final item = items[index];
                return DecoratedBox(
                  key: ValueKey('market-item-${item.id}'),
                  decoration: BoxDecoration(
                    color: context.life.surface(const Color(0xFF121625)),
                    border: Border(
                      bottom: BorderSide(
                        color: context.life.surface(const Color(0xff2b2940)),
                      ),
                    ),
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      semanticLabel: 'Marcar ${item.name}',
                      value: item.checked,
                      onChanged: _busy || !usable
                          ? null
                          : (value) {
                              if (value != null)
                                _save(
                                  (repository) =>
                                      repository.setChecked(item.id, value),
                                );
                            },
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      item.totalCents == null
                          ? 'Quantidade ${item.quantity} · Sem preço'
                          : '${item.quantity} × ${_formatCents(item.unitPriceCents!)} · ${_formatCents(item.totalCents!)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!_busy && usable)
                          ReorderableDragStartListener(
                            index: index,
                            child: const Tooltip(
                              message: 'Arrastar para reordenar',
                              child: SizedBox.square(
                                dimension: 48,
                                child: Icon(Icons.drag_handle),
                              ),
                            ),
                          ),
                        PopupMenuButton<String>(
                          enabled: !_busy,
                          tooltip: 'Opções de ${item.name}',
                          onSelected: (action) {
                            switch (action) {
                              case 'edit':
                                _edit(list.id, item);
                              case 'up':
                                _reorder(list.id, items, index, index - 1);
                              case 'down':
                                _reorder(list.id, items, index, index + 1);
                              case 'remove':
                                _save(
                                  (repository) =>
                                      repository.removeItem(item.id),
                                );
                            }
                          },
                          itemBuilder: (context) => [
                            if (usable)
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Editar'),
                              ),
                            if (usable && index > 0)
                              const PopupMenuItem(
                                value: 'up',
                                child: Text('Mover para cima'),
                              ),
                            if (usable && index + 1 < items.length)
                              const PopupMenuItem(
                                value: 'down',
                                child: Text('Mover para baixo'),
                              ),
                            const PopupMenuItem(
                              value: 'remove',
                              child: Text('Remover da lista'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _history(List<MarketReceipt> receipts) {
    if (receipts.isEmpty)
      return const Center(child: Text('Nenhuma compra registrada.'));
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final date = DateFormat('dd/MM/yyyy HH:mm', 'pt_BR');
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: receipts.length,
      itemBuilder: (context, index) {
        final receipt = receipts[index];
        final purchase = receipt.purchase;
        return ExpansionTile(
          key: ValueKey('market-purchase-${purchase.id}'),
          backgroundColor: context.life.surface(const Color(0xFF121625)),
          collapsedBackgroundColor: context.life.surface(
            const Color(0xFF121625),
          ),
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: context.life.surface(const Color(0xff2b2940)),
            ),
          ),
          collapsedShape: RoundedRectangleBorder(
            side: BorderSide(
              color: context.life.surface(const Color(0xff2b2940)),
            ),
          ),
          title: Text(currency.format(purchase.totalCents / 100)),
          subtitle: Text(date.format(purchase.purchasedAt.toLocal())),
          children: [
            for (final item in receipt.items)
              ListTile(
                title: Text(item.name),
                trailing: Text(
                  item.totalCents == null
                      ? '×${item.quantity}'
                      : '${item.quantity} × ${_formatCents(item.unitPriceCents!)}',
                ),
              ),
            if (purchase.financeTransactionId != null)
              const ListTile(
                leading: Icon(Icons.account_balance_wallet_outlined),
                title: Text('Despesa registrada em Finanças'),
              ),
          ],
        );
      },
    );
  }

  Widget _retry(String message, VoidCallback onPressed) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        TextButton(onPressed: onPressed, child: const Text('Tentar novamente')),
      ],
    ),
  );
}

class _MarketOverview extends StatelessWidget {
  const _MarketOverview({
    required this.total,
    required this.hasPrice,
    required this.partial,
  });
  final int total;
  final bool hasPrice;
  final bool partial;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: LayoutBuilder(
      builder: (context, limits) {
        final colors = Theme.of(context).colorScheme;
        final title = Theme.of(context).textTheme.titleLarge;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final totalCard = LifePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LifeIcon(Icons.receipt_long_outlined),
              const SizedBox(height: 10),
              const Text('Total da lista'),
              const SizedBox(height: 3),
              Text(
                hasPrice ? _formatCents(total) : 'Sem preços',
                key: const ValueKey('market-list-estimate'),
                style: title?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
              if (hasPrice)
                Text(partial ? 'Estimativa dos itens com preço' : 'Estimativa'),
            ],
          ),
        );
        return limits.maxWidth >= 320 * scale
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(child: MarketBalanceCard()),
                  const SizedBox(width: 10),
                  Expanded(child: totalCard),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const MarketBalanceCard(),
                  const SizedBox(height: 10),
                  totalCard,
                ],
              );
      },
    ),
  );
}

class MarketBalanceCard extends ConsumerWidget {
  const MarketBalanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(localFinanceLedgerProvider);
    Widget unavailable() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Saldo indisponível'),
        TextButton(
          onPressed: () => ref.invalidate(localFinanceLedgerProvider),
          child: const Text('Tentar novamente'),
        ),
      ],
    );

    return LifePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const LifeIcon(Icons.account_balance_wallet_outlined),
          const SizedBox(height: 10),
          const Text('Saldo disponível'),
          const SizedBox(height: 3),
          ledger.when(
            skipLoadingOnRefresh: false,
            loading: () => const Text('Carregando saldo…'),
            error: (_, _) => unavailable(),
            data: (value) {
              final FinanceSummary summary;
              try {
                summary = calculateFinanceSummary(value.transactions);
              } on FormatException {
                return unavailable();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _currency.format(summary.balance),
                    key: const ValueKey('market-finance-balance'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  if (value.transactions.isEmpty)
                    const Text('Nenhuma transação registrada'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ItemDialog extends StatefulWidget {
  const _ItemDialog({this.item});
  final MarketItem? item;

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  final _quantityFocus = FocusNode();
  bool _showCatalog = true;
  int _quantity = 1;
  int? _price;

  @override
  void dispose() {
    _name.dispose();
    _quantityFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = marketNameKey(_name.text);
    final matches = marketQuickProducts
        .where((name) => marketNameKey(name).contains(query))
        .toList(growable: false);
    return AlertDialog(
      title: Text(widget.item == null ? 'Novo item' : 'Editar item'),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('market-item-name'),
                controller: _name,
                decoration: InputDecoration(
                  labelText: 'Nome',
                  hintText: widget.item == null
                      ? 'Busque ou digite um produto'
                      : null,
                ),
                onChanged: (_) => setState(() => _showCatalog = true),
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Informe o nome.'
                    : null,
              ),
              if (widget.item == null && _showCatalog) ...[
                if (matches.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Use o nome digitado como produto personalizado.',
                    ),
                  )
                else ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: LifeSectionTitle('Catálogo rápido'),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 360,
                    height: 132,
                    child: ListView.builder(
                      primary: false,
                      itemCount: matches.length,
                      itemBuilder: (context, index) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        title: Text(matches[index]),
                        onTap: () {
                          _name.text = matches[index];
                          setState(() => _showCatalog = false);
                          _quantityFocus.requestFocus();
                        },
                      ),
                    ),
                  ),
                ],
              ],
              TextFormField(
                key: const Key('market-item-quantity'),
                focusNode: _quantityFocus,
                initialValue: (widget.item?.quantity ?? 1).toString(),
                decoration: const InputDecoration(labelText: 'Quantidade'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final quantity = int.tryParse(value?.trim() ?? '');
                  return quantity == null || quantity < 1 || quantity > 999
                      ? 'Use um número de 1 a 999.'
                      : null;
                },
                onSaved: (value) => _quantity = int.parse(value!.trim()),
              ),
              TextFormField(
                key: const Key('market-item-price'),
                initialValue: widget.item?.unitPriceCents == null
                    ? null
                    : (widget.item!.unitPriceCents! / 100)
                          .toStringAsFixed(2)
                          .replaceAll('.', ','),
                decoration: const InputDecoration(
                  labelText: 'Preço unitário em reais',
                  helperText: 'Opcional',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) =>
                    (value?.trim().isEmpty ?? true) ||
                        _parseCents(value) != null
                    ? null
                    : 'Informe um preço válido.',
                onSaved: (value) => _price = _parseCents(value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            _form.currentState!.save();
            Navigator.of(context).pop((
              name: _name.text.trim(),
              quantity: _quantity,
              price: _price,
            ));
          },
          child: const Text('Salvar item'),
        ),
      ],
    );
  }
}

class _CheckoutDialog extends StatefulWidget {
  const _CheckoutDialog({this.estimated});
  final int? estimated;

  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  final _form = GlobalKey<FormState>();
  bool _recordExpense = true;
  int _cents = 0;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Finalizar compra'),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('market-total'),
              initialValue: widget.estimated == null
                  ? null
                  : (widget.estimated! / 100)
                        .toStringAsFixed(2)
                        .replaceAll('.', ','),
              decoration: const InputDecoration(
                labelText: 'Total pago em reais',
                hintText: '48,75',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) => (_parseCents(value) ?? 0) < 1
                  ? 'Informe um valor válido, como 48,75.'
                  : null,
              onSaved: (value) => _cents = _parseCents(value)!,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Registrar despesa em Finanças'),
              value: _recordExpense,
              onChanged: (value) =>
                  setState(() => _recordExpense = value ?? false),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (!_form.currentState!.validate()) return;
          _form.currentState!.save();
          Navigator.of(context).pop((cents: _cents, finance: _recordExpense));
        },
        child: const Text('Salvar compra'),
      ),
    ],
  );
}
