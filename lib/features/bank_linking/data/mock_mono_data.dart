import 'package:moneta/features/bank_linking/domain/mono_transaction.dart';

/// A simulated linked bank account plus its transaction history — stands in for
/// a real Mono connection until the live integration is wired.
class MockMonoAccount {
  const MockMonoAccount({
    required this.id,
    required this.bankName,
    required this.maskedNumber,
    required this.label,
    required this.transactions,
  });

  final String id;
  final String bankName;
  final String maskedNumber;

  /// Which ladder archetype this account illustrates (for demo/testing).
  final String label;
  final List<MonoTransaction> transactions;
}

/// Builds realistic ~3-month transaction histories for each rung of the ladder.
///
/// TODO(backend): replace with the real Mono `/accounts/:id/transactions`
/// fetch. The engine already parses that exact shape via
/// [MonoTransaction.fromJson]; only the source of the list changes.
abstract final class MockMonoData {
  /// The account used by the guest connect-bank flow. A salary earner with a
  /// side hustle whose income is being swallowed by loan-app repayments — the
  /// case the diagnosis narrative was written to expose.
  static MockMonoAccount get defaultAccount => trappedHustler;

  static List<MockMonoAccount> get all => [
        trappedHustler,
        survivingEarner,
        stabilizingSaver,
        buildingSaver,
        compoundingInvestor,
      ];

  static final MockMonoAccount trappedHustler = MockMonoAccount(
    id: 'acct_trapped',
    bankName: 'Access Bank',
    maskedNumber: '••••3021',
    label: 'Bleeding — loan cycle',
    transactions: (_Gen()
          ..monthly(day: 28, credit: 95000, narration: 'SALARY PAYMENT - ACME LTD')
          ..monthly(day: 6, credit: 35000, narration: 'Transfer from side gig client')
          ..monthly(day: 19, credit: 28000, narration: 'POS settlement - side business')
          // Loan-app churn: borrow, then repay more.
          ..monthly(day: 3, credit: 40000, narration: 'FAIRMONEY LOAN DISBURSEMENT')
          ..monthly(day: 15, credit: 35000, narration: 'BRANCH LOAN DISBURSEMENT')
          ..monthly(day: 12, debit: 48000, narration: 'FAIRMONEY LOAN REPAYMENT')
          ..monthly(day: 24, debit: 42000, narration: 'BRANCH REPAYMENT auto-debit')
          ..monthly(day: 1, debit: 60000, narration: 'RENT CONTRIBUTION')
          ..weekly(debit: 4500, narration: 'BOLT RIDE')
          ..weekly(debit: 5000, narration: 'AirtimeMTN VTU data bundle')
          ..weekly(debit: 6000, narration: 'Chowdeck food order')
          ..monthly(day: 9, debit: 3500, narration: 'IKEJA ELECTRIC token')
          ..monthly(day: 20, debit: 1050, narration: 'SMS ALERT charge + VAT'))
        .done(),
  );

  static final MockMonoAccount survivingEarner = MockMonoAccount(
    id: 'acct_surviving',
    bankName: 'GTBank',
    maskedNumber: '••••7744',
    label: 'Surviving — break-even',
    transactions: (_Gen()
          ..monthly(day: 27, credit: 135000, narration: 'SALARY - PAYROLL')
          ..monthly(day: 2, debit: 55000, narration: 'RENT')
          ..monthly(day: 14, credit: 18000, narration: 'CARBON LOAN DISBURSEMENT')
          ..monthly(day: 22, debit: 20000, narration: 'CARBON LOAN REPAYMENT')
          ..weekly(debit: 4000, narration: 'BOLT transport')
          ..weekly(debit: 4000, narration: 'Airtime & data MTN')
          ..weekly(debit: 5500, narration: 'Shoprite groceries')
          ..monthly(day: 8, debit: 6500, narration: 'DSTV subscription')
          ..monthly(day: 18, debit: 4000, narration: 'EKO ELECTRIC'))
        .done(),
  );

  static final MockMonoAccount stabilizingSaver = MockMonoAccount(
    id: 'acct_stabilizing',
    bankName: 'Kuda',
    maskedNumber: '••••5510',
    label: 'Stabilizing — buffer forming',
    transactions: (_Gen()
          ..monthly(day: 26, credit: 185000, narration: 'SALARY CREDIT')
          ..monthly(day: 10, credit: 30000, narration: 'Freelance payment - client')
          ..monthly(day: 27, debit: 25000, narration: 'PIGGYVEST autosave')
          ..monthly(day: 2, debit: 70000, narration: 'RENT')
          ..weekly(debit: 3500, narration: 'Uber')
          ..weekly(debit: 4000, narration: 'Airtime/data')
          ..weekly(debit: 8000, narration: 'SPAR supermarket')
          ..weekly(debit: 6000, narration: 'Chowdeck food order')
          ..monthly(day: 15, debit: 18000, narration: 'Jumia shopping')
          ..monthly(day: 8, debit: 6500, narration: 'GOTV + internet'))
        .done(),
  );

  static final MockMonoAccount buildingSaver = MockMonoAccount(
    id: 'acct_building',
    bankName: 'Zenith Bank',
    maskedNumber: '••••2288',
    label: 'Building — consistent surplus',
    transactions: (_Gen()
          ..monthly(day: 25, credit: 320000, narration: 'SALARY PAYMENT')
          ..monthly(day: 12, credit: 65000, narration: 'Consulting side income')
          ..monthly(day: 26, debit: 80000, narration: 'PIGGYVEST target savings')
          ..monthly(day: 26, debit: 40000, narration: 'COWRYWISE investment plan')
          ..monthly(day: 3, debit: 95000, narration: 'RENT')
          ..weekly(debit: 4000, narration: 'Transport')
          ..weekly(debit: 4000, narration: 'Data')
          ..weekly(debit: 8000, narration: 'Groceries market')
          ..monthly(day: 7, debit: 12000, narration: 'DSTV + utilities'))
        .done(),
  );

  static final MockMonoAccount compoundingInvestor = MockMonoAccount(
    id: 'acct_compounding',
    bankName: 'Stanbic IBTC',
    maskedNumber: '••••9001',
    label: 'Compounding — money working',
    transactions: (_Gen()
          ..monthly(day: 25, credit: 620000, narration: 'SALARY - EXEC PAYROLL')
          ..monthly(day: 11, credit: 180000, narration: 'Agency retainer - side business')
          ..monthly(day: 16, credit: 90000, narration: 'Rental income tenant transfer')
          ..monthly(day: 26, debit: 200000, narration: 'RISEVEST dollar investment')
          ..monthly(day: 26, debit: 120000, narration: 'COWRYWISE plan')
          ..monthly(day: 27, debit: 80000, narration: 'PIGGYVEST safelock')
          ..monthly(day: 3, debit: 150000, narration: 'RENT / service charge')
          ..weekly(debit: 6000, narration: 'Transport & fuel')
          ..weekly(debit: 10000, narration: 'Dining out')
          ..monthly(day: 7, debit: 25000, narration: 'Utilities & subscriptions'))
        .done(),
  );
}

/// Small builder that lays down recurring monthly and weekly transactions over
/// a rolling ~3-month window ending today.
class _Gen {
  final List<MonoTransaction> _txns = [];
  int _seq = 0;
  static const int _months = 3;

  DateTime get _now => DateTime.now();

  void monthly({
    required int day,
    double? credit,
    double? debit,
    required String narration,
  }) {
    for (var m = 0; m < _months; m++) {
      final base = DateTime(_now.year, _now.month - m, 1);
      final date = DateTime(base.year, base.month, day, 9);
      if (date.isAfter(_now)) continue;
      _add(date, credit: credit, debit: debit, narration: narration);
    }
  }

  void weekly({double? credit, double? debit, required String narration}) {
    final start = _now.subtract(const Duration(days: _months * 30));
    for (var d = start;
        d.isBefore(_now);
        d = d.add(const Duration(days: 7))) {
      _add(d, credit: credit, debit: debit, narration: narration);
    }
  }

  void _add(
    DateTime date, {
    double? credit,
    double? debit,
    required String narration,
  }) {
    final isCredit = credit != null;
    _txns.add(MonoTransaction.naira(
      id: 'mock_${_seq++}',
      type: isCredit ? MonoTxnType.credit : MonoTxnType.debit,
      amount: isCredit ? credit : (debit ?? 0),
      narration: narration,
      date: date,
    ));
  }

  List<MonoTransaction> done() => _txns;
}
