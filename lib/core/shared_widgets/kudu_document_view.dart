import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:kudu/core/design_system/design_system.dart';

/// Shared layout for long-form documents (privacy, terms, about):
/// a header card followed by Markdown on a white sheet, styled with the
/// app's typography.
class KuduDocumentView extends StatelessWidget {
  final String title;
  final String eyebrow;
  final IconData icon;
  final String markdown;
  final Widget? header;

  const KuduDocumentView({
    super.key,
    required this.title,
    required this.eyebrow,
    required this.icon,
    required this.markdown,
    this.header,
  });

  static MarkdownStyleSheet styleSheet() => MarkdownStyleSheet(
        p: KuduTypography.bodyMedium.copyWith(color: KuduColors.textSecondary),
        h1: KuduTypography.headlineLarge,
        h2: KuduTypography.headlineMedium.copyWith(fontSize: 17),
        h3: KuduTypography.titleLarge,
        strong: const TextStyle(
            fontWeight: FontWeight.w700, color: KuduColors.ink),
        em: KuduTypography.bodySmall.copyWith(fontStyle: FontStyle.italic),
        listBullet: KuduTypography.bodyMedium.copyWith(color: KuduColors.primary),
        blockSpacing: 12,
        h2Padding: const EdgeInsets.only(top: 12),
        h3Padding: const EdgeInsets.only(top: 8),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(title: title),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          header ??
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: KuduColors.navy,
                  borderRadius: KuduRadii.circular(KuduRadii.xl),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: KuduRadii.circular(14),
                      ),
                      child: Icon(icon, color: KuduColors.primaryLight),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KuduEyebrowLabel(eyebrow,
                              color: KuduColors.primaryLight),
                          const SizedBox(height: 4),
                          Text(title,
                              style: KuduTypography.headlineMedium
                                  .copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            decoration: BoxDecoration(
              color: KuduColors.surface,
              borderRadius: KuduRadii.circular(KuduRadii.xl),
              border: Border.all(color: KuduColors.borderSubtle),
            ),
            child: MarkdownBody(data: markdown, styleSheet: styleSheet()),
          ),
        ],
      ),
    );
  }
}
