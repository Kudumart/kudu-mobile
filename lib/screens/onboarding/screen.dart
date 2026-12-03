import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/models/enums_and_extensions.dart';

class _OnboardingSlideData {
  final String image;
  final String title;
  final String subtitle;

  const _OnboardingSlideData({
    required this.image,
    required this.title,
    required this.subtitle,
  });
}

/// Clean, airy minimalist onboarding screen with custom 3D studio illustrations.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      image: AppUiImage.onboarding1,
      title: "Welcome to KuduMart!",
      subtitle:
          "Discover verified products from trusted sellers across Nigeria, delivered right to your door.",
    ),
    _OnboardingSlideData(
      image: AppUiImage.onboarding2,
      title: "Pay at Your Own Pace",
      subtitle:
          "Lock in items with a small deposit and complete your balance in flexible installment milestones.",
    ),
    _OnboardingSlideData(
      image: AppUiImage.onboarding3,
      title: "Buy, Bid & Sell Safely",
      subtitle:
          "Launch your storefront in minutes, join live auctions, and transact with full escrow protection.",
    ),
  ];

  final PageController _pageController = PageController(initialPage: 0);
  int _activeIndex = 0;

  bool get _isLastSlide => _activeIndex == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  void _handlePrimaryAction() {
    if (_isLastSlide) {
      const SignInScreenRoute().push(context);
      return;
    }
    _goToPage(_activeIndex + 1);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: KuduColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: KuduColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              // Clean minimal header: Brand logo + outlined Skip/Explore pill
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KuduSpacing.xl,
                  KuduSpacing.base,
                  KuduSpacing.xl,
                  KuduSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Hero(
                      tag: "kudu_logo",
                      child: Image.asset(
                        AppUiImage.kuduLogo,
                        height: 28,
                        fit: BoxFit.contain,
                      ),
                    ),
                    KuduPressable(
                      onTap: () => const HomeScreenRoute().go(context),
                      pressedScale: 0.94,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: KuduColors.surface,
                          borderRadius: KuduRadii.circular(KuduRadii.pill),
                          border: Border.all(
                            color: KuduColors.border,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Skip",
                              style: KuduTypography.labelMedium.copyWith(
                                color: KuduColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 11,
                              color: KuduColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Unified PageView: 3D illustration + centered clean title & subtitle
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _activeIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: KuduSpacing.xxl,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 300,
                                  maxHeight: 300,
                                ),
                                child: Image.asset(
                                  slide.image,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: KuduSpacing.lg),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: KuduTypography.displayMedium.copyWith(
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              color: KuduColors.ink,
                            ),
                          ),
                          const SizedBox(height: KuduSpacing.md),
                          Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: KuduTypography.bodyMedium.copyWith(
                              color: KuduColors.muted,
                              height: 1.55,
                            ),
                          ),
                          const SizedBox(height: KuduSpacing.lg),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Bottom section: Minimal pill indicator + single bold CTA + Sign up link
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KuduSpacing.xl,
                  KuduSpacing.xs,
                  KuduSpacing.xl,
                  KuduSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Minimalist indicator dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (index) {
                        final active = index == _activeIndex;
                        return GestureDetector(
                          onTap: () => _goToPage(index),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3.5,
                              vertical: 8,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                              height: 5.5,
                              width: active ? 24 : 5.5,
                              decoration: BoxDecoration(
                                color: active
                                    ? KuduColors.navy
                                    : KuduColors.border,
                                borderRadius:
                                    KuduRadii.circular(KuduRadii.pill),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: KuduSpacing.xl),

                    // Single clean full-pill press-scale CTA
                    KuduButton(
                      label: _isLastSlide ? "Access Your Account" : "Continue",
                      variant: KuduButtonVariant.primary,
                      size: KuduButtonSize.lg,
                      onPressed: _handlePrimaryAction,
                    ),
                    const SizedBox(height: KuduSpacing.lg),

                    // Clean bottom text link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: KuduTypography.bodySmall.copyWith(
                            color: KuduColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        KuduPressable(
                          onTap: () =>
                              const SignUpOptionsScreenRoute(UserType.customer)
                                  .push(context),
                          pressedScale: 0.95,
                          child: Text(
                            "Sign up",
                            style: KuduTypography.labelMedium.copyWith(
                              color: KuduColors.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
