import 'package:flutter/material.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/colors.dart';
import '../../core/shared_widgets/overlay/overlay.dart';
import '../../providers/home_provider.dart';

class InstallmentsScreen extends StatefulWidget {
  const InstallmentsScreen({super.key});

  @override
  State<InstallmentsScreen> createState() => _InstallmentsScreenState();
}

class _InstallmentsScreenState extends State<InstallmentsScreen> {
  bool _loading = true;
  List<dynamic> _plans = [];
  String? _payingMilestoneId;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    setState(() => _loading = true);
    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    final plans = await homeViewModel.fetchUserInstallmentPlans();
    if (mounted) {
      setState(() {
        _plans = plans;
        _loading = false;
      });
    }
  }

  String _formatMoney(dynamic amount) {
    final numVal = num.tryParse(amount?.toString() ?? "0") ?? 0;
    return NumberFormat.currency(locale: "en-US", symbol: "₦").format(numVal);
  }

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return KuduColors.success;
      case 'active':
        return AppUiColor.primary;
      case 'cancelled':
      case 'defaulted':
        return KuduColors.danger;
      default:
        return KuduColors.primary;
    }
  }

  Future<void> _payMilestone(dynamic milestone, dynamic plan) async {
    final milestoneId = milestone['id']?.toString() ?? "";
    final amount = num.tryParse(milestone['amount']?.toString() ?? "0")?.toDouble() ?? 0.0;
    if (milestoneId.isEmpty || amount <= 0) return;

    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    final walletBal = num.tryParse(homeViewModel.userData?.wallet?.toString() ?? "0")?.toDouble() ?? 0.0;

    bool useWallet = false;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text("Pay Milestone", style: TextStyle(fontWeight: FontWeight.w700)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Milestone #${milestone['milestone_number'] ?? '1'}"),
                  const SizedBox(height: 8),
                  Text(
                    _formatMoney(amount),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppUiColor.primary),
                  ),
                  const SizedBox(height: 16),
                  if (walletBal > 0) ...[
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        "Apply Wallet Balance (${_formatMoney(walletBal)})",
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      value: useWallet,
                      activeColor: AppUiColor.primary,
                      onChanged: (val) {
                        setModalState(() => useWallet = val ?? false);
                      },
                    ),
                  ],
                  const Text(
                    "Payments are held in secure escrow until your final installment is complete and the product is delivered.",
                    style: TextStyle(fontSize: 12, color: KuduColors.muted),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppUiColor.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text("Proceed to Pay"),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirm != true) return;

    setState(() => _payingMilestoneId = milestoneId);
    AppUiOverlay.showLoadingIndicator(context);

    try {
      final prepared = await homeViewModel.prepareMilestonePayment(milestoneId, useWallet: useWallet);
      AppUiOverlay.dismissLoadingIndicator();

      if (prepared == null) {
        if (mounted) {
          AppUiOverlay().showErrorSnackbarMessage(context, message: "Could not prepare milestone payment");
          setState(() => _payingMilestoneId = null);
        }
        return;
      }

      final isPureWallet = prepared['paidWithWallet'] == true;
      final refId = prepared['refId']?.toString() ?? "";
      final amountToPay = (num.tryParse(prepared['amountToPay']?.toString() ?? "0") ?? 0).toDouble();

      if (isPureWallet && refId.isNotEmpty) {
        AppUiOverlay.showLoadingIndicator(context);
        final confirmed = await homeViewModel.confirmMilestonePayment(milestoneId, refId);
        AppUiOverlay.dismissLoadingIndicator();
        if (confirmed && mounted) {
          AppUiOverlay().showSuccessSnackbarMessage(context, message: "Milestone paid successfully via wallet!");
          await _loadPlans();
        }
      } else {
        if (refId.isEmpty) {
          if (mounted) {
            AppUiOverlay().showErrorSnackbarMessage(context, message: "Payment session could not be established");
          }
          return;
        }

        final payResult = await homeViewModel.initiatePayment(
          context: context,
          amount: amountToPay > 0 ? amountToPay : amount,
          reference: refId,
        );

        if (payResult != null && payResult.reference != null && payResult.reference!.isNotEmpty) {
          AppUiOverlay.showLoadingIndicator(context);
          final confirmed = await homeViewModel.confirmMilestonePayment(milestoneId, payResult.reference!);
          AppUiOverlay.dismissLoadingIndicator();
          if (confirmed && mounted) {
            AppUiOverlay().showSuccessSnackbarMessage(context, message: "Milestone payment confirmed!");
            await _loadPlans();
          }
        }
      }
    } catch (e) {
      AppUiOverlay.dismissLoadingIndicator();
      if (mounted) {
        AppUiOverlay().showErrorSnackbarMessage(context, message: "Payment error: $e");
      }
    } finally {
      if (mounted) {
        setState(() => _payingMilestoneId = null);
      }
    }
  }

  Future<void> _cancelPlan(dynamic plan) async {
    final planId = plan['id']?.toString() ?? "";
    if (planId.isEmpty) return;

    final confirm = await KuduModal.showConfirm(
      context: context,
      title: "Cancel this plan?",
      description:
          "Any refundable balance goes to your KuduMart wallet, minus the standard layaway cancellation fee.",
      confirmLabel: "Cancel plan",
      cancelLabel: "Keep plan",
      isDanger: true,
    );

    if (confirm != true) return;

    AppUiOverlay.showLoadingIndicator(context);
    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    final success = await homeViewModel.cancelInstallmentPlan(planId);
    AppUiOverlay.dismissLoadingIndicator();

    if (success && mounted) {
      AppUiOverlay().showSuccessSnackbarMessage(context, message: "Installment plan cancelled");
      await _loadPlans();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Layaway & installments",
        subtitle: "Pay over time, get it when it's paid",
      ),
      body: _loading
          ? const KuduLoader(message: "Loading your plans…")
          : RefreshIndicator(
              color: KuduColors.primary,
              onRefresh: _loadPlans,
              child: _plans.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [_buildEmptyState()],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                      itemCount: _plans.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        if (index == 0) return _buildSummary();
                        return _buildPlanCard(_plans[index - 1]);
                      },
                    ),
            ),
    );
  }

  Widget _buildSummary() {
    final active = _plans
        .where((p) => (p['status']?.toString().toLowerCase() ?? 'active') == 'active')
        .length;
    var paid = 0, total = 0;
    for (final p in _plans) {
      final ms = (p['milestones'] as List? ?? []);
      total += ms.length;
      paid += ms.where((m) => m['status']?.toString().toLowerCase() == 'paid').length;
    }
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: KuduColors.navy,
        borderRadius: KuduRadii.circular(KuduRadii.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -6,
            top: 12,
            child: Image.asset(AppUiImage.illoInstallments, fit: BoxFit.contain),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 140, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const KuduEyebrowLabel("Your plans", color: KuduColors.primaryLight),
                const SizedBox(height: 6),
                Text(
                  active == 1 ? "1 active plan" : "$active active plans",
                  style: KuduTypography.headlineLarge.copyWith(color: Colors.white),
                ),
                const Spacer(),
                Text(
                  "$paid of $total payments made",
                  style: KuduTypography.bodySmall
                      .copyWith(color: KuduColors.textOnDarkMuted),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : paid / total,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    color: KuduColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return KuduIllustratedState(
      illustration: AppUiImage.illoInstallments,
      illustrationHeight: 180,
      title: "No installment plans yet",
      message:
          "Buy now and spread the cost. Choose “Pay in installments” at checkout on eligible items.",
      actionLabel: "Find eligible items",
      onAction: () => const HomeScreenRoute().go(context),
    );
  }

  Widget _buildPlanCard(dynamic plan) {
    final product = plan['product'] as Map<String, dynamic>?;
    final productName = product?['name']?.toString() ?? "Product";
    final productImage = product?['image_url']?.toString() ?? "";
    final status = plan['status']?.toString() ?? "active";
    final totalAmount = plan['total_amount'];
    final remainingBalance = plan['remaining_balance'];
    final milestones = (plan['milestones'] as List? ?? []);

    final paidMilestones = milestones.where((m) => m['status']?.toString().toLowerCase() == 'paid').length;
    final totalMilestones = milestones.length;
    final progress = totalMilestones > 0 ? (paidMilestones / totalMilestones) : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: KuduRadii.circular(KuduRadii.lg),
        border: Border.all(color: KuduColors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Product Name + Status
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (productImage.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      productImage,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 52,
                        height: 52,
                        color: KuduColors.surfaceMuted,
                        child: const Icon(Icons.image_not_supported_outlined, size: 20),
                      ),
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Total: ${_formatMoney(totalAmount)}",
                        style: TextStyle(fontSize: 13, color: KuduColors.textSecondary, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _statusColor(status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Progress Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "$paidMilestones of $totalMilestones Payments Made",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                Text(
                  "${(progress * 100).toInt()}%",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppUiColor.primary),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: KuduColors.surfaceMuted,
                valueColor: AlwaysStoppedAnimation<Color>(
                  status == 'completed' ? KuduColors.success : AppUiColor.primary,
                ),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              status == 'completed'
                  ? "Item dispatched for delivery!"
                  : "Remaining: ${_formatMoney(remainingBalance)}",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: status == 'completed' ? KuduColors.success : KuduColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),

            // Milestones list
            const Text(
              "Payment Milestones",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...milestones.map((m) {
              final mStatus = m['status']?.toString().toLowerCase() ?? "pending";
              final isPaid = mStatus == 'paid';
              final mNum = m['milestone_number'] ?? '1';
              final mAmount = m['amount'];
              final mDueDate = m['due_date']?.toString() ?? "";
              final isPayingThis = _payingMilestoneId == m['id']?.toString();

              String formattedDue = mDueDate;
              if (mDueDate.isNotEmpty) {
                try {
                  formattedDue = DateFormat('MMM dd, yyyy').format(DateTime.parse(mDueDate));
                } catch (_) {}
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isPaid ? const Color(0xFFF0FDF4) : KuduColors.surfaceMuted,
                  borderRadius: KuduRadii.circular(KuduRadii.lg),
                  border: Border.all(
                    color: isPaid ? const Color(0xFFBBF7D0) : KuduColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPaid ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      size: 18,
                      color: isPaid ? KuduColors.success : KuduColors.muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Milestone #$mNum: ${_formatMoney(mAmount)}",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isPaid ? KuduColors.success : KuduColors.ink,
                            ),
                          ),
                          if (formattedDue.isNotEmpty)
                            Text(
                              isPaid ? "Paid" : "Due: $formattedDue",
                              style: TextStyle(fontSize: 11, color: KuduColors.textSecondary),
                            ),
                        ],
                      ),
                    ),
                    if (!isPaid && status == 'active')
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppUiColor.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          onPressed: isPayingThis ? null : () => _payMilestone(m, plan),
                          child: isPayingThis
                              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text("Pay Now"),
                        ),
                      ),
                  ],
                ),
              );
            }),

            // Cancel action
            if (status == 'active') ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: KuduColors.danger,
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  onPressed: () => _cancelPlan(plan),
                  child: const Text("Cancel Installment Plan"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
