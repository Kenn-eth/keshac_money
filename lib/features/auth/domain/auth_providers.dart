import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/core/supabase/supabase_providers.dart';
import 'package:moneta/features/auth/domain/auth_service.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.watch(supabaseClientProvider)),
);
