import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/homemodel.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/cubit/home_states_old.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';
import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';

class LikeMatchScreen extends StatefulWidget {
  static const String likeMatchScreenRoute = "/likeMatchScreen";
  const LikeMatchScreen({super.key});

  @override
  State<LikeMatchScreen> createState() => _LikeMatchScreenState();
}

class _LikeMatchScreenState extends State<LikeMatchScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'like_match_screen';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BlocProvider.of<HomePageCubit>(context).initforHome(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const LAppBar(title: 'People who liked you'),
      body: BlocBuilder<HomePageCubit, HomePageStates>(
        builder: (context, state) {
          if (state is HomeLoadingState) {
            return const Center(child: CircularProgressIndicator(color: LColors.teal));
          }

          final likedUsers = state is HomeCompleteState ? (state.homeData.totalliked ?? []) : <UserProfileData>[];

          if (likedUsers.isEmpty) {
            return _emptyState(context);
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: likedUsers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, i) => _profileCard(context, likedUsers[i]),
          );
        },
      ),
    );
  }

  Widget _profileCard(BuildContext context, UserProfileData user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? LColors.surfaceDark : LColors.surface,
        borderRadius: BorderRadius.circular(LRadius.lg),
        boxShadow: LShadows.subtle,
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.06) : LColors.chipBorder),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, UserProfilePage.profilePageRoute,
                arguments: {'profileId': user.profileId}),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: LColors.tealBorder, width: 1.5),
              ),
              child: ClipOval(
                child: CustomRoundedImage(
                  imageUrl: user.profileImages?.first ?? '',
                  radius: 28, userName: user.profileName ?? '',
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.profileName ?? '',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                      color: isDark ? Colors.white : LColors.textPrimary)),
              if ((user.currentRole ?? '').isNotEmpty) ...[const SizedBox(height: 2),
                Text(user.currentRole ?? '',
                    style: const TextStyle(fontSize: 12, color: LColors.teal, fontWeight: FontWeight.w600))],
              if ((user.matchRatio ?? 0) > 0) ...[const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.bolt_rounded, size: 13, color: LColors.teal),
                  const SizedBox(width: 2),
                  Text('${user.matchRatio}% match',
                      style: const TextStyle(fontSize: 11, color: LColors.teal, fontWeight: FontWeight.w700)),
                ])],
            ]),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              showConnectionRequestBottomSheet(
                context: context,
                userId: user.profileId.toString(),
                userName: user.profileName ?? '',
                userProfilePic: user.profileImages?.isNotEmpty == true ? user.profileImages!.first : null,
                userRole: user.currentRole,
                onResult: (success) {
                  if (success) {
                    BlocProvider.of<HomePageCubit>(context).initforHome(context);
                  }
                },
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: LColors.teal,
                borderRadius: BorderRadius.circular(LRadius.pill),
                boxShadow: LShadows.button,
              ),
              child: const Text('Connect',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? LColors.chipBgDark : LColors.tealBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite_outline_rounded, size: 40, color: LColors.teal),
          ),
          const SizedBox(height: 16),
          Text('No likes yet',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : LColors.textPrimary)),
          const SizedBox(height: 8),
          Text("When someone likes your profile, you'll see them here.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: isDark ? LColors.textSecondaryDk : LColors.textSecondary)),
          const SizedBox(height: 24),
          LPrimaryButton(label: 'Explore people', icon: Icons.explore_rounded, onTap: () => Navigator.pop(context)),
        ]),
      ),
    );
  }
}
