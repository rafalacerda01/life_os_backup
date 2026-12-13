import 'package:life_os/core/theme/life_theme.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/database/local_mutation_gate.dart';
import 'package:life_os/features/finance/data/repositories/finance_repository.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/features/finance/presentation/providers/finance_provider.dart';
import 'package:life_os/core/security/input_sanitizer.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/utils/app_logger.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceTransactionInputControllers extends StatefulWidget {
  final Widget Function(
    TextEditingController titleController,
    TextEditingController amountController,
    TextEditingController customCategoryController,
  )
  builder;

  const _FinanceTransactionInputControllers({
    required this.builder,
    this.original,
  });

  final Transaction? original;

  @override
  State<_FinanceTransactionInputControllers> createState() =>
      _FinanceTransactionInputControllersState();
}

class _FinanceTransactionInputControllersState
    extends State<_FinanceTransactionInputControllers> {
  late final _titleController = TextEditingController(
    text: widget.original?.title,
  );
  late final _amountController = TextEditingController(
    text: widget.original?.amount.toString().replaceAll('.', ','),
  );
  late final _customCategoryController = TextEditingController(
    text:
        financeOfficialCategories.contains(widget.original?.category) &&
            widget.original?.category != 'Outros'
        ? null
        : widget.original?.category,
  );

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      _titleController,
      _amountController,
      _customCategoryController,
    );
  }
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  final ScrollController _scrollController = ScrollController();

  bool _isLoadingMore = false;
  bool _openingEdit = false;
  FinanceTypeFilter _typeFilter = FinanceTypeFilter.all;
  String? _categoryFilter;

  FinanceFilters get _filters =>
      FinanceFilters(type: _typeFilter, category: _categoryFilter);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          ref.read(appRuntimeModeProvider) == AppRuntimeMode.localFirst)
        return;
      unawaited(
        ref.read(financeRepositoryProvider).syncTransactionsFromFirestore(),
      );
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 200) {
      if (!_isLoadingMore) {
        setState(() => _isLoadingMore = true);

        ref.read(transactionLimitProvider.notifier).increment(15);

        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted) {
            setState(() => _isLoadingMore = false);
          }
        });
      }
    }
  }

  void _setTypeFilter(FinanceTypeFilter filter) {
    if (_typeFilter == filter) return;

    ref.read(transactionLimitProvider.notifier).reset();
    setState(() => _typeFilter = filter);
  }

  void _setCategoryFilter(String? category) {
    if (_categoryFilter == category) return;

    ref.read(transactionLimitProvider.notifier).reset();
    setState(() => _categoryFilter = category);
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    Transaction tx,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.life.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Excluir transação',
          style: TextStyle(
            color: context.life.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Tem certeza? Esta ação não pode ser desfeita.',
          style: TextStyle(
            color: context.life.subtle(Colors.white70),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancelar',
              style: TextStyle(color: context.life.subtle(Colors.white70)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Excluir',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(financeRepositoryProvider).deleteTransaction(tx.id);
      } catch (error, stackTrace) {
        AppLogger.e('Falha ao excluir transação.', error, stackTrace);

        if (context.mounted) {
          _showMessage(
            context,
            'Não foi possível excluir a transação. Tente novamente.',
          );
        }
        return;
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Transação excluída.'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: context.life.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
      }
    }
  }

  Future<void> _openEdit(
    LocalDatabaseIdentity owner,
    Transaction original,
  ) async {
    if (_openingEdit) return;
    _openingEdit = true;
    try {
      final edit = await ref
          .read(financeRepositoryProvider)
          .prepareLocalEdit(owner: owner, original: original);
      if (mounted) await _showTransactionDialog(context, ref, edit: edit);
    } catch (_) {
      AppLogger.w('Não foi possível abrir a edição financeira.');
      if (mounted)
        _showMessage(
          context,
          'A transação mudou ou não está disponível. Atualize a lista para editar.',
        );
    } finally {
      _openingEdit = false;
    }
  }

  Future<void> _showTransactionDialog(
    BuildContext context,
    WidgetRef ref, {
    FinanceTransactionEdit? edit,
  }) async {
    final original = edit?.original;
    final marketLinked = edit?.marketLinked ?? false;
    String selectedType = original?.type ?? 'expense';
    String? selectedCategory = original == null
        ? null
        : (financeOfficialCategories.contains(original.category)
              ? original.category
              : 'Outros');
    bool isSubmitting = false;
    String? formError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FinanceTransactionInputControllers(
        original: original,
        builder: (titleController, amountController, customCategoryController) => StatefulBuilder(
          builder: (context, setModalState) {
            void validationMessage(String message) {
              if (edit == null) {
                _showMessage(context, message);
              } else {
                setModalState(() => formError = message);
              }
            }

            return Container(
              decoration: BoxDecoration(
                color: context.life.surface(const Color(0xFF0A0F1E)),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 20,
                  right: 20,
                  top: 12,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: context.life.text.withValues(alpha: .24),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const _SheetHeaderIcon(),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  edit == null
                                      ? 'Nova transação'
                                      : 'Editar transação',
                                  style: TextStyle(
                                    color: context.life.text,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  edit == null
                                      ? 'Registre uma nova movimentação.'
                                      : 'A data original será mantida.',
                                  style: TextStyle(
                                    color: context.life.subtle(Colors.white54),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Título',
                        style: TextStyle(
                          color: context.life.subtle(Colors.white70),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: titleController,
                        style: TextStyle(
                          color: context.life.text,
                          fontSize: 15,
                        ),
                        decoration: _inputDec(
                          'Ex: Mercado',
                          Icons.edit_outlined,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Valor',
                        style: TextStyle(
                          color: context.life.subtle(Colors.white70),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: amountController,
                        readOnly: marketLinked,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: TextStyle(
                          color: context.life.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _inputDec(
                          'R\$ 0,00',
                          Icons.attach_money_rounded,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Tipo de transação',
                        style: TextStyle(
                          color: context.life.subtle(Colors.white70),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _TransactionTypeButton(
                              label: 'Entrada',
                              icon: Icons.arrow_upward_rounded,
                              color: context.life.income,
                              selected: selectedType == 'income',
                              onTap: marketLinked
                                  ? null
                                  : () {
                                      setModalState(
                                        () => selectedType = 'income',
                                      );
                                    },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TransactionTypeButton(
                              label: 'Saída',
                              icon: Icons.arrow_downward_rounded,
                              color: context.life.expense,
                              selected: selectedType == 'expense',
                              onTap: marketLinked
                                  ? null
                                  : () {
                                      setModalState(
                                        () => selectedType = 'expense',
                                      );
                                    },
                            ),
                          ),
                        ],
                      ),
                      if (marketLinked) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Valor e tipo seguem o recibo de Mercado.',
                          style: TextStyle(
                            color: context.life.subtle(Colors.white70),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'Categoria',
                        style: TextStyle(
                          color: context.life.subtle(Colors.white70),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: financeOfficialCategories.map((category) {
                          return ChoiceChip(
                            key: ValueKey('create-category-$category'),
                            label: Text(category),
                            selected: selectedCategory == category,
                            onSelected: (_) {
                              setModalState(() => selectedCategory = category);
                            },
                            selectedColor: context.life.accent.withValues(
                              alpha: 0.18,
                            ),
                            backgroundColor: context.life.card,
                            side: BorderSide(
                              color: selectedCategory == category
                                  ? context.life.accent.withValues(alpha: 0.65)
                                  : context.life.text.withValues(alpha: .10),
                            ),
                            labelStyle: TextStyle(
                              color: selectedCategory == category
                                  ? context.life.text
                                  : context.life.subtle(Colors.white60),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList(),
                      ),
                      if (selectedCategory == 'Outros') ...[
                        const SizedBox(height: 18),
                        Text(
                          'Categoria personalizada',
                          style: TextStyle(
                            color: context.life.subtle(Colors.white70),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          key: const ValueKey('custom-category-field'),
                          controller: customCategoryController,
                          style: TextStyle(
                            color: context.life.text,
                            fontSize: 15,
                          ),
                          decoration: _inputDec(
                            'Ex.: Pet',
                            Icons.category_outlined,
                          ),
                        ),
                      ],
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isSubmitting
                                  ? [
                                      context.life.gradient.withValues(
                                        alpha: 0.45,
                                      ),
                                      context.life.accent.withValues(
                                        alpha: 0.45,
                                      ),
                                    ]
                                  : [
                                      context.life.gradient,
                                      context.life.accent,
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: isSubmitting
                                ? null
                                : [
                                    BoxShadow(
                                      color: context.life.accent.withValues(
                                        alpha: 0.24,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              disabledBackgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: context.life.onAction,
                              disabledForegroundColor: context.life.subtle(
                                Colors.white70,
                              ),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    if (isSubmitting) return;

                                    final title = InputSanitizer.sanitize(
                                      titleController.text,
                                    );

                                    if (title.isEmpty) {
                                      validationMessage('Informe o título.');
                                      return;
                                    }

                                    if (title.length > 200) {
                                      validationMessage(
                                        'O título deve ter no máximo 200 caracteres.',
                                      );
                                      return;
                                    }

                                    final selected = selectedCategory;
                                    if (selected == null) {
                                      validationMessage(
                                        'Selecione uma categoria.',
                                      );
                                      return;
                                    }

                                    final category = selected == 'Outros'
                                        ? InputSanitizer.sanitize(
                                            customCategoryController.text,
                                          )
                                        : selected;

                                    if (category.isEmpty) {
                                      validationMessage(
                                        'Informe a categoria personalizada.',
                                      );
                                      return;
                                    }

                                    if (category.length > 100) {
                                      validationMessage(
                                        'A categoria deve ter no máximo 100 caracteres.',
                                      );
                                      return;
                                    }

                                    final normalizedAmount = amountController
                                        .text
                                        .trim()
                                        .replaceAll(',', '.');
                                    final amount = double.tryParse(
                                      normalizedAmount,
                                    );

                                    if (amount == null ||
                                        !amount.isFinite ||
                                        amount <= 0 ||
                                        amount > 1000000000) {
                                      validationMessage(
                                        'Informe um valor válido.',
                                      );
                                      return;
                                    }

                                    setModalState(() {
                                      isSubmitting = true;
                                      formError = null;
                                    });

                                    try {
                                      final repository = ref.read(
                                        financeRepositoryProvider,
                                      );
                                      if (edit == null) {
                                        await repository.addTransaction(
                                          title: title,
                                          amount: amount,
                                          type: selectedType,
                                          category: category,
                                        );
                                      } else {
                                        await repository.updateLocalTransaction(
                                          edit,
                                          title: title,
                                          amount: amount,
                                          type: selectedType,
                                          category: category,
                                        );
                                      }
                                    } on PlanQuotaExceeded catch (error) {
                                      if (context.mounted) {
                                        setModalState(() {
                                          isSubmitting = false;
                                          final maximum = error.maximum;
                                          formError = maximum == null
                                              ? error.toString()
                                              : 'Você atingiu o limite de $maximum transações do seu plano.';
                                        });
                                      }
                                      return;
                                    } on FinanceMarketExpenseEditRestricted {
                                      if (context.mounted)
                                        setModalState(() {
                                          isSubmitting = false;
                                          formError =
                                              'Valor e tipo seguem o recibo de Mercado.';
                                        });
                                      return;
                                    } on FinanceTransactionEditUnavailable {
                                      if (context.mounted)
                                        setModalState(() {
                                          isSubmitting = false;
                                          formError =
                                              'A transação mudou ou foi excluída. Feche o formulário e tente novamente.';
                                        });
                                      return;
                                    } on LocalMutationUnavailable {
                                      if (context.mounted)
                                        setModalState(() {
                                          isSubmitting = false;
                                          formError =
                                              'A sessão mudou. Feche o formulário e abra a transação novamente.';
                                        });
                                      return;
                                    } catch (error, stackTrace) {
                                      AppLogger.e(
                                        'Falha ao salvar transação.',
                                        error,
                                        stackTrace,
                                      );

                                      if (context.mounted) {
                                        setModalState(
                                          () => isSubmitting = false,
                                        );
                                        _showMessage(
                                          context,
                                          'Não foi possível salvar a transação. Tente novamente.',
                                        );
                                      }
                                      return;
                                    }

                                    if (context.mounted) {
                                      Navigator.pop(context);
                                    }
                                  },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (isSubmitting) ...[
                                  SizedBox(
                                    width: 17,
                                    height: 17,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: context.life.text,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Text(
                                  edit == null
                                      ? 'Confirmar lançamento'
                                      : 'Salvar alterações',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (edit != null)
                        Center(
                          child: TextButton(
                            onPressed: isSubmitting
                                ? null
                                : () => Navigator.pop(context),
                            child: const Text('Cancelar'),
                          ),
                        ),
                      if (formError != null) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            formError!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  InputDecoration _inputDec(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: context.life.subtle(Colors.white30)),
      prefixIcon: Icon(
        icon,
        color: context.life.subtle(Colors.white38),
        size: 20,
      ),
      filled: true,
      fillColor: context.life.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: context.life.text.withValues(alpha: 0.07),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: context.life.accent, width: 1.2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final local =
        ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst;
    final AsyncValue<FinanceLedger> ledger = local
        ? ref.watch(localFinanceLedgerProvider)
        : ref
              .watch(financeStreamProvider)
              .whenData((rows) => (owner: null, transactions: rows));
    final limit = ref.watch(transactionLimitProvider);

    return Scaffold(
      backgroundColor: context.life.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.transparent,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        onPressed: () => _showTransactionDialog(context, ref),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [context.life.gradient, context.life.accent],
            ),
            boxShadow: [
              BoxShadow(
                color: context.life.accent.withValues(alpha: 0.30),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.add_rounded,
            color: context.life.onAction,
            size: 27,
          ),
        ),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              context.life == LifeTheme.original
                  ? const Color(0xFF090D1A)
                  : context.life.background,
              context.life.background,
            ],
            stops: [0, 0.42],
          ),
        ),
        child: SafeArea(
          child: ledger.when(
            skipLoadingOnRefresh: false,
            loading: () => Center(
              child: CircularProgressIndicator(color: context.life.accent),
            ),
            error: (error, stackTrace) {
              AppLogger.e('Falha ao carregar transações.', error, stackTrace);
              return const _FinanceLoadError();
            },
            data: (value) {
              final owner = value.owner;
              final allTransactions = value.transactions;
              final FinanceSummary summary;
              try {
                summary = calculateFinanceSummary(allTransactions);
              } on FormatException {
                return const _FinanceLoadError();
              }
              final visibleTransactions = visibleFinanceTransactions(
                transactions: allTransactions,
                filters: _filters,
                limit: limit,
              );

              return CustomScrollView(
                key: const PageStorageKey<String>('finance_scroll_position'),
                controller: _scrollController,
                cacheExtent: 500,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _FinanceSummary(
                    income: summary.income,
                    expense: summary.expense,
                    balance: summary.balance,
                  ),
                  _TransactionFilters(
                    type: _typeFilter,
                    category: _categoryFilter,
                    onTypeChanged: _setTypeFilter,
                    onCategoryChanged: _setCategoryFilter,
                  ),
                  _TransactionList(
                    transactions: visibleTransactions,
                    hasAnyTransactions: allTransactions.isNotEmpty,
                    onEdit: owner == null
                        ? null
                        : (transaction) => _openEdit(owner, transaction),
                    onDelete: (tx) => _showDeleteConfirmation(context, ref, tx),
                  ),
                  if (_isLoadingMore)
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  const SliverToBoxAdapter(child: SizedBox(height: 90)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FinanceHeaderIcon extends StatelessWidget {
  const _FinanceHeaderIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.life.gradient, context.life.accent],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: context.life.accent.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Icon(
        Icons.account_balance_wallet_outlined,
        color: context.life.onAction,
        size: 21,
      ),
    );
  }
}

class _SheetHeaderIcon extends StatelessWidget {
  const _SheetHeaderIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: context.life.accent.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: context.life.accent.withValues(alpha: 0.24)),
      ),
      child: Icon(
        Icons.add_card_rounded,
        color: context.life.originalAccent(const Color(0xFFD8A1FF)),
        size: 21,
      ),
    );
  }
}

// ============================================================================
// FILTROS
// ============================================================================

class _TransactionFilters extends StatelessWidget {
  static const _allCategoriesValue = '__all_categories__';

  final FinanceTypeFilter type;
  final String? category;
  final ValueChanged<FinanceTypeFilter> onTypeChanged;
  final ValueChanged<String?> onCategoryChanged;

  const _TransactionFilters({
    required this.type,
    required this.category,
    required this.onTypeChanged,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      sliver: SliverToBoxAdapter(
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: context.life.surface(const Color(0xFF0C1224)),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: context.life.text.withValues(alpha: 0.055),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _FinanceFilterChip(
                      key: const ValueKey('finance-type-filter-all'),
                      label: 'Todas',
                      selected: type == FinanceTypeFilter.all,
                      onSelected: () => onTypeChanged(FinanceTypeFilter.all),
                    ),
                  ),
                  Expanded(
                    child: _FinanceFilterChip(
                      key: const ValueKey('finance-type-filter-income'),
                      label: 'Entradas',
                      selected: type == FinanceTypeFilter.income,
                      onSelected: () => onTypeChanged(FinanceTypeFilter.income),
                    ),
                  ),
                  Expanded(
                    child: _FinanceFilterChip(
                      key: const ValueKey('finance-type-filter-expense'),
                      label: 'Saídas',
                      selected: type == FinanceTypeFilter.expense,
                      onSelected: () =>
                          onTypeChanged(FinanceTypeFilter.expense),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: context.life.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.life.text.withValues(alpha: 0.055),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const ValueKey('finance-category-filter'),
                    value: category ?? _allCategoriesValue,
                    isExpanded: true,
                    dropdownColor: context.life.card,
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: context.life.subtle(Colors.white54),
                    ),
                    style: TextStyle(
                      color: context.life.subtle(Colors.white70),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: _allCategoriesValue,
                        child: Row(
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              color: context.life.subtle(Colors.white38),
                              size: 17,
                            ),
                            SizedBox(width: 9),
                            Text('Todas as categorias'),
                          ],
                        ),
                      ),
                      ...financeOfficialCategories.map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(
                            item,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      onCategoryChanged(
                        value == _allCategoriesValue ? null : value,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FinanceFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FinanceFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onSelected,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? context.life.accent.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? context.life.accent.withValues(alpha: 0.48)
                  : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected
                  ? context.life.text
                  : context.life.subtle(Colors.white54),
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _FinanceLoadError extends StatelessWidget {
  const _FinanceLoadError();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
        decoration: BoxDecoration(
          color: context.life.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: context.life.text.withValues(alpha: 0.05)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              color: context.life.accent,
              size: 28,
            ),
            SizedBox(height: 14),
            Text(
              'Não foi possível carregar suas transações.',
              style: TextStyle(
                color: context.life.subtle(Colors.white70),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6),
            Text(
              'Tente novamente em instantes.',
              style: TextStyle(
                color: context.life.subtle(Colors.white38),
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// RESUMO FINANCEIRO
// ============================================================================

class _FinanceSummary extends StatelessWidget {
  final double income;
  final double expense;
  final double balance;

  const _FinanceSummary({
    required this.income,
    required this.expense,
    required this.balance,
  });

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(value);
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          Row(
            children: [
              _FinanceHeaderIcon(),
              SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Finanças',
                      style: TextStyle(
                        color: context.life.text,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Acompanhe suas movimentações.',
                      style: TextStyle(
                        color: context.life.subtle(Colors.white54),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 21, 22, 23),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.life.surface(const Color(0xFF171D39)),
                  context.life.surface(const Color(0xFF10162C)),
                ],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: context.life.accent.withValues(alpha: 0.24),
              ),
              boxShadow: [
                BoxShadow(
                  color: context.life.gradient.withValues(alpha: 0.13),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  top: -18,
                  child: Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.life.accent.withValues(alpha: 0.07),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFB026FF,
                            ).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
                            color: context.life.originalAccent(
                              const Color(0xFFD8A1FF),
                            ),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Saldo',
                          style: TextStyle(
                            color: context.life.subtle(Colors.white60),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _formatCurrency(balance),
                        maxLines: 1,
                        style: TextStyle(
                          color: balance >= 0
                              ? context.life.text
                              : const Color(0xFFFF8CA3),
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  icon: Icons.arrow_upward_rounded,
                  title: 'Entradas',
                  value: _formatCurrency(income),
                  color: context.life.income,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetric(
                  icon: Icons.arrow_downward_rounded,
                  title: 'Saídas',
                  value: _formatCurrency(expense),
                  color: context.life.expense,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Icon(
                Icons.swap_vert_rounded,
                color: context.life.accent,
                size: 21,
              ),
              SizedBox(width: 8),
              Text(
                'Movimentações',
                style: TextStyle(
                  color: context.life.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }
}

// ============================================================================
// MÉTRICAS
// ============================================================================

class _SummaryMetric extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _SummaryMetric({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      decoration: BoxDecoration(
        color: context.life.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.life.text.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.life.subtle(Colors.white54),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// LISTA
// ============================================================================

class _TransactionList extends StatelessWidget {
  final List<Transaction> transactions;
  final bool hasAnyTransactions;
  final ValueChanged<Transaction> onDelete;
  final ValueChanged<Transaction>? onEdit;

  const _TransactionList({
    required this.transactions,
    required this.hasAnyTransactions,
    required this.onEdit,
    required this.onDelete,
  });

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(value);
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();

    final currentDay = DateTime(now.year, now.month, now.day);

    final transactionDay = DateTime(date.year, date.month, date.day);

    final difference = currentDay.difference(transactionDay).inDays;

    if (difference == 0) {
      return 'Hoje';
    }

    if (difference == 1) {
      return 'Ontem';
    }

    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverToBoxAdapter(
          child: _EmptyTransactions(filtered: hasAnyTransactions),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final tx = transactions[index];
          final isIncome = tx.type == 'income';

          return RepaintBoundary(
            child: Container(
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.fromLTRB(14, 13, 8, 13),
              decoration: BoxDecoration(
                color: context.life.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: context.life.text.withValues(alpha: 0.045),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isIncome
                          ? context.life.income.withValues(alpha: 0.10)
                          : context.life.expense.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isIncome
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: isIncome
                          ? context.life.income
                          : context.life.expense,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.life.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${tx.category} · ${_formatDate(tx.date)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.life.subtle(Colors.white38),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 112),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${isIncome ? '+ ' : '- '}${_formatCurrency(tx.amount)}',
                        maxLines: 1,
                        style: TextStyle(
                          color: isIncome
                              ? context.life.income
                              : context.life.expense,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      key: ValueKey('edit-finance-${tx.id}'),
                      tooltip: 'Editar transação: ${tx.title}',
                      icon: Icon(
                        Icons.edit_outlined,
                        color: context.life.subtle(Colors.white54),
                        size: 19,
                      ),
                      onPressed: () => onEdit!(tx),
                    ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 38,
                      minHeight: 42,
                    ),
                    padding: const EdgeInsets.only(left: 6),
                    tooltip: 'Excluir transação',
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: context.life.subtle(Colors.white30),
                      size: 19,
                    ),
                    onPressed: () => onDelete(tx),
                  ),
                ],
              ),
            ),
          );
        }, childCount: transactions.length),
      ),
    );
  }
}

// ============================================================================
// ESTADO VAZIO
// ============================================================================

class _EmptyTransactions extends StatelessWidget {
  final bool filtered;

  const _EmptyTransactions({this.filtered = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: context.life.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.life.text.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: context.life.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              filtered
                  ? Icons.filter_alt_off_outlined
                  : Icons.receipt_long_outlined,
              color: context.life.accent,
              size: 24,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            filtered
                ? 'Nenhuma movimentação encontrada.'
                : 'Nenhuma transação ainda',
            style: TextStyle(
              color: context.life.text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            filtered
                ? 'Ajuste os filtros para ver outras transações.'
                : 'Adicione sua primeira movimentação para começar.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.life.subtle(Colors.white38),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TIPO DE TRANSAÇÃO
// ============================================================================

class _TransactionTypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  const _TransactionTypeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 50,
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.10)
                : context.life.surface(const Color(0xFF0B1020)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? color.withValues(alpha: 0.55)
                  : context.life.text.withValues(alpha: 0.07),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: selected ? color : context.life.subtle(Colors.white38),
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected ? color : context.life.subtle(Colors.white60),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
