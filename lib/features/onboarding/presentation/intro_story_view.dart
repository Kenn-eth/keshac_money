import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';

/// A WhatsApp-status-style intro that plays before the guest diagnostic.
///
/// Four full-bleed slides auto-advance every [_slideDuration]. The screen is
/// split into three tap zones: the left third moves back, the right third
/// moves forward, and the middle third pauses (tap again to resume) the
/// current slide. When the last slide completes (or the user hits Skip)
/// [onDone] is called.
class IntroStoryView extends StatefulWidget {
  const IntroStoryView({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroStoryView> createState() => _IntroStoryViewState();
}

class _IntroStoryViewState extends State<IntroStoryView>
    with SingleTickerProviderStateMixin {
  static const Duration _slideDuration = Duration(seconds: 5);

  int _index = 0;
  bool _paused = false;
  late final AnimationController _progress;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: _slideDuration)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _next();
      })
      ..forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _next() {
    if (_index >= _slides.length - 1) {
      widget.onDone();
      return;
    }
    setState(() {
      _index += 1;
      _paused = false;
    });
    _progress
      ..reset()
      ..forward();
  }

  void _prev() {
    setState(() {
      if (_index > 0) _index -= 1;
      _paused = false;
    });
    _progress
      ..reset()
      ..forward();
  }

  /// Middle-zone tap: freezes the current slide's progress in place, or
  /// resumes it from where it left off.
  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _progress.stop();
    } else {
      _progress.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_index];
    final t = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: slide.background,
      body: Stack(
        children: [
          // 1. Background band + placeholder image slot.
          //    When real artwork arrives, drop an Image.asset(..., fit: cover)
          //    into the Center child in place of the icon.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    slide.background,
                    slide.background,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
              child: Center(
                child: Icon(slide.icon, size: 140, color: slide.accent),
              ),
            ),
          ),

          // 2. Tap zones: left third = back, middle third = pause/resume,
          //    right third = forward. Nav zones use onTapDown so they fire on
          //    finger-down (no wait for lift) and feel instant; the middle
          //    uses onTap so a pause toggle needs a deliberate lift.
          Row(
            children: [
              Expanded(
                flex: 3,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => _prev(),
                ),
              ),
              Expanded(
                flex: 4,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _togglePause,
                ),
              ),
              Expanded(
                flex: 3,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => _next(),
                ),
              ),
            ],
          ),

          // 2b. Paused indicator — a small pill that fades in while the middle
          //     zone has the slide held. IgnorePointer so it never eats a tap.
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: AnimatedOpacity(
                  opacity: _paused ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 150),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.pause,
                      color: AppColors.onBrand,
                      size: 36,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 3. Bottom copy — sits above tap zones but ignores pointer so the
          //    tap zones still register.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xxxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        slide.title,
                        style: t.displaySmall?.copyWith(
                          color: AppColors.onBrand,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        slide.subtext,
                        style: t.bodyLarge?.copyWith(
                          color: AppColors.onBrand.withValues(alpha: 0.9),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 4. Top strip — progress bars + Skip. IgnorePointer on the whole
          //    strip except the Skip button so taps in the progress-bar row
          //    or the empty gutter fall through to the tap zones.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IgnorePointer(
                      child: Row(
                        children: List.generate(_slides.length, (i) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i == _slides.length - 1 ? 0 : 4,
                              ),
                              child: _ProgressBar(
                                controller: _progress,
                                filled: i < _index,
                                active: i == _index,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: widget.onDone,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.onBrand,
                        ),
                        child: const Text('Skip'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.controller,
    required this.filled,
    required this.active,
  });

  final AnimationController controller;
  final bool filled;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final value = filled ? 1.0 : (active ? controller.value : 0.0);
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 3,
            backgroundColor: AppColors.onBrand.withValues(alpha: 0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.onBrand),
          ),
        );
      },
    );
  }
}

class _IntroSlide {
  const _IntroSlide({
    required this.title,
    required this.subtext,
    required this.background,
    required this.accent,
    required this.icon,
  });

  final String title;
  final String subtext;
  final Color background;
  final Color accent;
  final IconData icon;
}

const List<_IntroSlide> _slides = [
  _IntroSlide(
    title: 'You too can be wealthy.',
    subtext:
        "It doesn't matter what your income is now — we'll help you climb "
        'the prosperity ladder.',
    background: AppColors.brand,
    accent: AppColors.brandLight,
    icon: Icons.trending_up,
  ),
  _IntroSlide(
    title: 'What is not measured cannot be managed.',
    subtext: 'Track your spending, discover the loopholes, and sit up tight.',
    background: AppColors.amber,
    accent: AppColors.amberLight,
    icon: Icons.query_stats,
  ),
  _IntroSlide(
    title: 'This is personal.',
    subtext: 'No matter where you are in career or in life. A personal '
        'financial analytics just for you.',
    background: AppColors.dark,
    accent: AppColors.brandLight,
    icon: Icons.person_outline,
  ),
  _IntroSlide(
    title: 'Understand what is really happening.',
    subtext: 'Learn basic finance in a Nigerian context. Stay in tune with '
        'the beats.',
    background: AppColors.brand,
    accent: AppColors.amberLight,
    icon: Icons.menu_book_outlined,
  ),
];
