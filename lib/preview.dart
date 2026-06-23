import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/app/theme/app_theme.dart';

/// Standalone entrypoint that renders Moneta's design system — the colours,
/// typography, and themed components that exist today — with NO backend setup
/// (it never touches Supabase / Mono / dotenv). Run it directly:
///
///   flutter run -t lib/preview.dart -d chrome
void main() => runApp(const _PreviewApp());

class _PreviewApp extends StatefulWidget {
  const _PreviewApp();

  @override
  State<_PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<_PreviewApp> {
  ThemeMode _mode = ThemeMode.light;

  void _toggle() => setState(() {
        _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
      });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Moneta — design preview',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _mode,
      home: PreviewScreen(onToggleTheme: _toggle),
    );
  }
}

/// The design-system showcase. Public so it can be rendered both by the web
/// preview entrypoint and by the golden test that captures it to a PNG.
class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moneta — design system'),
        actions: [
          IconButton(
            onPressed: onToggleTheme,
            icon: const Icon(Icons.brightness_6_outlined),
            tooltip: 'Toggle light / dark',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: const [
          _Section(title: 'Colours', child: _Swatches()),
          _Section(title: 'Typography', child: _TypeScale()),
          _Section(title: 'Components', child: _Components()),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        child,
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches();

  static const List<({String name, Color color, String hex})> _tokens = [
    (name: 'brand', color: AppColors.brand, hex: '#1E5E41'),
    (name: 'brandLight', color: AppColors.brandLight, hex: '#E8F5ED'),
    (name: 'amber', color: AppColors.amber, hex: '#C4861A'),
    (name: 'amberLight', color: AppColors.amberLight, hex: '#FDF0DC'),
    (name: 'dark', color: AppColors.dark, hex: '#1A1D1B'),
    (name: 'offWhite', color: AppColors.offWhite, hex: '#F7F5F0'),
    (name: 'negative', color: AppColors.negative, hex: '#B3261E'),
  ];

  @override
  Widget build(BuildContext context) {
    final caption = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final token in _tokens)
          SizedBox(
            width: 96,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 64,
                  decoration: BoxDecoration(
                    color: token.color,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(token.name, style: caption),
                Text(token.hex, style: caption),
              ],
            ),
          ),
      ],
    );
  }
}

class _TypeScale extends StatelessWidget {
  const _TypeScale();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final roles = <(String, TextStyle?)>[
      ('displaySmall · 63', t.displaySmall),
      ('headlineMedium', t.headlineMedium),
      ('titleLarge', t.titleLarge),
      ('titleMedium', t.titleMedium),
      ('bodyLarge', t.bodyLarge),
      ('bodyMedium', t.bodyMedium),
      ('labelLarge', t.labelLarge),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, style) in roles)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: t.labelMedium),
                Text('Know your money', style: style),
              ],
            ),
          ),
      ],
    );
  }
}

class _Components extends StatelessWidget {
  const _Components();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: () {},
          child: const Text('Import automatically'),
        ),
        const SizedBox(height: AppSpacing.md),
        const TextField(
          decoration: InputDecoration(hintText: 'Amount', prefixText: '₦ '),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.brandLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              'You just crossed ₦100,000 in savings. '
              "That's three months of emergency cover.",
              style: t.bodyMedium?.copyWith(color: AppColors.brand),
            ),
          ),
        ),
      ],
    );
  }
}
