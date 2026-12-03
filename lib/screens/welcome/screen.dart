import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kudu/app/locator.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/services/utility_storage_service.dart';
import 'package:kudu/providers/auth_viewmodel.dart';

/// Branded editorial splash screen matching Kudumart_next's deep navy identity.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    final isLoggedIn = StorageService().getBool('isLoggedIn') ?? false;
    final auth = locator<AuthViewmodel>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.forward();
      _timer = Timer(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        if (isLoggedIn) {
          auth.fetchUserProfile(context: context);
        } else {
          const OnboardingScreenRoute().pushReplacement(context);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: KuduColors.navy,
        systemNavigationBarIconBrightness: Brightness.light,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: KuduColors.navy,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Subtle ambient orbital rings (mirrors Kudumart_next hero)
            Positioned(
              top: -110,
              right: -90,
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 1.2,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -140,
              left: -100,
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: KuduColors.primary.withValues(alpha: 0.16),
                    width: 56,
                  ),
                ),
              ),
            ),
            // Centered logo & tagline
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Hero(
                        tag: "kudu_logo",
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 26,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: KuduColors.surface,
                            borderRadius: KuduRadii.circular(KuduRadii.xl),
                            boxShadow: KuduShadows.elevated,
                          ),
                          child: Image.asset(
                            AppUiImage.kuduLogo,
                            height: 40,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        "Find your next great thing",
                        style: KuduTypography.bodyMedium.copyWith(
                          color: KuduColors.textOnDarkMuted,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Secondary welcome screen updated to use the KuduMart Design System.
class WelcomeScreen2 extends StatelessWidget {
  const WelcomeScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: KuduColors.cream,
        systemNavigationBarIconBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              KuduSpacing.screenX,
              KuduSpacing.xl,
              KuduSpacing.screenX,
              KuduSpacing.lg,
            ),
            child: Column(
              children: [
                Hero(
                  tag: "kudu_logo",
                  child: Image.asset(
                    AppUiImage.kuduLogo,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    color: KuduColors.navy,
                    borderRadius: KuduRadii.circular(KuduRadii.xxl),
                    boxShadow: KuduShadows.elevated,
                  ),
                  padding: const EdgeInsets.all(28),
                  child: Image.asset(
                    AppUiImage.shoppingBag,
                    fit: BoxFit.contain,
                  ),
                ),
                const Spacer(),
                const KuduEyebrow("WELCOME TO KUDUMART"),
                const SizedBox(height: KuduSpacing.md),
                Text(
                  "Discover. Thrive. Shop.",
                  textAlign: TextAlign.center,
                  style: KuduTypography.displayLarge,
                ),
                const SizedBox(height: KuduSpacing.sm),
                Text(
                  "Verified products, live auctions, and flexible layaway installments — all in one marketplace.",
                  textAlign: TextAlign.center,
                  style: KuduTypography.bodyMedium,
                ),
                const SizedBox(height: KuduSpacing.xxl),
                KuduButton(
                  label: "Get Started",
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => const OnboardingScreenRoute().push(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
