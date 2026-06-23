import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';

/// First screen of the guest diagnostic — trust-first, no sign-up.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(flex: 2),
              Text('Moneta', style: t.titleLarge?.copyWith(color: AppColors.brand)),
              const SizedBox(height: AppSpacing.xxl),
              Text('Know your money.', style: t.displaySmall),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Answer 10 quick questions and get your financial health score '
                '— in about two minutes.',
                style: t.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const _TrustPoint(text: 'No sign-up needed to see your score'),
              const _TrustPoint(text: 'No bank details, no account access'),
              const _TrustPoint(text: 'Built for Nigerian money realities'),
              const Spacer(flex: 3),
              FilledButton(
                onPressed: onStart,
                child: const Text('Check my score'),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Text(
                  'Free. Nothing to install.',
                  style: t.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustPoint extends StatelessWidget {
  const _TrustPoint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 20, color: AppColors.brand),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
