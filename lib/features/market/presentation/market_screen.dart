import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';

final _marketRepository = Provider.autoDispose<MarketRepository>((ref) {
  return MarketRepository(ref.watch(databaseProvider));
});
final _marketLists = StreamProvider.autoDispose<List<MarketList>>((ref) {
  return ref.watch(_marketRepository).watchLists();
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

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  bool _busy = false;
  int _listId = MarketRepository.defaultList.id;

  Future<void> _createList() async {
    var name = '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nova lista'),
        content: TextField(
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
            child: const Text('Criar lista'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    await _save((repository) async {
      final id = await repository.createList(result);
      if (mounted) setState(() => _listId = id);
    });
  }

  Future<void> _share(MarketList list, List<MarketItem> items) async {
    final text = [
      list.name,
      for (final item in items)
        '${item.checked ? '[x]' : '[ ]'} ${item.quantity} × ${item.name}'
            '${item.totalCents == null ? '' : ' — ${_formatCents(item.totalCents!)}'}',
    ].join('\n');
    try {
      await const MethodChannel(
        'lifeos.official_local_candidate',
      ).invokeMethod<void>('shareMarketList', text);
    } on PlatformException {
      if (mounted) _message('Não foi possível abrir o compartilhamento.');
    } on MissingPluginException {
      if (mounted) _message('Compartilhamento indisponível neste dispositivo.');
    }
  }

  void _reorder(List<MarketItem> items, int from, int to) {
    if (_busy || from == to) return;
    final ids = items.map((item) => item.id).toList();
    final moved = ids.removeAt(from);
    ids.insert(to, moved);
    final listId = _listId;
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
        _message(
          error.resource == QuotaResource.transactions
              ? 'Limite de Finanças atingido. Você pode salvar a compra sem lançar a despesa.'
              : 'Você atingiu a quantidade de listas disponível no seu plano.',
        );
      }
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

  Future<void> _edit([MarketItem? item]) async {
    final listId = _listId;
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

  Future<void> _checkout(List<MarketItem> items) async {
    final listId = _listId;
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
    if (mounted && saved) _message('Compra salva no histórico.');
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(_marketList(_listId));
    final lists = ref.watch(_marketLists);
    final canCreate =
        ref.watch(databaseProvider).localPlan.marketLists.mode ==
        QuotaMode.limited;
    final history = ref.watch(_marketHistory);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mercado'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Lista'),
              Tab(text: 'Histórico'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            items.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _retry(
                'Não foi possível abrir a lista.',
                () => ref.invalidate(_marketList(_listId)),
              ),
              data: (items) => lists.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => _retry(
                  'Não foi possível abrir suas listas.',
                  () => ref.invalidate(_marketLists),
                ),
                data: (lists) => _list(lists, items, canCreate),
              ),
            ),
            history.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _retry(
                'Não foi possível abrir o histórico.',
                () => ref.invalidate(_marketHistory),
              ),
              data: _history,
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<MarketList> lists, List<MarketItem> items, bool canCreate) {
    final list = lists.firstWhere(
      (list) => list.id == _listId,
      orElse: () => MarketRepository.defaultList,
    );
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
                    for (final entry in lists)
                      DropdownMenuItem(
                        value: entry.id,
                        child: Text(
                          entry.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              if (canCreate)
                IconButton(
                  tooltip: 'Nova lista',
                  onPressed: _busy ? null : _createList,
                  icon: const Icon(Icons.playlist_add),
                ),
              IconButton(
                tooltip: 'Compartilhar lista',
                onPressed: _busy || items.isEmpty
                    ? null
                    : () => _share(list, items),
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
                  onPressed: _busy ? null : _edit,
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar item'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: !_busy && checked > 0
                      ? () => _checkout(items)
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
                      _reorder(items, from, to > from ? to - 1 : to),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      key: ValueKey('market-item-${item.id}'),
                      leading: Checkbox(
                        semanticLabel: 'Marcar ${item.name}',
                        value: item.checked,
                        onChanged: _busy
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
                          if (!_busy)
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
                                  _edit(item);
                                case 'up':
                                  _reorder(items, index, index - 1);
                                case 'down':
                                  _reorder(items, index, index + 1);
                                case 'remove':
                                  _save(
                                    (repository) =>
                                        repository.removeItem(item.id),
                                  );
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Editar'),
                              ),
                              if (index > 0)
                                const PopupMenuItem(
                                  value: 'up',
                                  child: Text('Mover para cima'),
                                ),
                              if (index + 1 < items.length)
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
