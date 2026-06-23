/// The five dimensions of the Moneta financial-health framework.
///
/// The composite score (0–100) is derived from these, and every insight and
/// recommendation traces back to one of them. The order matches the brief and
/// the `pillar` enum in the database. Keep these in sync with the scoring
/// Edge Function (`supabase/functions/calculate-health-score`).
enum Pillar {
  spend(
    'Spend',
    'Spending patterns, category concentration, essential vs discretionary.',
  ),
  save(
    'Save',
    'Savings rate, emergency-fund coverage (months), goal progress.',
  ),
  borrow(
    'Borrow',
    'Active debt, loan-app APRs, debt-to-income ratio.',
  ),
  earn(
    'Earn',
    'Income stability, income diversity, income trend.',
  ),
  plan(
    'Plan',
    'Active goals, tracking toward them, financial-literacy engagement.',
  );

  const Pillar(this.label, this.description);

  /// Human-readable name used in the UI (e.g. "Borrow").
  final String label;

  /// One-line explanation of what the pillar measures.
  final String description;
}
