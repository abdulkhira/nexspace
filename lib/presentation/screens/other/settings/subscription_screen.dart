import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class SubscriptionScreen extends StatefulWidget {
  static const String subscriptionScreenRoute = "/subscriptionScreen";

  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen>
    with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'subscription_screen';
  int _selectedPlanIndex = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> _plans = [];
  late Razorpay _razorpay;

  static const List<Map<String, String>> _benefits = [
    {
      "title": "1 free Boost per week",
      "subtitle": "Become the top profile in your region"
    },
    {
      "title": "See who already liked you",
      "subtitle": "Match with even more people"
    },
    {
      "title": "Unlimited swipes",
      "subtitle": "Like as many people as you want"
    },
    {
      "title": "Advanced search filters",
      "subtitle": "Filter by industry, skills & more"
    },
  ];

  String _razorpayKey = Config.razorpayKey; // Default fallback

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _loadPlans();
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
              if (attrs != null && attrs.toString().trim().isNotEmpty) {
                if (mounted) {
                  setState(() {
                    _razorpayKey = attrs.toString().trim();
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

  Future<void> _loadPlans() async {
    try {
      final response = await dioClient.post(
        "${Config.baseUrlApi}${Config.plan}",
        data: {"uid": preferences.uid},
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        final list = response.data["PlanList"] as List? ?? [];
        _plans = list
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (_selectedPlanIndex < 0 || _selectedPlanIndex >= _plans.length) return;
    final plan = _plans[_selectedPlanIndex];
    try {
      await dioClient.post(
        "${Config.baseUrlApi}${Config.planPurchase}",
        data: {
          "uid": preferences.uid,
          "plan_id": plan["id"],
          "trans_id": response.paymentId ?? "",
          "p_name": "Razorpay",
          "amount": plan["amt"] ?? 0,
        },
      );
      AnalyticsService.logSubscriptionPurchaseCompleted(
        plan["id"]?.toString() ?? "",
        price: double.tryParse(plan["amt"]?.toString() ?? '') ?? 0.0,
      );
      Fluttertoast.showToast(msg: "Subscription activated!");
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      Fluttertoast.showToast(
          msg: "Payment recorded but plan activation failed. Contact support.");
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Fluttertoast.showToast(
        msg: "Payment failed: ${response.message ?? 'Unknown error'}");
  }

  void _startPayment() {
    if (_plans.isEmpty || _selectedPlanIndex >= _plans.length) return;
    final plan = _plans[_selectedPlanIndex];
    final amountDouble = double.tryParse(plan["amt"]?.toString() ?? '') ?? 0.0;
    final amount = (amountDouble * 100).toInt();

    AnalyticsService.logSubscriptionPurchaseInitiated(
      plan["id"]?.toString() ?? "",
      price: amountDouble,
    );

    String userEmail = '';
    String userContact = '';
    try {
      final userLoginStr = preferences.getString("UserLogin");
      if (userLoginStr.isNotEmpty) {
        final userData = jsonDecode(userLoginStr);
        final user = userData["UserLogin"] ?? userData["UserProfile"];
        if (user != null) {
          userEmail = user["email"]?.toString() ?? '';
          userContact = user["mobile"]?.toString() ?? '';
        }
      }
    } catch (e) {
      debugPrint("Error parsing user details for Razorpay prefill: $e");
    }

    final keyToUse =
        _razorpayKey.trim().isEmpty ? Config.razorpayKey : _razorpayKey.trim();

    final prefillMap = <String, String>{};
    if (userEmail.trim().isNotEmpty) {
      prefillMap['email'] = userEmail.trim();
    }
    if (userContact.trim().isNotEmpty) {
      prefillMap['contact'] = userContact.trim();
    }

    var options = {
      'key': keyToUse,
      'amount': amount,
      'name': 'NexSpace Premium',
      'description': plan["title"] ?? "Subscription",
      if (prefillMap.isNotEmpty) 'prefill': prefillMap,
    };

    debugPrint("Launching Razorpay with key: $keyToUse, amount: $amount");
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Failed to open Razorpay: $e");
      Fluttertoast.showToast(msg: "Could not open payment gateway: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(
          title: AppLocalizations.of(context)?.translate('Subscription') ??
              'Subscription'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)?.translate(
                            "All the benefits of Premium at the best price") ??
                        "All the benefits of Premium at the best price",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: LColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 20),
                  if (_plans.isNotEmpty)
                    SizedBox(
                      height: 170,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _plans.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final plan = _plans[index];
                          final isSelected = _selectedPlanIndex == index;
                          return SizedBox(
                            width: 160,
                            child: _planCard(context,
                                plan: plan, isSelected: isSelected, onTap: () {
                              setState(() => _selectedPlanIndex = index);
                              AnalyticsService.logSubscriptionPlanSelected(
                                plan["id"]?.toString() ?? "",
                                price: (plan["amt"] ?? 0).toDouble(),
                              );
                            }),
                          );
                        },
                      ),
                    ),
                  if (_plans.isNotEmpty &&
                      _selectedPlanIndex < _plans.length) ...[
                    const SizedBox(height: 16),
                    _planFeatures(context, _plans[_selectedPlanIndex]),
                  ],
                  const SizedBox(height: 24),
                  ..._benefits.map(
                      (b) => _benefitRow(context, b["title"]!, b["subtitle"]!)),
                  const SizedBox(height: 20),
                  Text(
                    "By tapping Continue you will be charged. Your subscription will auto renew for the same price and package length until you cancel via Store settings.",
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: LColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: MainButton(
                      radius: 100,
                      bgColor: LColors.teal,
                      title: _plans.isNotEmpty &&
                              _selectedPlanIndex < _plans.length
                          ? "Subscribe - ₹${_plans[_selectedPlanIndex]["amt"] ?? 0}"
                          : "No plans available",
                      onTap: _plans.isNotEmpty ? _startPayment : () {},
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _planFeatures(BuildContext context, Map<String, dynamic> plan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LColors.teal.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: [
          if (plan["unlimited_swipes"] == 1) _chip("Unlimited Swipes"),
          if (plan["boost_profile"] == 1) _chip("Profile Boost"),
          if (plan["who_viewed_profile"] == 1) _chip("Who Viewed Profile"),
          if (plan["advanced_filters"] == 1) _chip("Advanced Filters"),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: LColors.teal.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              color: LColors.teal, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  Widget _planCard(BuildContext context,
      {required Map<String, dynamic> plan,
      required bool isSelected,
      required VoidCallback onTap}) {
    final durationType = (plan["duration_type"] ?? "").toString();
    final durationLabel = {
          'monthly': '1 Month',
          'quarterly': '3 Months',
          'half_yearly': '6 Months',
          'yearly': '1 Year',
        }[durationType] ??
        durationType;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? LColors.teal.withOpacity(0.08) : LColors.tealBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? LColors.teal : LColors.tealBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              plan["title"] ?? "",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(durationLabel,
                style: TextStyle(color: LColors.textSecondary, fontSize: 13)),
            const Spacer(),
            Text(
              "₹${plan["amt"] ?? 0}",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: LColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            if (isSelected)
              Icon(Icons.check_circle, color: LColors.teal, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _benefitRow(BuildContext context, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, color: LColors.teal, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: LColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: LColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
