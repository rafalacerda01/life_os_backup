import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/features/market/data/market_repository.dart';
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
});

final _marketMonthly = StreamProvider.autoDispose
    .family<MarketMonthlyReport, int>(
      (ref, months) => ref
          .watch(_marketRepository)
          .watchMonthlyReport(DateTime.now(), months),
    );

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  bool _busy = false;
  int? _listId;
  int _months = 6;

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
                builder: (_) => const LocalPremiumScreen(),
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
      await const MethodChannel(
        'lifeos.official_local_candidate',
      ).invokeMethod<void>('shareMarketList', text);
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
            _message(
              'Esta lista já tem ${plan.marketListItems.maximum} itens. Exclua um item para liberar espaço.',
            );
          default:
            _message('A capacidade de itens do plano foi atingida.');
        }
      }
      return false;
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
    if (!mounted || result == null) return;
    await _save(
      (repository) => item == null
          ? repository.addItem(
              listId: listId,
              name: result.name,
              quantity: result.quantity,
              unitPriceCents: result.price,
            )
          : repository.editItem(
              item.id,
              name: result.name,
              quantity: result.quantity,
              unitPriceCents: result.price,
            ),
    );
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
    final catalogs = ref.watch(_marketLists);
    final premium = ref.watch(databaseProvider).localPlan.marketInsights;
    final history = premium ? ref.watch(_marketHistory) : null;
    final monthly = premium ? ref.watch(_marketMonthly(_months)) : null;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mercado'),
          bottom: TabBar(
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
        body: TabBarView(
          children: [
            catalogs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _retry(
                'Não foi possível abrir suas listas.',
                () => ref.invalidate(_marketLists),
              ),
              data: (catalog) {
                final list =
                    catalog.lists
                        .where((entry) => entry.id == _listId)
                        .firstOrNull ??
                    catalog.lists.firstOrNull;
                if (list == null) {
                  return Center(
                    child: FilledButton(
                      onPressed: _busy ? null : () => _editList(catalog),
                      child: const Text('Nova lista'),
                    ),
                  );
                }
                final items = ref.watch(_marketList(list.id));
                return items.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => _retry(
                    'Não foi possível abrir a lista.',
                    () => ref.invalidate(_marketList(list.id)),
                  ),
                  data: (items) => _list(catalog, list, items),
                );
              },
            ),
            history?.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => _retry(
                    'Não foi possível abrir o histórico.',
                    () => ref.invalidate(_marketHistory),
                  ),
                  data: _history,
                ) ??
                _premiumNotice(
                  'Histórico detalhado',
                  'Consulte os recibos completos das compras concluídas com o Premium.',
                ),
            monthly?.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => _retry(
                    'Não foi possível abrir os gráficos.',
                    () => ref.invalidate(_marketMonthly(_months)),
                  ),
                  data: _monthlyReport,
                ) ??
                _premiumNotice(
                  'Gráficos mensais',
                  'Acompanhe gastos, comparações e estatísticas mensais com o Premium.',
                ),
          ],
        ),
      ),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<int>(
          initialValue: _months,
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
          ListTile(
            title: const Text('Gasto neste mês'),
            trailing: Text(_formatCents(current.cents)),
          ),
          ListTile(
            title: const Text('Mês anterior'),
            trailing: Text(_formatCents(previous.cents)),
          ),
          ListTile(
            title: const Text('Variação sobre o mês anterior'),
            trailing: Text(
              report.changePercent == null
                  ? 'Indisponível'
                  : '${NumberFormat.decimalPatternDigits(locale: 'pt_BR', decimalDigits: 1).format(report.changePercent)}%',
            ),
          ),
          ListTile(
            title: const Text('Média mensal do período'),
            trailing: Text(_formatCents(report.averageCents)),
          ),
          ListTile(
            title: const Text('Maior gasto mensal'),
            trailing: Text(_formatCents(report.highestCents)),
          ),
          ListTile(
            title: const Text('Compras concluídas'),
            trailing: Text('${report.purchases}'),
          ),
          for (final month in report.months)
            ListTile(
              title: Text(format.format(month.month)),
              subtitle: LinearProgressIndicator(
                value: report.highestCents == 0
                    ? 0
                    : month.cents / report.highestCents,
                semanticsLabel: 'Gasto em ${format.format(month.month)}',
                semanticsValue: _formatCents(month.cents),
              ),
              trailing: Text(_formatCents(month.cents)),
            ),
        ],
      ],
    );
  }

  Widget _list(MarketCatalog catalog, MarketList list, List<MarketItem> items) {
    final usable = catalog.usableIds.contains(list.id);
    final listLimit = catalog.limits.marketLists.maximum!;
    final itemLimit = catalog.limits.marketListItems.maximum!;
    final checked = items.where((item) => item.checked).length;
    final total = items.fold(0, (sum, item) => sum + (item.totalCents ?? 0));
    final missing = items.any((item) => item.unitPriceCents == null);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: list.id,
                  onChanged: _busy
                      ? null
                      : (id) {
                          if (id != null) setState(() => _listId = id);
                        },
                  items: [
                    for (final entry in catalog.lists)
                      DropdownMenuItem(
                        value: entry.id,
                        child: Text(
                          catalog.usableIds.contains(entry.id)
                              ? entry.name
                              : '${entry.name} · Somente leitura',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Nova lista',
                onPressed: _busy ? null : () => _editList(catalog),
                icon: const Icon(Icons.playlist_add),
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
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Listas ${catalog.lists.length}/$listLimit · Itens ${items.length}/$itemLimit',
              ),
              if (!usable)
                const Text('Lista preservada em modo somente leitura.'),
              Text(
                '${missing ? 'Subtotal dos itens com preço' : 'Total da lista'} ${_formatCents(total)}',
              ),
              const SizedBox(height: 4),
              Text('$checked de ${items.length} itens marcados'),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 250),
                tween: Tween(end: items.isEmpty ? 0.0 : checked / items.length),
                builder: (context, value, _) =>
                    LinearProgressIndicator(value: value),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy || !usable
                      ? null
                      : () {
                          if (items.length >= itemLimit) {
                            _message('Esta lista já tem $itemLimit itens.');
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
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('Sua lista está vazia.'))
              : ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  itemCount: items.length,
                  onReorder: (from, to) =>
                      _reorder(list.id, items, from, to > from ? to - 1 : to),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      key: ValueKey('market-item-${item.id}'),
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
                            ? 'Quantidade ${item.quantity}'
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
                                child: Icon(Icons.drag_handle),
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
      itemCount: receipts.length,
      itemBuilder: (context, index) {
        final receipt = receipts[index];
        final purchase = receipt.purchase;
        return ExpansionTile(
          key: ValueKey('market-purchase-${purchase.id}'),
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

class _ItemDialog extends StatefulWidget {
  const _ItemDialog({this.item});
  final MarketItem? item;

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  final _form = GlobalKey<FormState>();
  String _name = '';
  int _quantity = 1;
  int? _price;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.item == null ? 'Novo item' : 'Editar item'),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('market-item-name'),
              initialValue: widget.item?.name,
              decoration: const InputDecoration(labelText: 'Nome'),
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Informe o nome.'
                  : null,
              onSaved: (value) => _name = value!.trim(),
            ),
            TextFormField(
              key: const Key('market-item-quantity'),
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
                  (value?.trim().isEmpty ?? true) || _parseCents(value) != null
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
          Navigator.of(
            context,
          ).pop((name: _name, quantity: _quantity, price: _price));
        },
        child: const Text('Salvar item'),
      ),
    ],
  );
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
