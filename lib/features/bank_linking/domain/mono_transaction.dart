/// Debit (money out) or credit (money in).
enum MonoTxnType { debit, credit }

/// A single bank transaction as returned by Mono's
/// `/accounts/:id/transactions` endpoint, normalised for use in the app.
///
/// Mono returns [amount] and [balance] in **kobo**; we store them in **naira**
/// (major units) to match the rest of the app. [balance] and [category] are
/// frequently `null` in real Mono data, so nothing downstream may depend on
/// them — the engine reconstructs cash flow from the debit/credit stream and
/// categorises from [narration] itself.
class MonoTransaction {
  const MonoTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.narration,
    required this.date,
    this.balance,
    this.category,
  });

  final String id;
  final MonoTxnType type;

  /// Naira, major units (positive for both debits and credits).
  final double amount;
  final String narration;
  final DateTime date;

  /// Running balance in naira, or null (Mono often omits it).
  final double? balance;

  /// Mono-provided category, or null (usually null — we categorise ourselves).
  final String? category;

  bool get isCredit => type == MonoTxnType.credit;
  bool get isDebit => type == MonoTxnType.debit;

  /// Parses one transaction object from a Mono API response, converting the
  /// kobo amounts to naira.
  factory MonoTransaction.fromJson(Map<String, dynamic> json) {
    final rawBalance = json['balance'];
    return MonoTransaction(
      id: json['id'] as String,
      type: (json['type'] as String?) == 'credit'
          ? MonoTxnType.credit
          : MonoTxnType.debit,
      amount: (json['amount'] as num).toDouble() / 100.0,
      narration: json['narration'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      balance:
          rawBalance == null ? null : (rawBalance as num).toDouble() / 100.0,
      category: json['category'] as String?,
    );
  }

  /// Convenience for building mock/test data directly in naira (skips the
  /// kobo conversion that [fromJson] performs on real Mono payloads).
  factory MonoTransaction.naira({
    required String id,
    required MonoTxnType type,
    required double amount,
    required String narration,
    required DateTime date,
  }) {
    return MonoTransaction(
      id: id,
      type: type,
      amount: amount,
      narration: narration,
      date: date,
    );
  }
}
