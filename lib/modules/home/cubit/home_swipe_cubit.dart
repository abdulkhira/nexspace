import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/homemodel.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/screens/other/premium/subscription_provider.dart';
import 'package:provider/provider.dart';

class HomeSwipeCubit extends Cubit<int> {
  HomeSwipeCubit() : super(0);

  void resetIndex() => emit(0);

  void swipeRight(HomeModel data, BuildContext context) async {
    final index = state;
    if (index >= data.profilelist!.length) return;

    // Check swipe limit before allowing a LIKE
    final subProvider = context.read<SubscriptionProvider>();
    final allowed = await subProvider.consumeSwipe(context);
    if (!allowed) {
      _showSwipeLimitModal(context, subProvider);
      return;
    }

    context.read<HomeProvider>().likeButton(data.profilelist![index], context);
    emit(index + 1);
  }

  void swipeLeft(HomeModel data, BuildContext context) {
    final index = state;
    if (index >= data.profilelist!.length) return;

    context
        .read<HomeProvider>()
        .cancleButton(data.profilelist![index].profileId.toString(), context);

    emit(index + 1);
  }

  void _showSwipeLimitModal(BuildContext context, SubscriptionProvider sub) {
    final status = sub.swipeStatus;
    final limit = status?.dailyLimit ?? 25;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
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
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            // Icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: LColors.teal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.swipe_rounded,
                  size: 36, color: LColors.teal),
            ),
            const SizedBox(height: 20),
            Text(
              "Daily Swipe Limit Reached",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "You've used all $limit swipes for today.\nUpgrade to Premium for unlimited networking.",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: LColors.textSecondary,
                    height: 1.5,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // Benefits row
            _benefitRow(
                context, Icons.all_inclusive_rounded, "Unlimited daily swipes"),
            _benefitRow(context, Icons.visibility_rounded,
                "See who viewed your profile"),
            _benefitRow(
                context, Icons.rocket_launch_rounded, "Profile boost credits"),
            _benefitRow(
                context, Icons.star_rounded, "Priority recommendations"),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/premiumPlansScreen');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: LColors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Get Unlimited Access",
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Maybe later",
                style: TextStyle(color: LColors.textSecondary, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _benefitRow(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: LColors.teal),
          const SizedBox(width: 10),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
