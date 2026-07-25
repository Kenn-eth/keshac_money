import 'package:moneta/features/bank_linking/domain/mono_transaction.dart';

/// What a transaction represents, inferred from its narration. Mono's own
/// `category` field is almost always null, so this is where categorisation
/// actually happens.
enum TxnCategory {
  salary('Salary & wages'),
  sideHustle('Side hustle'),
  loanInflow('Loan received'),
  loanRepayment('Loan repayment'),
  savings('Savings & investing'),
  airtimeData('Airtime & data'),
  transport('Transport & fuel'),
  food('Food & eating out'),
  shopping('Shopping'),
  bills('Bills & utilities'),
  cash('Cash & ATM'),
  fees('Bank charges'),
  transfer('Transfers'),
  other('Other');

  const TxnCategory(this.label);
  final String label;

  /// True for categories that represent discretionary (non-essential) spend.
  bool get isDiscretionary =>
      this == TxnCategory.food ||
      this == TxnCategory.shopping ||
      this == TxnCategory.airtimeData;
}

/// Nigeria-aware narration categoriser.
///
/// Order matters: more specific / higher-signal rules (loan apps, savings
/// platforms) are checked before generic ones (plain transfers). Keyword lists
/// favour recall — the downstream engine tolerates the occasional miscategorised
/// transaction because it works on aggregates, not individual rows.
abstract final class TransactionCategorizer {
  static TxnCategory categorize(MonoTransaction txn) {
    final n = txn.narration.toLowerCase();
    final credit = txn.isCredit;

    // --- Debt: loan apps & lenders (either direction) --------------------
    if (_containsAny(n, _loanApps) || _containsAny(n, _loanWords)) {
      return credit ? TxnCategory.loanInflow : TxnCategory.loanRepayment;
    }

    // --- Savings & investing platforms -----------------------------------
    if (_containsAny(n, _savingsWords)) return TxnCategory.savings;

    // --- Income ----------------------------------------------------------
    if (credit && _containsAny(n, _salaryWords)) return TxnCategory.salary;

    // --- Spend categories (debits, but keyword-driven) -------------------
    if (_containsAny(n, _airtimeWords)) return TxnCategory.airtimeData;
    if (_containsAny(n, _transportWords)) return TxnCategory.transport;
    if (_containsAny(n, _foodWords)) return TxnCategory.food;
    if (_containsAny(n, _billsWords)) return TxnCategory.bills;
    if (_containsAny(n, _shoppingWords)) return TxnCategory.shopping;
    if (_containsAny(n, _cashWords)) return TxnCategory.cash;
    if (_containsAny(n, _feeWords)) return TxnCategory.fees;

    // --- Fallbacks -------------------------------------------------------
    // An unlabelled credit that isn't salary is treated as side-hustle /
    // other income; an unlabelled debit is a generic transfer.
    if (credit) return TxnCategory.sideHustle;
    if (_containsAny(n, _transferWords)) return TxnCategory.transfer;
    return TxnCategory.other;
  }

  static bool _containsAny(String haystack, List<String> needles) {
    for (final needle in needles) {
      if (haystack.contains(needle)) return true;
    }
    return false;
  }

  static const _loanApps = [
    'fairmoney', 'branch', 'carbon', 'palmcredit', 'palmpay loan', 'renmoney',
    'aella', 'quickcheck', 'sokoloan', 'kwikcash', 'easycredit', 'migo',
    'okash', 'opay loan', 'creditville', 'specta', 'newcredit', 'fastloan',
    'lcredit', 'nairaloan', 'kuda overdraft',
  ];
  static const _loanWords = ['loan', 'lend', 'borrow', 'repayment', 'advance'];
  static const _savingsWords = [
    'piggyvest', 'piggy', 'cowrywise', 'risevest', 'rise ', 'chaka', 'bamboo',
    'trove', 'fixed deposit', 'target save', 'safelock', 'savings', 'vault',
    'ajo', 'esusu', 'invest',
  ];
  static const _salaryWords = [
    'salary', 'sal ', 'payroll', 'wages', 'stipend', 'staff pay', 'remuneration',
  ];
  static const _airtimeWords = [
    'airtime', 'data', 'recharge', 'vtu', 'mtn', 'glo ', 'airtel', '9mobile',
    'etisalat',
  ];
  static const _transportWords = [
    'bolt', 'uber', 'brt', 'transport', 'fuel', 'filling', 'nnpc', 'petrol',
    'total energies', 'ardova', 'rider',
  ];
  static const _foodWords = [
    'food', 'restaurant', 'eatery', 'kfc', 'dominos', 'chowdeck', 'glovo',
    'jumia food', 'chicken republic', 'the place', 'buka', 'canteen', 'bukka',
  ];
  static const _billsWords = [
    'dstv', 'gotv', 'startimes', 'phcn', 'ikeja electric', 'eko electric',
    'nepa', 'electricity', 'water', 'rent', 'waste', 'lawma', 'utility',
  ];
  static const _shoppingWords = [
    'jumia', 'konga', 'shoprite', 'market', 'store', 'boutique', 'shop',
    'spar', 'mall', 'supermarket',
  ];
  static const _cashWords = ['atm', 'withdrawal', 'cash wdl', 'cw ', 'cash'];
  static const _feeWords = [
    'charge', 'fee', 'vat', 'stamp duty', 'sms alert', 'maintenance', 'levy',
    'commission',
  ];
  static const _transferWords = ['transfer', 'trf', 'nip', 'to ', 'from '];
}
