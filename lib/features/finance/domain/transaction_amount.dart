/// Converts a persisted major-unit amount at the boundary of financial sums.
/// Local inputs and Mercado use currency with two decimal places.
int transactionAmountInCents(num amount) {
  final cents = amount * 100;
  if (!cents.isFinite || cents.abs() > 9007199254740991) {
    throw const FormatException('Valor monetário inválido.');
  }
  return cents.round();
}

typedef TransactionTotalsInCents = ({int income, int expense, int count});

TransactionTotalsInCents totalTransactionsInCents(
  Iterable<({String type, num amount})> transactions,
) {
  var income = 0;
  var expense = 0;
  var count = 0;
  for (final transaction in transactions) {
    switch (transaction.type) {
      case 'income':
        income += transactionAmountInCents(transaction.amount);
        count++;
      case 'expense':
        expense += transactionAmountInCents(transaction.amount);
        count++;
      // Older non-ledger types remain excluded by the Finance rules.
    }
  }
  return (income: income, expense: expense, count: count);
}
