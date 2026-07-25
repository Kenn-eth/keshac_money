import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Auth + profile bootstrap over Supabase.
///
/// Uses email + password as the interim credential type. The eventual Termii
/// phone-OTP flow will land as new methods on this class; presentation only
/// depends on the [signUp]/[signIn]/[signOut] surface.
class AuthService {
  AuthService(this._client);

  final SupabaseClient _client;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  /// Persist the just-completed guest diagnostic against the newly-signed-in
  /// user. Also flips `profiles.onboarding_completed` so subsequent launches
  /// route straight to the dashboard.
  Future<void> saveGuestDiagnostic({
    required DiagnosticResult result,
    Map<String, dynamic> answers = const {},
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;

    await _client.from('diagnostic_sessions').insert({
      'profile_id': uid,
      'answers': answers,
      'composite_score': result.composite,
      'pillar_scores': {
        for (final e in result.pillarScores.entries) e.key.name: e.value,
      },
      'insights': [
        for (final i in result.insights)
          {'pillar': i.pillar.name, 'text': i.text},
      ],
    });

    await _client
        .from('profiles')
        .update({'onboarding_completed': true})
        .eq('id', uid);
  }
}
