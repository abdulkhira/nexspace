import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_provider.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/user_profile_provider.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Haversine formula to compute distance in km between two lat/long points
double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const double p = 0.017453292519943295; // Math.PI / 180
  final double a =
      0.5 -
      cos((lat2 - lat1) * p) / 2 +
      cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
  return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
}

/// ── COMPACT PREMIUM HERO ──────────────────────────────────────────────
class PremiumProfileHero extends StatelessWidget {
  final UserDataModel user;
  final bool isOwnProfile;

  const PremiumProfileHero({
    super.key,
    required this.user,
    required this.isOwnProfile,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasPhoto = (user.profilePic ?? '').isNotEmpty;
    final imageUrl = hasPhoto ? user.profilePic!.split(r'$;').first : '';

    // Calculate distance if coordinates are present
    String? distanceText;
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final myLat = homeProvider.lat;
    final myLng = homeProvider.lng;
    if (myLat != null &&
        myLng != null &&
        user.latitude != null &&
        user.longitude != null) {
      try {
        final double latVal = double.parse(myLat.toString());
        final double lngVal = double.parse(myLng.toString());
        final double dist = calculateDistance(
          latVal,
          lngVal,
          user.latitude!,
          user.longitude!,
        );
        distanceText = "${dist.toStringAsFixed(1)} km away";
      } catch (_) {}
    }

    final locationText = [
      if ((user.city ?? '').isNotEmpty) user.city,
      if (distanceText != null) distanceText,
    ].join(' • ');

    final isOnline = user.onlineStatus == 1;

    // Profile completion for own profile ring
    double completion = 0.0;
    if (isOwnProfile) {
      int filled = 0;
      const int total = 8;
      if (user.profilePic != null) filled++;
      if (user.bio != null) filled++;
      if (user.currentRole != null) filled++;
      if (user.industry != null && user.industry!.isNotEmpty) filled++;
      if (user.skills != null && user.skills!.isNotEmpty) filled++;
      if (user.lookingFor != null && user.lookingFor!.isNotEmpty) filled++;
      if (user.city != null) filled++;
      if (user.linkedinUrl != null) filled++;
      completion = filled / total;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF162534), const Color(0xFF0F1E2A)]
              : [const Color(0xFFE6F3F5), Colors.white],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : const Color(0xFFD3ECEF),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Premium Avatar with status dot / completion ring
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: LColors.teal.withOpacity(0.4),
                    width: 2.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: isDark
                      ? const Color(0xFF1E2F3D)
                      : const Color(0xFFB0CDE8),
                  child: ClipOval(
                    child: hasPhoto
                        ? CustomRoundedImage(
                            imageUrl: imageUrl,
                            radius: 40,
                            userName: user.name ?? 'U',
                          )
                        : Text(
                            (user.name?.isNotEmpty == true)
                                ? user.name![0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: LColors.teal,
                            ),
                          ),
                  ),
                ),
              ),
              // Progress indicator for own profile, or Online Status dot for others
              if (isOwnProfile)
                Positioned(
                  bottom: -4,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: LColors.teal,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '${(completion * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                )
              else if (isOnline)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF0F1E2A) : Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Info Block
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name + Verification Badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.name ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : LColors.textPrimary,
                          fontFamily: 'Satoshi-Bold',
                        ),
                      ),
                    ),
                    if (user.isVerify == 1) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        color: LColors.teal,
                        size: 18,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                // Role @ Company
                if ((user.currentRole ?? '').isNotEmpty)
                  Text(
                    user.companyName?.isNotEmpty == true
                        ? "${user.currentRole} @ ${user.companyName}"
                        : user.currentRole!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: LColors.teal,
                    ),
                  ),
                const SizedBox(height: 4),
                // Location + Distance
                if (locationText.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 13,
                        color: isDark ? Colors.white54 : Colors.black45,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          locationText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.white70
                                : LColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (!isOwnProfile && isOnline) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Active now",
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.green.shade600,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ── STAT CHIPS ROW ───────────────────────────────────────────────────
class PremiumStatChips extends StatelessWidget {
  final UserDataModel user;

  const PremiumStatChips({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isVerify = user.isVerify == 1;
    final nexspacesVal = user.coin ?? user.nexspaces ?? 0;
    final expVal = user.experienceYears;
    String? experienceLabel;
    if (expVal != null && expVal.isNotEmpty && expVal != '—') {
      final cleanExp = expVal
          .replaceAll(RegExp(r'years?', caseSensitive: false), '')
          .replaceAll(RegExp(r'experience', caseSensitive: false), '')
          .replaceAll(RegExp(r'yrs?', caseSensitive: false), '')
          .trim();
      experienceLabel = cleanExp.isNotEmpty
          ? "$cleanExp Yrs Exp"
          : "Experience";
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          // Verification Chip
          _chip(
            context,
            isDark,
            isVerify ? Icons.verified_user_rounded : Icons.gpp_maybe_rounded,
            isVerify ? "Verified Badge" : "Unverified",
            isVerify
                ? LColors.teal.withOpacity(0.1)
                : Colors.orange.withOpacity(0.08),
            isVerify ? LColors.teal : Colors.orange,
          ),
          const SizedBox(width: 8),
          // Connections Chip
          _chip(
            context,
            isDark,
            Icons.monetization_on_rounded,
            "$nexspacesVal Connections",
            Colors.amber.withOpacity(0.1),
            Colors.amber.shade700,
          ),
          if (experienceLabel != null) ...[
            const SizedBox(width: 8),
            // Experience Chip
            _chip(
              context,
              isDark,
              Icons.work_history_rounded,
              experienceLabel,
              Colors.blue.withOpacity(0.08),
              Colors.blue.shade700,
            ),
          ],
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    bool isDark,
    IconData icon,
    String label,
    Color bg,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? Colors.white.withOpacity(0.9)
                  : LColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// ── PRIMARY ACTIONS (STICKY ROW) ────────────────────────────────────
class PremiumActionButtons extends StatelessWidget {
  final UserDataModel user;
  final UserProfileProvider provider;
  final VoidCallback onConnectTap;

  const PremiumActionButtons({
    super.key,
    required this.user,
    required this.provider,
    required this.onConnectTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = provider.connectionStatus;
    final isSaved = context.watch<WishlistProvider>().isInWishlist(
      user.id ?? 0,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget actionButton;

    if (status == 'accepted') {
      // Message + Remove Connection
      actionButton = Row(
        children: [
          Expanded(
            child: _btn(
              context,
              "Message",
              Icons.chat_bubble_outline_rounded,
              true,
              () {
                AnalyticsService.logChatOpened(
                  user.id?.toString() ?? '',
                  source: 'profile_page',
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChattingPage(
                      otherUserId: user.id.toString(),
                      resiverUseremail: user.email ?? '',
                      proPic: user.profilePic ?? '',
                      receiverName: user.name ?? 'Unknown User',
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _btn(
              context,
              "Remove Connection",
              Icons.person_remove_rounded,
              false,
              () {
                showDialog(
                  context: context,
                  builder: (BuildContext ctx) {
                    return AlertDialog(
                      title: const Text("Remove Connection"),
                      content: const Text("Are you sure you want to remove this connection?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            final success = await provider.removeConnection();
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Connection removed")),
                              );
                            }
                          },
                          child: const Text("Remove", style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      );
    } else if (user.canChat == 1) {
      actionButton = Row(
        children: [
          Expanded(
            child: _btn(
              context,
              "Message",
              Icons.chat_bubble_outline_rounded,
              true,
              () {
                AnalyticsService.logChatOpened(
                  user.id?.toString() ?? '',
                  source: 'profile_page',
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChattingPage(
                      otherUserId: user.id.toString(),
                      resiverUseremail: user.email ?? '',
                      proPic: user.profilePic ?? '',
                      receiverName: user.name ?? 'Unknown User',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (status == 'pending' || status == 'pending_sent') {
      // Pending with Cancel request
      actionButton = Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF233240) : const Color(0xFFF3F5F7),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isDark ? Colors.white12 : LColors.chipBorder,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.hourglass_bottom_rounded,
                    size: 16,
                    color: isDark ? Colors.white60 : LColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Request Sent",
                    style: TextStyle(
                      color: isDark ? Colors.white60 : LColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _btn(
              context,
              "Cancel",
              Icons.cancel_outlined,
              false,
              () async {
                final success = await provider.removeConnection();
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Connection request cancelled")),
                  );
                }
              },
            ),
          ),
        ],
      );
    } else if (status == 'rejected') {
      actionButton = Row(
        children: [
          Expanded(
            child: _btn(
              context,
              "Send Again",
              Icons.send_rounded,
              true,
              onConnectTap,
            ),
          ),
        ],
      );
    } else if (status == 'pending_received') {
      // Received connection request: show Accept Request & Decline buttons
      actionButton = Row(
        children: [
          Expanded(
            flex: 6,
            child: _btn(
              context,
              "Accept Request",
              Icons.check_circle_outline_rounded,
              true,
              () async {
                final success = await provider.handleConnectionAction(
                  context,
                  'accept',
                );
                if (success) {
                  AnalyticsService.logConnectRequestAccepted(
                    user.id?.toString() ?? '',
                  );
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: _btn(
              context,
              "Decline",
              Icons.cancel_outlined,
              false,
              () async {
                final success = await provider.handleConnectionAction(
                  context,
                  'reject',
                );
                if (success) {
                  AnalyticsService.logConnectRequestRejected(
                    user.id?.toString() ?? '',
                  );
                }
              },
            ),
          ),
        ],
      );
    } else {
      // Connect + Message Outline
      actionButton = Row(
        children: [
          Expanded(
            flex: 6,
            child: _btn(
              context,
              "Connect",
              Icons.person_add_alt_1_rounded,
              true,
              onConnectTap,
            ),
          ),
          // const SizedBox(width: 8),
          // Expanded(
          //   flex: 5,
          //   child: _btn(
          //     context,
          //     "Message",
          //     Icons.chat_bubble_outline_rounded,
          //     false,
          //     () {
          //       // If not connected, show the connect dialog first to encourage connection
          //       onConnectTap();
          //     },
          //   ),
          // ),
        ],
      );
    }

    return Row(
      children: [
        if (actionButton is Expanded)
          actionButton
        else
          Expanded(child: actionButton),
        const SizedBox(width: 10),
        // Save Toggle Button
        GestureDetector(
          onTap: () {
            context.read<WishlistProvider>().toggleWishlist(user.id ?? 0);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isSaved
                  ? Colors.pink.withOpacity(0.08)
                  : (isDark
                        ? const Color(0xFF1E2F3D)
                        : const Color(0xFFF3F7F9)),
              shape: BoxShape.circle,
              border: Border.all(
                color: isSaved
                    ? Colors.pink.withOpacity(0.3)
                    : (isDark ? Colors.white10 : LColors.chipBorder),
                width: 1,
              ),
            ),
            child: Icon(
              isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isSaved
                  ? Colors.pink
                  : (isDark ? Colors.white70 : Colors.black54),
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _btn(
    BuildContext context,
    String label,
    IconData icon,
    bool primary,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: primary
              ? LColors.teal
              : (isDark ? const Color(0xFF162534) : Colors.white),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: primary
                ? LColors.teal
                : (isDark ? Colors.white12 : LColors.tealBorder),
            width: 1,
          ),
          boxShadow: primary
              ? [
                  BoxShadow(
                    color: LColors.teal.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: primary
                  ? Colors.white
                  : (isDark ? LColors.teal : LColors.teal),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: primary
                    ? Colors.white
                    : (isDark
                          ? Colors.white.withOpacity(0.9)
                          : LColors.textPrimary),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ── ANIMATED SLIDING TABS SWITCHER ─────────────────────────────────
class PremiumAnimatedTabs extends StatelessWidget {
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  const PremiumAnimatedTabs({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2F3D) : const Color(0xFFF3F7F9),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: selectedTab == 0
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: LColors.teal,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: LColors.teal.withOpacity(0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => onTabChanged(0),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: selectedTab == 0
                            ? Colors.white
                            : (isDark ? Colors.white60 : Colors.black54),
                      ),
                      child: const Text("Professional"),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => onTabChanged(1),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: selectedTab == 1
                            ? Colors.white
                            : (isDark ? Colors.white60 : Colors.black54),
                      ),
                      child: const Text("Personal"),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ── MUTUAL CONTEXT ──────────────────────────────────────────────────
class MutualContextWidget extends StatelessWidget {
  final UserDataModel user;
  final UserDataModel myUser;

  const MutualContextWidget({
    super.key,
    required this.user,
    required this.myUser,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 1. Calculate common industry
    final commonIndustries = <String>[];
    if (user.industry != null && myUser.industry != null) {
      for (final ind in user.industry!) {
        if (myUser.industry!.contains(ind)) {
          commonIndustries.add(ind);
        }
      }
    }

    // 2. Calculate common languages
    final commonLanguages = <String>[];
    if (user.language != null && myUser.language != null) {
      for (final lang in user.language!) {
        if (myUser.language!.contains(lang)) {
          commonLanguages.add(lang);
        }
      }
    }

    // 3. Retrieve mutual connections count from API
    final int mutualConnections = user.mutualConnections ?? 0;

    final overlaps = [
      "Have $mutualConnections mutual connections",
      if (commonIndustries.isNotEmpty)
        "Both work in ${commonIndustries.join(', ')}"
      else if (user.industry != null && user.industry!.isNotEmpty)
        "Works in ${user.industry!.first}",
      if (user.bothCheckedInSpaceName != null &&
          user.bothCheckedInSpaceName!.isNotEmpty)
        "Both checked into ${user.bothCheckedInSpaceName}"
      else if (user.checkedInSpaceName != null &&
          user.checkedInSpaceName!.isNotEmpty)
        "Checked into ${user.checkedInSpaceName}",
      if (commonLanguages.isNotEmpty)
        "Both speak ${commonLanguages.join(', ')}",
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF11222E) : const Color(0xFFF0F9FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.06)
              : const Color(0xFFCBE9EC),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.people_outline_rounded,
                color: LColors.teal,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                "You both:",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : LColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Column(
            children: overlaps.map((point) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "• ",
                      style: TextStyle(
                        color: LColors.teal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        point,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// ── SKILLS WRAP (WITH EXPAND STATE) ──────────────────────────────────
class SkillsWrapWidget extends StatefulWidget {
  final List<String> skills;

  const SkillsWrapWidget({super.key, required this.skills});

  @override
  State<SkillsWrapWidget> createState() => _SkillsWrapWidgetState();
}

class _SkillsWrapWidgetState extends State<SkillsWrapWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skills = widget.skills;

    if (skills.isEmpty) {
      return Text(
        "No skills listed",
        style: TextStyle(
          fontSize: 13,
          color: isDark ? Colors.white30 : Colors.black38,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    final visibleSkills = _expanded ? skills : skills.take(4).toList();
    final remainingCount = skills.length - visibleSkills.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...visibleSkills.map(
              (skill) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2F3D)
                      : const Color(0xFFE6F3F5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  skill,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? Colors.white.withOpacity(0.9)
                        : LColors.textPrimary,
                  ),
                ),
              ),
            ),
            if (remainingCount > 0)
              GestureDetector(
                onTap: () => setState(() => _expanded = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: LColors.teal,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    "+$remainingCount More",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            if (_expanded && skills.length > 4)
              GestureDetector(
                onTap: () => setState(() => _expanded = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white12 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    "Show Less",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// ── LOCKED CONTENT BLUR GATED CARD ───────────────────────────────────
class LockedPreviewCard extends StatelessWidget {
  final UserDataModel user;
  final VoidCallback onConnectTap;

  const LockedPreviewCard({
    super.key,
    required this.user,
    required this.onConnectTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dummySkills = (user.skills?.isNotEmpty == true)
        ? user.skills!
        : ["Flutter", "Leadership", "Finance", "Startup", "Marketing"];
    final dummyGoals = (user.lookingFor?.isNotEmpty == true)
        ? user.lookingFor!
        : ["Networking", "Co-Founder", "Collaboration"];

    final cardBg = isDark ? const Color(0xFF1A2733) : Colors.white;
    final borderColor = isDark ? Colors.white10 : LColors.chipBorder;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: LShadows.subtle,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Blurred backdrop content
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 220),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Opacity(
                  opacity: 0.40,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Skills & Expertise",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: dummySkills
                            .map((s) => Chip(label: Text(s)))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Looking For",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: dummyGoals
                            .map((g) => Chip(label: Text(g)))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Blur Glassmorphism Overlay
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                child: Container(
                  color: cardBg.withOpacity(0.65),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: LColors.teal.withOpacity(0.12),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: LColors.teal.withOpacity(0.25),
                          ),
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          color: LColors.teal,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Connect to view full profile',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : LColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Skills, interests and goals are visible to connections only.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? LColors.textSecondaryDk
                              : LColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: onConnectTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: LColors.teal,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: LColors.teal.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Text(
                            "Connect Now",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ── BRANDED SOCIAL LINKS BUTTONS ────────────────────────────────────
class PremiumSocialButtons extends StatelessWidget {
  final UserDataModel user;

  const PremiumSocialButtons({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        if (user.linkedinUrl?.isNotEmpty == true) ...[
          _socialIcon(
            context,
            "assets/icons/linkedin.svg",
            const Color(0xFF0077B5),
            user.linkedinUrl!,
          ),
          const SizedBox(width: 12),
        ],
        if (user.instagramUrl?.isNotEmpty == true) ...[
          _socialIcon(
            context,
            "assets/icons/instagram.svg",
            const Color(0xFFE1306C),
            user.instagramUrl!,
          ),
          const SizedBox(width: 12),
        ],
        if (user.facebookUrl?.isNotEmpty == true) ...[
          _socialIcon(
            context,
            "assets/icons/facebook.svg",
            const Color(0xFF1877F2),
            user.facebookUrl!,
          ),
        ],
      ],
    );
  }

  Widget _socialIcon(
    BuildContext context,
    String svgPath,
    Color color,
    String rawUrl,
  ) {
    return GestureDetector(
      onTap: () async {
        String url = rawUrl.trim();
        if (!url.contains("http")) {
          url = "https://$url";
        }
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      },
      child: Container(
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: SvgPicture.asset(
          svgPath,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
      ),
    );
  }
}
