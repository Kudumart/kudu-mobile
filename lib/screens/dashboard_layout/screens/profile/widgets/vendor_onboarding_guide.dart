part of '../screen.dart';

class _VendorOnboardingGuide extends StatefulWidget {
  const _VendorOnboardingGuide();

  @override
  State<_VendorOnboardingGuide> createState() => _VendorOnboardingGuideState();
}

class _VendorOnboardingGuideState extends State<_VendorOnboardingGuide> {
  bool _loading = true;
  bool _hasStore = false;
  bool _kycApproved = false;
  bool _hasProduct = false;
  bool _hasBankAccount = false;
  String? _storeId;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${StorageService().getString('token')}',
      };

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<dynamic> _get(String path) async {
    final response = await http
        .get(Uri.parse('${ApiEndpoint.baseUrl}$path'), headers: _headers)
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) return null;
    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic> ? decoded['data'] : null;
  }

  bool _approved(dynamic value) =>
      value == true || value == 1 || value?.toString() == '1';

  Future<void> _loadProgress() async {
    if (mounted) setState(() => _loading = true);
    try {
      final results = await Future.wait<dynamic>([
        _get(ApiEndpoint.store),
        _get(ApiEndpoint.fetchVendorProduct),
        _get(ApiEndpoint.kyc),
        _get('/api/vendor/bank/informations'),
      ]);
      final stores = results[0] is List ? results[0] as List : const [];
      final products = results[1] is List ? results[1] as List : const [];
      final kyc = results[2] is Map ? results[2] as Map : const {};
      final accounts = results[3] is List ? results[3] as List : const [];
      if (!mounted) return;
      setState(() {
        _hasStore = stores.isNotEmpty;
        _storeId = stores.isNotEmpty && stores.first is Map
            ? (stores.first as Map)['id']?.toString()
            : null;
        _hasProduct = products.any((product) =>
            product is Map && product['status']?.toString() == 'active');
        _kycApproved = _approved(kyc['isVerified']);
        _hasBankAccount = accounts.isNotEmpty;
      });
    } catch (_) {
      // Keep the guide visible with incomplete steps when status cannot load.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openStore() async {
    const MyStoreScreenRoute().go(context);
    await _loadProgress();
  }

  Future<void> _openKyc() async {
    await const EditKYCScreenRoute().push(context);
    await _loadProgress();
  }

  Future<void> _openProduct() async {
    if (_storeId == null) {
      await _openStore();
      return;
    }
    await AddProductScreenRoute(
      GetProductModel(),
      storeId: _storeId,
      isEditing: false,
    ).push(context);
    await _loadProgress();
  }

  Future<void> _openWallet() async {
    await KuduNav.push(context, const WalletScreen());
    await _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final steps = <_VendorOnboardingStep>[
      _VendorOnboardingStep(
        icon: Icons.storefront_outlined,
        title: 'Create your Storefront',
        description: 'Set up your public store and delivery rates.',
        action: 'Create Store',
        completed: _hasStore,
        onTap: _openStore,
      ),
      _VendorOnboardingStep(
        icon: Icons.verified_user_outlined,
        title: 'Complete Identity KYC',
        description: 'Submit your business details for approval.',
        action: _kycApproved ? 'View KYC' : 'Verify Identity',
        completed: _kycApproved,
        onTap: _openKyc,
      ),
      _VendorOnboardingStep(
        icon: Icons.inventory_2_outlined,
        title: 'List your First Product',
        description: 'Upload an item to start receiving orders.',
        action: _hasStore ? 'Add Product' : 'Create Store First',
        completed: _hasProduct,
        onTap: _openProduct,
      ),
      _VendorOnboardingStep(
        icon: Icons.account_balance_outlined,
        title: 'Link Payout Bank Account',
        description: 'Connect an account for escrow withdrawals.',
        action: 'Add Account',
        completed: _hasBankAccount,
        onTap: _openWallet,
      ),
    ];
    final completed = steps.where((step) => step.completed).length;
    if (!_loading && completed == steps.length) return const SizedBox.shrink();
    final progress = completed / steps.length;

    if (!_loading && completed == steps.length) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: KuduColors.navy,
        borderRadius: KuduRadii.circular(KuduRadii.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Positioned(
                right: -10,
                top: 6,
                child: Image.asset(AppUiImage.illoStore, height: 104),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 130, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KuduEyebrowLabel('Seller setup · $completed of ${steps.length}',
                        color: KuduColors.primaryLight),
                    const SizedBox(height: 6),
                    Text(
                      'Get your store ready to sell',
                      style: KuduTypography.headlineMedium
                          .copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: _loading ? null : progress,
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
          Container(
            margin: const EdgeInsets.fromLTRB(6, 0, 6, 6),
            decoration: BoxDecoration(
              color: KuduColors.surface,
              borderRadius: KuduRadii.circular(KuduRadii.lg),
            ),
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0)
                    const Divider(
                        height: 1, indent: 60, color: KuduColors.borderSubtle),
                  _VendorOnboardingStepCard(number: i + 1, step: steps[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorOnboardingStep {
  final IconData icon;
  final String title;
  final String description;
  final String action;
  final bool completed;
  final Future<void> Function() onTap;

  const _VendorOnboardingStep({
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
    required this.completed,
    required this.onTap,
  });
}

class _VendorOnboardingStepCard extends StatelessWidget {
  final int number;
  final _VendorOnboardingStep step;

  const _VendorOnboardingStepCard({required this.number, required this.step});

  @override
  Widget build(BuildContext context) {
    final done = step.completed;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: done ? null : step.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: done ? KuduColors.successSoft : KuduColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: done
                    ? const Icon(Icons.check_rounded,
                        size: 18, color: KuduColors.success)
                    : Text(
                        '$number',
                        style: KuduTypography.labelLarge
                            .copyWith(color: KuduColors.primaryDark),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: KuduTypography.titleMedium.copyWith(
                        color: done ? KuduColors.muted : KuduColors.ink,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (!done) ...[
                      const SizedBox(height: 1),
                      Text(step.description, style: KuduTypography.bodySmall),
                    ],
                  ],
                ),
              ),
              if (!done)
                KuduBadge(label: step.action, tone: KuduBadgeTone.primary),
            ],
          ),
        ),
      ),
    );
  }
}
