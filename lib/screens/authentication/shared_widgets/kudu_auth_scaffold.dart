import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kudu/core/design_system/design_system.dart';

/// Shared hero-banner + overlapping rounded white sheet layout for all auth screens.
/// Uses KuduMart's Deep Navy hero with organic Orange & Peach shapes and a crisp white sheet.
class KuduAuthScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onBack;
  final bool showBackButton;
  final Color? bannerColor;

  const KuduAuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.footer,
    this.onBack,
    this.showBackButton = true,
    this.bannerColor,
  });

  @override
  Widget build(BuildContext context) {
    final heroColor = bannerColor ?? KuduColors.navy;
    final topPadding = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: KuduColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: KuduColors.surface,
          resizeToAvoidBottomInset: true,
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                // Top artistic hero banner with overlapping rounded white sheet
                Stack(
                  children: [
                    // Colored hero banner with organic abstract accents
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                        KuduSpacing.screenX,
                        topPadding + 14,
                        KuduSpacing.screenX,
                        56,
                      ),
                      decoration: BoxDecoration(color: heroColor),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Organic warm orange shape (left)
                          Positioned(
                            left: -90,
                            top: 24,
                            child: Container(
                              width: 170,
                              height: 170,
                              decoration: BoxDecoration(
                                color:
                                    KuduColors.primary.withValues(alpha: 0.85),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          // Organic soft peach shape (bottom-right)
                          Positioned(
                            right: -75,
                            bottom: -95,
                            child: Container(
                              width: 190,
                              height: 160,
                              decoration: BoxDecoration(
                                color: KuduColors.primaryLight
                                    .withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(90),
                              ),
                            ),
                          ),
                          // Subtle top-right orbital ring
                          Positioned(
                            right: -30,
                            top: -50,
                            child: Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),

                          // Back button + centered bold white title
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  if (showBackButton &&
                                      Navigator.of(context).canPop())
                                    KuduIconButton(
                                      icon: Icons.arrow_back_rounded,
                                      size: 40,
                                      iconSize: 20,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.16),
                                      borderColor:
                                          Colors.white.withValues(alpha: 0.2),
                                      iconColor: Colors.white,
                                      onPressed: onBack ??
                                          () =>
                                              Navigator.of(context).maybePop(),
                                    )
                                  else
                                    const SizedBox(height: 40),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: KuduTypography.displayLarge.copyWith(
                                    color: Colors.white,
                                    fontSize: 30,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Text(
                                    subtitle!,
                                    textAlign: TextAlign.center,
                                    style: KuduTypography.bodySmall.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.82),
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Overlapping rounded white sheet top cap
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      child: Container(
                        height: 28,
                        decoration: const BoxDecoration(
                          color: KuduColors.surface,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // White sheet form body
                Container(
                  width: double.infinity,
                  color: KuduColors.surface,
                  padding: const EdgeInsets.fromLTRB(
                    KuduSpacing.xl,
                    KuduSpacing.xs,
                    KuduSpacing.xl,
                    KuduSpacing.xxl,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          child,
                          if (footer != null) ...[
                            const SizedBox(height: KuduSpacing.xl),
                            footer!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Clean centered "or" separator matching the minimalist reference card.
class KuduOrDivider extends StatelessWidget {
  final String text;
  const KuduOrDivider({super.key, this.text = "or"});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: KuduTypography.bodyMedium.copyWith(
          color: KuduColors.muted,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Segmented buyer / seller switcher matching Kudumart_next's `.segmented`.
class KuduSegmentedControl<T> extends StatelessWidget {
  final List<(T value, String label)> items;
  final T selected;
  final ValueChanged<T> onChanged;

  const KuduSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: KuduColors.surfaceMuted,
        borderRadius: KuduRadii.circular(KuduRadii.pill),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.$1 == selected;
          return Expanded(
            child: KuduPressable(
              onTap: () => onChanged(item.$1),
              pressedScale: 0.97,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? KuduColors.surface : Colors.transparent,
                  borderRadius: KuduRadii.circular(KuduRadii.pill),
                ),
                alignment: Alignment.center,
                child: Text(
                  item.$2,
                  style: KuduTypography.labelMedium.copyWith(
                    color: isSelected ? KuduColors.navy : KuduColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
