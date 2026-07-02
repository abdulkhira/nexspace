import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

class SubscriptionPlan {
  final int id;
  final String planName;
  final String planCode;
  final String durationType;
  final int durationDays;
  final double price;
  final double? discountedPrice;
  final bool unlimitedSwipes;
  final bool whoViewedProfile;
  final bool advancedFilters;
  final int boostCreditsIncluded;
  final bool priorityRecommendations;
  final List<String>? features;

  SubscriptionPlan({
    required this.id,
    required this.planName,
    required this.planCode,
    required this.durationType,
    required this.durationDays,
    required this.price,
    this.discountedPrice,
    required this.unlimitedSwipes,
    required this.whoViewedProfile,
    required this.advancedFilters,
    required this.boostCreditsIncluded,
    required this.priorityRecommendations,
    this.features,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      planName: json['plan_name']?.toString() ?? '',
      planCode: json['plan_code']?.toString() ?? '',
      durationType: json['duration_type']?.toString() ?? 'monthly',
      durationDays: json['duration_days'] is int
          ? json['duration_days'] as int
          : int.tryParse(json['duration_days']?.toString() ?? '') ?? 30,
      price: json['price'] != null
          ? double.tryParse(json['price'].toString()) ?? 0.0
          : 0.0,
      discountedPrice: json['discounted_price'] != null
          ? double.tryParse(json['discounted_price'].toString())
          : null,
      unlimitedSwipes: json['unlimited_swipes'] ?? false,
      whoViewedProfile: json['who_viewed_profile'] ?? false,
      advancedFilters: json['advanced_filters'] ?? false,
      boostCreditsIncluded: json['boost_credits_included'] ?? 0,
      priorityRecommendations: json['priority_recommendations'] ?? false,
      features: json['features'] != null
          ? List<String>.from(json['features'])
          : null,
    );
  }
}

class SubscriptionStatus {
  final bool isPremium;
  final String? planName;
  final String? planCode;
  final String? startDate;
  final String? expiryDate;
  final int? daysRemaining;
  final bool unlimitedSwipes;
  final bool whoViewedProfile;
  final bool advancedFilters;
  final int boostCredits;

  SubscriptionStatus({
    required this.isPremium,
    this.planName,
    this.planCode,
    this.startDate,
    this.expiryDate,
    this.daysRemaining,
    this.unlimitedSwipes = false,
    this.whoViewedProfile = false,
    this.advancedFilters = false,
    this.boostCredits = 0,
  });

  factory SubscriptionStatus.fromJson(Map<String, dynamic> json) {
    final sub = json['subscription'];
    return SubscriptionStatus(
      isPremium: json['is_premium'] ?? false,
      planName: sub?['plan_name'],
      planCode: sub?['plan_code'],
      startDate: sub?['start_date'],
      expiryDate: sub?['expiry_date'],
      daysRemaining: sub?['days_remaining'],
      unlimitedSwipes: sub?['unlimited_swipes'] ?? false,
      whoViewedProfile: sub?['who_viewed_profile'] ?? false,
      advancedFilters: sub?['advanced_filters'] ?? false,
      boostCredits: sub?['boost_credits'] ?? 0,
    );
  }
}

class SwipeStatus {
  final bool unlimited;
  final int remainingSwipes;
  final int dailyLimit;
  final int usedToday;
  final String? resetsAt;

  SwipeStatus({
    required this.unlimited,
    required this.remainingSwipes,
    required this.dailyLimit,
    this.usedToday = 0,
    this.resetsAt,
  });

  factory SwipeStatus.fromJson(Map<String, dynamic> json) {
    return SwipeStatus(
      unlimited: json['unlimited'] ?? false,
      remainingSwipes: json['remaining_swipes'] ?? 0,
      dailyLimit: json['daily_limit'] ?? 25,
      usedToday: json['used_today'] ?? 0,
      resetsAt: json['resets_at'],
    );
  }
}

class SubscriptionProvider extends ChangeNotifier {
  final DioClient _api = DioClient();

  List<SubscriptionPlan> plans = [];
  SubscriptionStatus? subscriptionStatus;
  SwipeStatus? swipeStatus;
  bool isLoading = false;
  int selectedPlanIndex = -1;

  void selectPlan(int index) {
    selectedPlanIndex = index;
    notifyListeners();
  }

  /// Fetch available subscription plans
  Future<void> fetchPlans() async {
    isLoading = true;
    notifyListeners();

    try {
      final uid = preferences.uid;
      Response response = await _api.post(
        "${Config.baseUrlApi}${Config.subscriptionPlans}",
        data: {"uid": uid},
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        final list = response.data["data"]["plans"] as List? ?? [];
        plans = list.map((e) => SubscriptionPlan.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching plans: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  /// Purchase a subscription plan
  Future<bool> purchasePlan(
    BuildContext context, {
    required int planId,
    required String transactionId,
    required String paymentGateway,
    required double amountPaid,
  }) async {
    try {
      final uid = preferences.uid;
      Response response = await _api.post(
        "${Config.baseUrlApi}${Config.subscriptionPurchase}",
        data: {
          "uid": uid,
          "plan_id": planId,
          "transaction_id": transactionId,
          "payment_gateway": paymentGateway,
          "amount_paid": amountPaid,
        },
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        await fetchSubscriptionStatus();
        if (context.mounted) {
          SnackbarHelper.showSuccess(context, "Premium activated! 🎉");
        }
        return true;
      }
    } catch (e) {
      if (context.mounted) {
        SnackbarHelper.showError(context, "Purchase failed. Please try again.");
      }
    }
    return false;
  }

  /// Get current subscription status
  Future<void> fetchSubscriptionStatus() async {
    try {
      final uid = preferences.uid;
      Response response = await _api.post(
        "${Config.baseUrlApi}${Config.subscriptionStatus}",
        data: {"uid": uid},
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        subscriptionStatus =
            SubscriptionStatus.fromJson(response.data["data"]);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching subscription status: $e");
    }
  }

  /// Get swipe status (remaining swipes)
  Future<void> fetchSwipeStatus() async {
    try {
      final uid = preferences.uid;
      Response response = await _api.post(
        "${Config.baseUrlApi}${Config.swipeStatus}",
        data: {"uid": uid},
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        swipeStatus = SwipeStatus.fromJson(response.data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching swipe status: $e");
    }
  }

  /// Consume a swipe (call before each swipe action)
  /// Returns true if swipe is allowed
  Future<bool> consumeSwipe(BuildContext context) async {
    // If we already know they're unlimited, allow immediately
    if (swipeStatus?.unlimited == true) return true;

    try {
      final uid = preferences.uid;
      Response response = await _api.post(
        "${Config.baseUrlApi}${Config.consumeSwipe}",
        data: {"uid": uid},
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        final data = response.data;
        swipeStatus = SwipeStatus(
          unlimited: data["unlimited"] ?? false,
          remainingSwipes: data["remaining_swipes"] ?? 0,
          dailyLimit: data["daily_limit"] ?? 25,
        );
        notifyListeners();
        return true;
      } else {
        // Limit reached
        notifyListeners();
        return false;
      }
    } catch (e) {
      // On error (429 = limit reached)
      return false;
    }
  }

  bool get isPremium => subscriptionStatus?.isPremium ?? false;
}
