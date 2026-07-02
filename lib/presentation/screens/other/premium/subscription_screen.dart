import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/presentation/screens/other/premium/subscription_provider.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/core/config.dart';

class PremiumPlansScreen extends StatefulWidget {
  static const String route = "/premiumPlansScreen";
  const PremiumPlansScreen({super.key});

  @override
  State<PremiumPlansScreen> createState() => _PremiumPlansScreenState();
}

class _PremiumPlansScreenState extends State<PremiumPlansScreen> {
  late final Razorpay _razorpay;
  SubscriptionPlan? _pendingPlan;
  String _razorpayKey = Config.razorpayKey; // Default fallback

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
    final provider = context.read<SubscriptionProvider>();
    provider.fetchPlans();
    provider.fetchSubscriptionStatus();
    _fetchRazorpayKey();
  }

  Future<void> _fetchRazorpayKey() async {
    try {
      final response =
          await dioClient.post("${Config.baseUrlApi}${Config.paymentGateway}");
      if (response.data != null &&
          (response.data['Result'] == 'true' ||
              response.data['Result'] == true)) {
        final list = (response.data['paymentdata'] ??
            response.data['GatewayList']) as List?;
        if (list != null) {
          for (var item in list) {
            final titleStr =
                (item['title'] ?? item['name'] ?? '').toString().toLowerCase();
            if (titleStr.contains('razorpay')) {
              final attrs = item['attributes'];
              if (attrs != null && attrs.toString().isNotEmpty) {
                if (mounted) {
                  setState(() {
                    _razorpayKey = attrs.toString();
                  });
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching payment settings: $e");
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _onPaymentSuccess(PaymentSuccessResponse response) async {
    final plan = _pendingPlan;
    if (plan == null) return;
    final provider = context.read<SubscriptionProvider>();
    final success = await provider.purchasePlan(
      context,
      planId: plan.id,
      transactionId:
          response.paymentId ?? "TXN_${DateTime.now().millisecondsSinceEpoch}",
      paymentGateway: "razorpay",
      amountPaid: plan.discountedPrice ?? plan.price,
    );
    if (success && mounted) Navigator.pop(context);
  }

  void _onPaymentError(PaymentFailureResponse response) {
    if (mounted) {
      SnackbarHelper.showError(
          context, response.message ?? "Payment failed. Please try again.");
    }
  }

  void _onExternalWallet(ExternalWalletResponse response) {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const LAppBar(title: 'Premium'),
      body: Consumer<SubscriptionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return Center(
              child: CircularProgressIndicator(color: LColors.teal),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(context, provider),
                const SizedBox(height: 24),

                // Current status
                if (provider.subscriptionStatus?.isPremium == true)
                  _buildActiveSubscription(context, provider),

                // Plans
                Text(
                  "Choose Your Plan",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 16),
                ...List.generate(provider.plans.length, (index) {
                  final plan = provider.plans[index];
                  final isSelected = provider.selectedPlanIndex == index;
                  return _buildPlanCard(context, plan, isSelected, () {
                    provider.selectPlan(index);
                  });
                }),

                const SizedBox(height: 24),

                // Features list
                _buildFeaturesList(context),

                const SizedBox(height: 32),

                // Purchase button
                if (provider.selectedPlanIndex >= 0)
                  MainButton(
                    title: "Subscribe Now",
                    bgColor: LColors.teal,
                    titleColor: Colors.white,
                    radius: 50,
                    onTap: () => _handlePurchase(context, provider),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SubscriptionProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [LColors.teal, LColors.teal.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.workspace_premium, size: 48, color: Colors.white),
          const SizedBox(height: 12),
          const Text(
            "Unlock Premium",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Unlimited swipes, profile boosts, advanced filters & more",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSubscription(
      BuildContext context, SubscriptionProvider provider) {
    final status = provider.subscriptionStatus!;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade600, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Active: ${status.planName ?? 'Premium'}",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade800,
                  ),
                ),
                if (status.daysRemaining != null)
                  Text(
                    "${status.daysRemaining} days remaining",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context,
    SubscriptionPlan plan,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final hasDiscount = plan.discountedPrice != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? LColors.teal.withOpacity(0.08)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? LColors.teal : LColors.tealBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? LColors.teal : LColors.textSecondary,
                  width: 2,
                ),
                color: isSelected ? LColors.teal : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.planName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    plan.durationType == 'monthly'
                        ? "Billed monthly"
                        : plan.durationType == 'quarterly'
                            ? "Billed quarterly"
                            : "Billed annually",
                    style:
                        TextStyle(fontSize: 12, color: LColors.textSecondary),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (hasDiscount)
                  Text(
                    "₹${plan.price.toInt()}",
                    style: TextStyle(
                      fontSize: 12,
                      color: LColors.textSecondary,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                Text(
                  "₹${(hasDiscount ? plan.discountedPrice! : plan.price).toInt()}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: LColors.teal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesList(BuildContext context) {
    final features = [
      "Unlimited Swipes",
      "See Who Viewed Your Profile",
      "Advanced Search Filters",
      "Profile Boost Credits",
      "Priority Recommendations",
      "No Ads",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Premium Benefits",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        ...features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: LColors.teal, size: 20),
                  const SizedBox(width: 10),
                  Text(f, style: const TextStyle(fontSize: 14)),
                ],
              ),
            )),
      ],
    );
  }

  void _handlePurchase(BuildContext context, SubscriptionProvider provider) {
    final plan = provider.plans[provider.selectedPlanIndex];
    _pendingPlan = plan;
    final amount = (plan.discountedPrice ?? plan.price);

    String userName = '';
    String userEmail = '';
    String userContact = '';
    try {
      final userLoginStr = preferences.getString("UserLogin");
      if (userLoginStr.isNotEmpty) {
        final userData = jsonDecode(userLoginStr);
        final user = userData["UserLogin"] ?? userData["UserProfile"];
        if (user != null) {
          userName = user["name"]?.toString() ?? '';
          userEmail = user["email"]?.toString() ?? '';
          userContact = user["mobile"]?.toString() ?? '';
        }
      }
    } catch (_) {}

    final prefillMap = <String, String>{};
    if (userName.trim().isNotEmpty) {
      prefillMap['name'] = userName.trim();
    }
    if (userEmail.trim().isNotEmpty) {
      prefillMap['email'] = userEmail.trim();
    }
    if (userContact.trim().isNotEmpty) {
      prefillMap['contact'] = userContact.trim();
    }

    final keyToUse =
        _razorpayKey.trim().isEmpty ? Config.razorpayKey : _razorpayKey.trim();

    final options = {
      'key': keyToUse,
      'amount': (amount * 100).toInt(),
      'name': 'NexSpace Premium',
      'description': plan.planName,
      'timeout': 300,
      if (prefillMap.isNotEmpty) 'prefill': prefillMap,
      'theme': {'color': '#05678D'},
    };
    try {
      debugPrint(
          "Launching Razorpay Premium with key: $keyToUse, amount: ${(amount * 100).toInt()}");
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Failed to open Razorpay checkout: $e");
      SnackbarHelper.showError(context, 'Could not open payment gateway.');
    }
  }
}
