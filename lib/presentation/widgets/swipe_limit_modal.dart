import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/presentation/screens/other/premium/subscription_screen.dart' as premium;

class SwipeLimitModal extends StatelessWidget {
  final int dailyLimit;
  final String? resetsAt;

  const SwipeLimitModal({
    super.key,
    this.dailyLimit = 25,
    this.resetsAt,
  });

  static void show(BuildContext context, {int dailyLimit = 25, String? resetsAt}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SwipeLimitModal(dailyLimit: dailyLimit, resetsAt: resetsAt),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: LColors.tealBg,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: LColors.teal.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.swipe_rounded,
              size: 40,
              color: LColors.teal,
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            "Daily Swipe Limit Reached",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 10),

          // Description
          Text(
            "You've used all $dailyLimit swipes for today.\nUpgrade to Premium for unlimited networking!",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: LColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),

          if (resetsAt != null)
            Text(
              "Resets tomorrow at 12:00 AM",
              style: TextStyle(
                fontSize: 12,
                color: LColors.textSecondary,
              ),
            ),

          const SizedBox(height: 28),

          // Upgrade button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, premium.PremiumPlansScreen.route);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: LColors.teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: const Text(
                "Get Unlimited Access",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Dismiss
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Maybe Later",
              style: TextStyle(color: LColors.textSecondary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
