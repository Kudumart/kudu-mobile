import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/shared_widgets/kudu_document_view.dart';
import 'package:kudu/core/images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  int? _open = 0;
  String _query = "";

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final indexes = [
      for (var k = 0; k < _questions.length; k++)
        if (q.isEmpty ||
            _questions[k].toLowerCase().contains(q) ||
            _answers[k].toLowerCase().contains(q))
          k
    ];
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        appBar: KuduAppBar(title: "Help centre"),
        body: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          children: [
            const KuduFeatureBanner(
              eyebrow: "We're here to help",
              title: "Answers to common questions",
              message: "Buying, selling, payments and your account.",
              illustration: AppUiImage.illoBag,
            ),
            const SizedBox(height: 16),
            KuduSearchField(
              hint: "Search help articles",
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 16),
            if (indexes.isEmpty)
              KuduIllustratedState(
                illustration: AppUiImage.illoBag,
                illustrationHeight: 120,
                compact: true,
                title: "No matching answers",
                message: "Try a different word, like “vendor” or “payment”.",
              ),
            for (final k in indexes) ...[
              _FaqTile(
                question: _questions[k],
                answer: _answers[k],
                expanded: _open == k || q.isNotEmpty,
                onTap: () => setState(() => _open = _open == k ? null : k),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  static const List<String> _questions = [
    "What is Kudu Mart?",
    "How can I become a vendor on Kudu Mart?",
    "Can a vendor create multiple stores?",
    "Do I need to register to view products?",
    "Why do I need to register to view a vendor's phone number?",
    "Is there a fee to display my products as a vendor?",
    "How do buyers contact vendors on Kudu Mart?",
    "What payment methods are supported for subscriptions?",
    "Can I cancel my vendor subscription?",
    "Are there any restrictions on the types of products vendors can sell?",
    "How can I report a vendor or product?",
  ];

  static const List<String> _answers = [
    "Kudu Mart is a platform that connects buyers and sellers. Vendors can register and display their products in virtual stores, while buyers can browse and purchase products.",
    "To become a vendor, you need to register as a user, then sign up for a vendor account through the app. Once registered, you can create your virtual stores and list products.",
    "Yes, as a vendor on Kudu Mart, you can create multiple virtual stores to organize and showcase your products effectively.",
    "No, you don’t need to register to view products on Kudu Mart. However, certain features, like viewing a vendor’s contact details, require registration.",
    "Registration ensures that buyer-seller interactions are secure and verified. It also helps us maintain a trusted community on the platform.",
    "Yes, vendors are required to pay a subscription fee to have their products displayed to potential buyers on Kudu Mart.",
    "Buyers can contact vendors by viewing their phone numbers, but only after registering on the platform.",
    "Kudu Mart supports various payment methods for vendor subscriptions, including credit/debit cards and mobile payment options.",
    "Yes, you can cancel your vendor subscription at any time. However, subscription fees are non-refundable, and your products will no longer be displayed to buyers.",
    "Yes, vendors are restricted from selling illegal, prohibited, or counterfeit goods. All products must comply with Kudu Mart's policies and local laws.",
    "If you encounter an issue with a vendor or product, you can report it through the app’s reporting feature, available in the product or vendor profile section.",
  ];
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;
  final bool expanded;
  final VoidCallback onTap;

  const _FaqTile({
    required this.question,
    required this.answer,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KuduPressable(
      onTap: onTap,
      pressedScale: 0.99,
      enableHaptics: false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: KuduColors.surface,
          borderRadius: KuduRadii.circular(KuduRadii.lg),
          border: Border.all(
            color: expanded ? KuduColors.primaryBorder : KuduColors.borderSubtle,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(question, style: KuduTypography.titleMedium),
                ),
                const SizedBox(width: 10),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: expanded ? KuduColors.primary : KuduColors.muted,
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: expanded
                  ? Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: MarkdownBody(
                        data: answer,
                        styleSheet: KuduDocumentView.styleSheet(),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
