import 'package:flutter/cupertino.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/models/get_subscription_model.dart';
import 'package:kudu/core/colors.dart';
import 'package:kudu/providers/profile_provider.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';

part 'widgets/subscription_plan_card.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Provider.of<ProfileViewModel>(context, listen: false)
          .getSubscription(context: context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Subscription",
        subtitle: "Choose the plan that fits your store",
      ),
      body: Consumer<ProfileViewModel>(
        builder: (context, model, child) {
          final subscriptions = model.getSubscriptionModel;
          return SafeArea(
            minimum: const EdgeInsets.fromLTRB(UiConstant.horizontalPadding, 35,
                UiConstant.horizontalPadding, 10),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Get the Best Deals on Our Subscription Plans",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text(
                    "Subscribe to our plans as a Vendor and enjoy all opportunities that comes with it",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w300),
                  ),
                  const SizedBox(height: 33),
                  if (subscriptions.isNotEmpty)
                    ...subscriptions.map((subscription) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: SubscriptionPlanCard(subscription: subscription),
                      );
                    })
                  else
                    const KuduIllustratedState(
                      illustration: AppUiImage.illoStore,
                      title: "No plans available",
                      message: "Subscription plans will appear here soon. Pull down to refresh.",
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
