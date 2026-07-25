import 'package:moneta/core/constants/pillars.dart';

/// The role an intervention plays right now. Exactly one [primary] is surfaced
/// prominently at a time; the rest provide context and protection.
enum InterventionKind {
  /// The one thing that would move the needle most right now.
  primary('Do this first'),

  /// Active protection against sliding backwards.
  guardrail('Watch out'),

  /// Something already going well — keep visible, don't nag.
  habit('Keep it up'),

  /// A next-level move, gated on readiness.
  opportunity('When you\'re ready');

  const InterventionKind(this.heading);
  final String heading;
}

/// A single recommendation, framed as language that lands rather than a bare
/// rule.
class Intervention {
  const Intervention({
    required this.kind,
    required this.title,
    required this.body,
    this.pillar,
  });

  final InterventionKind kind;
  final String title;
  final String body;
  final Pillar? pillar;
}
