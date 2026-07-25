import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';

/// A bite-size finance lesson.
class LearnTopic {
  const LearnTopic({
    required this.title,
    required this.blurb,
    required this.minutes,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String blurb;
  final int minutes;
  final IconData icon;
  final Color accent;
}

/// The curated Learn library — plain-language, Nigeria-first finance topics.
///
/// This is real editorial content; tapping a topic opens the reader (wired
/// later). Grouped loosely to mirror the five health pillars.
const List<LearnTopic> learnTopics = [
  LearnTopic(
    title: 'Spot a predatory loan app',
    blurb: 'How to read the real APR behind "small small" loan offers and '
        'avoid the debt spiral.',
    minutes: 4,
    icon: Icons.warning_amber_rounded,
    accent: AppColors.negative,
  ),
  LearnTopic(
    title: 'Build an emergency fund on an irregular income',
    blurb: 'A practical way to save when money comes in bursts, not a steady '
        'salary.',
    minutes: 6,
    icon: Icons.savings_outlined,
    accent: AppColors.brand,
  ),
  LearnTopic(
    title: 'Beating naira inflation',
    blurb: 'Why cash under the mattress loses value, and safer places to keep '
        'savings that grow.',
    minutes: 5,
    icon: Icons.trending_up,
    accent: AppColors.amber,
  ),
  LearnTopic(
    title: 'The 50/30/20 rule, Nigerian edition',
    blurb: 'A simple budget split adapted for Lagos rent, transport, and '
        'black-tax realities.',
    minutes: 5,
    icon: Icons.pie_chart_outline,
    accent: AppColors.brand,
  ),
  LearnTopic(
    title: 'Ajo, esusu & modern savings',
    blurb: 'How traditional thrift systems compare with apps and bank savings '
        'plans.',
    minutes: 7,
    icon: Icons.groups_outlined,
    accent: AppColors.amber,
  ),
  LearnTopic(
    title: 'Growing multiple income streams',
    blurb: 'Turning side hustles into stable, diversified earnings you can '
        'plan around.',
    minutes: 6,
    icon: Icons.workspace_premium_outlined,
    accent: AppColors.brand,
  ),
];
