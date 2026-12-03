import 'package:flutter/material.dart';
import '../tokens/kudu_colors.dart';
import '../tokens/kudu_spacing.dart';
import '../tokens/kudu_typography.dart';
import 'kudu_button.dart';

/// Unified modal dialog & bottom-sheet system for KuduMart Mobile.
/// Replaces scattered showDialog / showModalBottomSheet / OverlayEntry calls.
abstract class KuduModal {
  /// Displays a well-rounded centered modal dialog.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    IconData? icon,
    Color? iconColor,
    Color? iconBackground,
    List<Widget>? actions,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: title,
      barrierColor: KuduColors.scrim,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, _, __) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim, _, __) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: KuduColors.surface,
                      borderRadius: KuduRadii.circular(KuduRadii.xl),
                      boxShadow: KuduShadows.elevated,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 14, 14),
                          child: Row(
                            children: [
                              if (icon != null) ...[
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color:
                                        iconBackground ?? KuduColors.primarySoft,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    icon,
                                    size: 20,
                                    color: iconColor ?? KuduColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              Expanded(
                                child: Text(
                                  title,
                                  style: KuduTypography.headlineMedium,
                                ),
                              ),
                              if (barrierDismissible)
                                KuduIconButton(
                                  icon: Icons.close_rounded,
                                  size: 34,
                                  iconSize: 18,
                                  backgroundColor: KuduColors.surfaceMuted,
                                  borderColor: Colors.transparent,
                                  onPressed: () => Navigator.of(ctx).pop(),
                                ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: KuduColors.borderSubtle),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: content,
                          ),
                        ),
                        if (actions != null && actions.isNotEmpty) ...[
                          const Divider(
                              height: 1, color: KuduColors.borderSubtle),
                          Container(
                            color: KuduColors.surfaceAlt,
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                            child: Row(
                              children: [
                                for (int i = 0; i < actions.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 10),
                                  Expanded(child: actions[i]),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Displays a confirmation dialog (e.g. delete, cancel, logout).
  static Future<bool> showConfirm({
    required BuildContext context,
    required String title,
    required String description,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDanger = false,
  }) async {
    final result = await show<bool>(
      context: context,
      title: title,
      icon: isDanger ? Icons.warning_amber_rounded : Icons.help_outline_rounded,
      iconColor: isDanger ? KuduColors.danger : KuduColors.primary,
      iconBackground: isDanger ? KuduColors.dangerSoft : KuduColors.primarySoft,
      content: Text(description, style: KuduTypography.bodyMedium),
      actions: [
        KuduButton(
          label: cancelLabel,
          variant: KuduButtonVariant.outline,
          size: KuduButtonSize.md,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KuduButton(
          label: confirmLabel,
          variant:
              isDanger ? KuduButtonVariant.danger : KuduButtonVariant.primary,
          size: KuduButtonSize.md,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    return result ?? false;
  }

  /// Displays a well-rounded bottom sheet with a drag handle and header.
  static Future<T?> showSheet<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    bool isScrollControlled = true,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      backgroundColor: Colors.transparent,
      barrierColor: KuduColors.scrim,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        return Container(
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: const BoxDecoration(
            color: KuduColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(KuduRadii.xxl),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: KuduColors.border,
                      borderRadius: KuduRadii.circular(KuduRadii.pill),
                    ),
                  ),
                ),
                if (title != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(title, style: KuduTypography.headlineMedium),
                        ),
                        KuduIconButton(
                          icon: Icons.close_rounded,
                          size: 34,
                          iconSize: 18,
                          backgroundColor: KuduColors.surfaceMuted,
                          borderColor: Colors.transparent,
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: KuduColors.borderSubtle),
                ],
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
