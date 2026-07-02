import 'package:flutter/material.dart';
import 'package:flutter_glide/flutter_glide.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/wishlist_model.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:nexspace/modules/nexspaces/widgets/connected_user_card.dart'; // for InteractiveScale
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/modules/connections/cubit/connection_cubit.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  static const String wishlistScreenRoute = '/wishlistScreen';

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    AnalyticsService.logWishlistScreenViewed();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WishlistProvider>().fetchWishlist();
      context.read<WishlistProvider>().clearNewItemBadge();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // Premium custom App Bar with title & subtitle
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(MediaQuery.of(context).padding.top + 64),
        child: SafeArea(
          bottom: false,
          child: Container(
            margin: const EdgeInsets.only(top: 8, bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.08)
                          : LColors.chipBg,
                      borderRadius: BorderRadius.circular(LRadius.sm),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.10)
                            : LColors.chipBorder,
                      ),
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: isDark ? Colors.white : LColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppLocalizations.of(context)?.translate('Favourites') ??
                            'Favourites',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : LColors.textPrimary,
                          fontFamily: 'Satoshi-Bold',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'People you care about',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? const Color(0xFF9DB8C9)
                              : LColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<WishlistProvider>().fetchWishlist(),
        color: LColors.teal,
        child: Consumer<WishlistProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(
                  child: CircularProgressIndicator(color: LColors.teal));
            }

            if (provider.wishlist.isEmpty) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: MediaQuery.of(context).size.height - 240,
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E2D3D)
                                : LColors.tealBg,
                            borderRadius: BorderRadius.circular(LRadius.lg),
                            border: Border.all(
                              color:
                                  isDark ? Colors.white12 : LColors.tealBorder,
                            ),
                          ),
                          child: const Icon(
                            Icons.favorite_border_rounded,
                            size: 32,
                            color: LColors.teal,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          AppLocalizations.of(context)?.translate(
                                  'Save interesting professionals for quick access') ??
                              'Save interesting professionals for quick access',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color:
                                isDark ? Colors.white : const Color(0xFF0D1B26),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(context)?.translate(
                                  'People you favourite will appear here') ??
                              'People you favourite will appear here',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? const Color(0xFF9DB8C9)
                                : LColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: [
                // Info banner card at top
                // Container(
                //   margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                //   padding: const EdgeInsets.all(14),
                //   decoration: BoxDecoration(
                //     color: isDark
                //         ? const Color(0xFF1E2D3D)
                //         : const Color(0xFFEFF4FF),
                //     borderRadius: BorderRadius.circular(16),
                //   ),
                //   child: Row(
                //     children: [
                //       Container(
                //         width: 36,
                //         height: 36,
                //         decoration: BoxDecoration(
                //           color: isDark
                //               ? const Color(0xFF2E3D4D)
                //               : const Color(0xFFDCE9FF),
                //           shape: BoxShape.circle,
                //         ),
                //         child: const Icon(
                //           Icons.favorite_rounded,
                //           size: 16,
                //           color: Color(0xFF004D65),
                //         ),
                //       ),
                //       const SizedBox(width: 12),
                //       const Expanded(
                //         child: Text(
                //           'Your favourite connections will always be at the top for quick access.',
                //           style: TextStyle(
                //             fontSize: 12,
                //             fontWeight: FontWeight.w500,
                //             color: Color(0xFF004D65),
                //             height: 1.4,
                //           ),
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                // // Favourites cards list
                Expanded(
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: provider.wishlist.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final user = provider.wishlist[index];
                      return PremiumWishlistCard(
                        data: user,
                        onRemove: () {
                          AnalyticsService.logProfileUnwishlisted(
                              user.profileId.toString());
                          context
                              .read<WishlistProvider>()
                              .removeWishlist(user.profileId);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Pop scale animated like button
class AnimatedHeartButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onTap;
  const AnimatedHeartButton(
      {super.key, required this.isLiked, required this.onTap});

  @override
  State<AnimatedHeartButton> createState() => _AnimatedHeartButtonState();
}

class _AnimatedHeartButtonState extends State<AnimatedHeartButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _controller.forward(from: 0.0);
        widget.onTap();
      },
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Icon(
            widget.isLiked
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            color:
                widget.isLiked ? const Color(0xFFE53935) : Colors.grey.shade400,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class PremiumWishlistCard extends StatefulWidget {
  final WishlistUser data;
  final VoidCallback onRemove;
  const PremiumWishlistCard(
      {super.key, required this.data, required this.onRemove});

  @override
  State<PremiumWishlistCard> createState() => _PremiumWishlistCardState();
}

class _PremiumWishlistCardState extends State<PremiumWishlistCard> {
  bool _isLiked = true;
  bool _isHandlingAction = false;

  String _initials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  void _showConnectSheet(BuildContext context, WishlistUser user) {
    showConnectionRequestBottomSheet(
      context: context,
      userId: user.profileId.toString(),
      userName: user.name,
      userProfilePic: user.profilePic,
      userRole: user.currentRole,
      onResult: (success) {
        if (success) {
          context
              .read<WishlistProvider>()
              .fetchWishlist(forceRefresh: true);
        }
      },
    );
  }

  Widget _buildActionButtons(
      BuildContext context, WishlistUser data, bool isDark, Color textColor) {
    final viewProfileBtn = Expanded(
      child: InteractiveScale(
        onTap: () {
          Navigator.pushNamed(
            context,
            UserProfilePage.profilePageRoute,
            arguments: {"profileId": data.profileId},
          );
        },
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(
              color: LColors.teal.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_outline_rounded, size: 14, color: LColors.teal),
              const SizedBox(width: 6),
              const Text(
                'View Profile',
                style: TextStyle(
                  color: LColors.teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    switch (data.connectionStatus) {
      case 'accepted':
        return Row(
          children: [
            viewProfileBtn,
            const SizedBox(width: 10),
            Expanded(
              child: InteractiveScale(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChattingPage(
                        proPic: data.profilePic,
                        otherUserId: data.profileId.toString(),
                        resiverUseremail: data.name,
                        receiverName: data.name,
                      ),
                    ),
                  );
                },
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: LColors.teal,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: LColors.teal.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_bubble_outline_rounded,
                          size: 14, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        AppLocalizations.of(context)?.translate("Message") ??
                            'Message',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

      case 'pending':
        return Row(
          children: [
            viewProfileBtn,
            const SizedBox(width: 10),
            Expanded(
              child: InteractiveScale(
                onTap: () {
                  SnackbarHelper.showInfo(context, "Connection request is pending");
                },
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : LColors.chipBg,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.05)
                          : LColors.chipBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.hourglass_empty_rounded,
                          size: 14,
                          color: isDark ? Colors.white38 : LColors.textHint),
                      const SizedBox(width: 6),
                      Text(
                        'Request Pending',
                        style: TextStyle(
                          color: isDark ? Colors.white38 : LColors.textHint,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

      case 'received':
        return Row(
          children: [
            Expanded(
              child: InteractiveScale(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    UserProfilePage.profilePageRoute,
                    arguments: {"profileId": data.profileId},
                  );
                },
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: LColors.teal.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    'View Profile',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LColors.teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: InteractiveScale(
                onTap: _isHandlingAction
                    ? null
                    : () async {
                        setState(() => _isHandlingAction = true);
                        await context.read<ConnectionCubit>().handleRequest(
                              context,
                              profileId: data.profileId.toString(),
                              action: 'reject',
                              currentType: 'received',
                            );
                        if (mounted) {
                          await context
                              .read<WishlistProvider>()
                              .fetchWishlist(forceRefresh: true);
                          setState(() => _isHandlingAction = false);
                        }
                      },
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.15)
                          : LColors.chipBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    'Decline',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : LColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: InteractiveScale(
                onTap: _isHandlingAction
                    ? null
                    : () async {
                        setState(() => _isHandlingAction = true);
                        await context.read<ConnectionCubit>().handleRequest(
                              context,
                              profileId: data.profileId.toString(),
                              action: 'accept',
                              currentType: 'received',
                            );
                        if (mounted) {
                          await context
                              .read<WishlistProvider>()
                              .fetchWishlist(forceRefresh: true);
                          setState(() => _isHandlingAction = false);
                        }
                      },
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: LColors.teal,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: LColors.teal.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    'Accept',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );

      case 'none':
      default:
        return Row(
          children: [
            viewProfileBtn,
            const SizedBox(width: 10),
            Expanded(
              child: InteractiveScale(
                onTap: () => _showConnectSheet(context, data),
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: LColors.teal,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: LColors.teal.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_rounded,
                          size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'Connect',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final hasPhoto = data.profilePic.isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bodyBg = isDark ? const Color(0xFF1A2733) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0D1B26);
    final subtitleColor =
        isDark ? const Color(0xFF9DB8C9) : const Color(0xFF4A6074);

    // Online status
    final isOnline = data.onlineStatus == 1;

    return InteractiveScale(
      onTap: () {
        Navigator.pushNamed(
          context,
          UserProfilePage.profilePageRoute,
          arguments: {"profileId": data.profileId},
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bodyBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.06)
                : const Color(0xFFEFF4FF),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section: Avatar + Details + Favorite/Menu actions
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Circular Profile Avatar with status indicator
                Stack(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFB0CDE8),
                        border: Border.all(
                          color: isDark
                              ? Colors.white24
                              : Colors.black.withOpacity(0.05),
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: hasPhoto
                            ? GlideImage(
                                data.profilePic,
                                fit: BoxFit.cover,
                                placeholder: const SizedBox.shrink(),
                                shimmerBaseColor: const Color(0xFFB0CDE8),
                                shimmerHighlightColor: const Color(0xFFD6E9F5),
                                errorWidget: Center(
                                  child: Text(
                                    _initials(data.name),
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: LColors.teal),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  _initials(data.name),
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: LColors.teal),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 1,
                      right: 1,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: isOnline
                              ? const Color(0xFF4CAF50)
                              : const Color(0xFF9E9E9E),
                          shape: BoxShape.circle,
                          border: Border.all(color: bodyBg, width: 1.8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                // Text details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              data.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                fontFamily: 'Satoshi-Bold',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedHeartButton(
                            isLiked: _isLiked,
                            onTap: () {
                              setState(() {
                                _isLiked = false;
                              });
                              Future.delayed(const Duration(milliseconds: 250),
                                  () {
                                widget.onRemove();
                              });
                            },
                          ),
                          const SizedBox(width: 4),
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_vert_rounded,
                              color: subtitleColor.withOpacity(0.7),
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 150),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (val) {
                              if (val == 'remove') {
                                setState(() {
                                  _isLiked = false;
                                });
                                Future.delayed(
                                    const Duration(milliseconds: 250), () {
                                  widget.onRemove();
                                });
                              } else if (val == 'profile') {
                                Navigator.pushNamed(
                                  context,
                                  UserProfilePage.profilePageRoute,
                                  arguments: {"profileId": data.profileId},
                                );
                              } else if (val == 'share') {
                                Share.share(
                                    "Check out ${data.name}'s profile on NexSpace!");
                              }
                            },
                            itemBuilder: (BuildContext context) => [
                              PopupMenuItem(
                                value: 'profile',
                                child: Row(
                                  children: [
                                    Icon(Icons.person_outline_rounded,
                                        size: 16, color: textColor),
                                    const SizedBox(width: 8),
                                    const Text('View Profile',
                                        style: TextStyle(fontSize: 13)),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'share',
                                child: Row(
                                  children: [
                                    Icon(Icons.share_rounded,
                                        size: 16, color: textColor),
                                    const SizedBox(width: 8),
                                    const Text('Share Profile',
                                        style: TextStyle(fontSize: 13)),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'remove',
                                child: Row(
                                  children: [
                                    Icon(Icons.favorite_border_rounded,
                                        size: 16, color: LColors.red),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Remove Favourite',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: LColors.red,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      if (data.currentRole.isNotEmpty)
                        Text(
                          data.currentRole,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: subtitleColor,
                          ),
                        ),
                      const SizedBox(height: 2),
                      if (data.companyName.isNotEmpty)
                        Text(
                          data.companyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: subtitleColor.withOpacity(0.85),
                          ),
                        ),
                      const SizedBox(height: 4),
                      if (data.distance.isNotEmpty)
                        Row(
                          children: [
                            const Text('📍 ', style: TextStyle(fontSize: 11)),
                            Text(
                              '${data.distance} away',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: subtitleColor.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildActionButtons(context, data, isDark, textColor),
          ],
        ),
      ),
    );
  }
}
