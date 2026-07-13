import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/core/supabase/supabase_providers.dart';
import 'package:moneta/features/auth/domain/auth_providers.dart';

final _latestDiagnosticProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final uid = client.auth.currentUser?.id;
  if (uid == null) return null;
  final rows = await client
      .from('diagnostic_sessions')
      .select('composite_score,pillar_scores,created_at')
      .eq('profile_id', uid)
      .order('created_at', ascending: false)
      .limit(1);
  if (rows.isEmpty) return null;
  return rows.first;
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final asyncDiagnostic = ref.watch(_latestDiagnosticProvider);
    final name =
        user?.userMetadata?['full_name'] as String? ?? user?.email ?? 'friend';
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Moneta'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome, $name', style: t.headlineSmall),
              const SizedBox(height: AppSpacing.xl),
              asyncDiagnostic.when(
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text('Could not load your score: $e'),
                data: (row) {
                  if (row == null) {
                    return Text('No saved score yet.', style: t.bodyLarge);
                  }
                  return Text(
                    'Latest health score: ${row["composite_score"]}/100',
                    style: t.titleLarge,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'This is a placeholder home. The dashboard is coming soon.',
                style: t.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
