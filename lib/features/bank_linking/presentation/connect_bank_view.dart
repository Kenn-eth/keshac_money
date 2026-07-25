import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';

/// The connect-your-bank screen. Framed to defuse the two fears Nigerians have
/// about linking accounts: that the app can move their money, or see their
/// password. We only *import* a read-only transaction history, secured by Mono.
///
/// TODO(backend): replace [onImport] with the real Mono Connect widget
/// (`mono_flutter`). On success, fetch transactions and run the engine on them
/// instead of the mock account.
class ConnectBankView extends StatelessWidget {
  const ConnectBankView({
    super.key,
    required this.onImport,
    required this.onSkip,
  });

  final VoidCallback onImport;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.brandLight,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: const Icon(Icons.account_balance,
                    size: 48, color: AppColors.brand),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Import your transactions', style: t.displaySmall),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Link your bank and we\'ll read your recent transaction history '
                'to diagnose your financial health — automatically, no forms to '
                'fill.',
                style: t.bodyLarge?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.xl),
              const _Assurance(
                icon: Icons.visibility_outlined,
                title: 'We can see your balance and history',
                body: 'Read-only — just enough to analyse your money.',
              ),
              const _Assurance(
                icon: Icons.lock_outline,
                title: 'We can never see your password',
                body: 'You log in through your bank, never through us.',
              ),
              const _Assurance(
                icon: Icons.block,
                title: 'We can never move your money',
                body: 'No transfers, no debits. It\'s impossible by design.',
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: onImport,
                icon: const Icon(Icons.link),
                label: const Text('Import transaction history'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: onSkip,
                  child: const Text('Not now'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Center(child: _SecuredByMono()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Assurance extends StatelessWidget {
  const _Assurance({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.brand, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.titleSmall),
                Text(body, style: t.bodySmall?.copyWith(color: muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SecuredByMono extends StatelessWidget {
  const _SecuredByMono();

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final t = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.shield_outlined, size: 16, color: muted),
        const SizedBox(width: AppSpacing.xs),
        Text('Secured by Mono', style: t.labelMedium?.copyWith(color: muted)),
      ],
    );
  }
}
