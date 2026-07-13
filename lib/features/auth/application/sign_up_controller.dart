import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/features/auth/domain/auth_providers.dart';
import 'package:moneta/features/onboarding/application/onboarding_controller.dart';

enum AuthMode { signUp, signIn }

class AuthFormState {
  const AuthFormState({
    this.mode = AuthMode.signUp,
    this.submitting = false,
    this.error,
  });

  final AuthMode mode;
  final bool submitting;
  final String? error;

  AuthFormState copyWith({
    AuthMode? mode,
    bool? submitting,
    String? error,
    bool clearError = false,
  }) {
    return AuthFormState(
      mode: mode ?? this.mode,
      submitting: submitting ?? this.submitting,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthFormController extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  void setMode(AuthMode mode) => state = AuthFormState(mode: mode);

  Future<bool> submit({
    required String email,
    required String password,
    String? fullName,
  }) async {
    state = state.copyWith(submitting: true, clearError: true);
    final service = ref.read(authServiceProvider);
    try {
      if (state.mode == AuthMode.signUp) {
        await service.signUp(
          email: email,
          password: password,
          fullName: fullName ?? '',
        );
        final onboarding = ref.read(onboardingControllerProvider);
        if (onboarding.result != null) {
          await service.saveGuestDiagnostic(
            result: onboarding.result!,
            answers: onboarding.answers,
          );
        }
      } else {
        await service.signIn(email: email, password: password);
      }
      state = state.copyWith(submitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(submitting: false, error: e.toString());
      return false;
    }
  }
}

final authFormControllerProvider =
    NotifierProvider<AuthFormController, AuthFormState>(AuthFormController.new);
