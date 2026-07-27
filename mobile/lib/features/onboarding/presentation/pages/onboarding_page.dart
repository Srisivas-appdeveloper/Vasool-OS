import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/onboarding/onboarding_controller.dart';
import 'package:vasool_os/features/onboarding/presentation/widgets/onboarding_illustration.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

typedef _Slide = ({
  IconData primaryIcon,
  IconData accentIcon,
  List<Color> gradient,
  String title,
  String subtitle,
});

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<_Slide> _slides(AppLocalizations strings) => <_Slide>[
    (
      primaryIcon: Icons.people_alt_rounded,
      accentIcon: Icons.badge_rounded,
      gradient: const <Color>[Color(0xFF34D399), Color(0xFF059669)],
      title: strings.onboardingSlideCustomersTitle,
      subtitle: strings.onboardingSlideCustomersSubtitle,
    ),
    (
      primaryIcon: Icons.smartphone_rounded,
      accentIcon: Icons.currency_rupee_rounded,
      gradient: const <Color>[Color(0xFF60A5FA), Color(0xFF2563EB)],
      title: strings.onboardingSlide1Title,
      subtitle: strings.onboardingSlide1Subtitle,
    ),
    (
      primaryIcon: Icons.cloud_done_rounded,
      accentIcon: Icons.lock_rounded,
      gradient: const <Color>[Color(0xFFA78BFA), Color(0xFF7C3AED)],
      title: strings.onboardingSlide3Title,
      subtitle: strings.onboardingSlide3Subtitle,
    ),
    (
      primaryIcon: Icons.insights_rounded,
      accentIcon: Icons.trending_up_rounded,
      gradient: const <Color>[Color(0xFF818CF8), Color(0xFF4F46E5)],
      title: strings.onboardingSlide2Title,
      subtitle: strings.onboardingSlide2Subtitle,
    ),
    (
      primaryIcon: Icons.rocket_launch_rounded,
      accentIcon: Icons.check_circle_rounded,
      gradient: const <Color>[Color(0xFFFBBF24), Color(0xFFEA580C)],
      title: strings.onboardingSlideReadyTitle,
      subtitle: strings.onboardingSlideReadySubtitle,
    ),
  ];

  void _complete() {
    unawaited(ref.read(onboardingCompletedProvider.notifier).complete());
  }

  void _next(int slideCount) {
    if (_page == slideCount - 1) {
      _complete();
      return;
    }
    unawaited(
      _pageController.nextPage(
        duration: AppDurations.standard,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final List<_Slide> slides = _slides(strings);
    final bool isLast = _page == slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SizedBox(
              height: 48,
              child: Align(
                alignment: Alignment.topRight,
                child: isLast
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: TextButton(
                          onPressed: _complete,
                          child: Text(strings.onboardingSkip),
                        ),
                      ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (int index) => setState(() => _page = index),
                itemBuilder: (BuildContext context, int index) =>
                    AnimatedBuilder(
                      animation: _pageController,
                      builder: (BuildContext context, Widget? child) {
                        double delta = (_page - index).toDouble();
                        if (_pageController.position.haveDimensions) {
                          delta = (_pageController.page ?? _page.toDouble()) - index;
                        }
                        final double proximity = (1 - delta.abs()).clamp(0.0, 1.0);
                        return Opacity(
                          opacity: proximity,
                          child: Transform.translate(
                            offset: Offset(delta * 32, 0),
                            child: Transform.scale(
                              scale: 0.92 + (0.08 * proximity),
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: _OnboardingSlideView(slide: slides[index]),
                    ),
              ),
            ),
            Semantics(
              label: strings.onboardingStepLabel(_page + 1, slides.length),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List<Widget>.generate(slides.length, (int i) {
                    final bool active = i == _page;
                    final ColorScheme colors = Theme.of(context).colorScheme;
                    return AnimatedContainer(
                      duration: AppDurations.standard,
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: active ? 24 : 8,
                      decoration: BoxDecoration(
                        color: active
                            ? colors.primary
                            : colors.primary.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppPrimaryButton(
                label: isLast ? strings.onboardingGetStarted : strings.onboardingNext,
                onPressed: () => _next(slides.length),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(height: AppSpacing.xl),
            OnboardingIllustration(
              gradientColors: slide.gradient,
              primaryIcon: slide.primaryIcon,
              accentIcon: slide.accentIcon,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              slide.title,
              textAlign: TextAlign.center,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              slide.subtitle,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
