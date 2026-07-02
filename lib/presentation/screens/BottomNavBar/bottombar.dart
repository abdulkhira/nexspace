import 'package:flutter/services.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/firebase_notification_helper.dart';
import 'package:nexspace/modules/nexspaces/screens/browse_screen.dart';
import 'package:nexspace/core/network/deep_link_service.dart';
import 'package:nexspace/modules/spaces/screens/spaces_list_screen.dart';
import 'package:nexspace/modules/chat/screens/chats_screen.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/modules/home/screens/home_screen.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/notification/notification_provider.dart';
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_provider.dart';
import 'package:nexspace/modules/profile/screens/profile_page.dart';
import 'package:nexspace/modules/settings/screens/settings_screen.dart';
import 'package:nexspace/presentation/firebase/chatting_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/data/localdatabase.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/modules/connections/screens/connection_request_screen.dart';
import 'package:nexspace/presentation/screens/Splash_Bording/auth_screen.dart';
import 'package:nexspace/presentation/screens/other/editProfile/editprofile.dart';
import 'package:nexspace/presentation/screens/other/qr/qr_code_screen.dart';
import 'package:nexspace/modules/skipped/screens/skipped_users_screen.dart';
import 'package:nexspace/presentation/screens/other/settings/help_center.dart';
import 'package:nexspace/modules/map/screens/map_screen.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

class BottomBar extends StatefulWidget {
  static const String bottomBarRoute = "/bottomBar";
  final int initialIndex;
  const BottomBar({super.key, this.initialIndex = 0});

  @override
  State<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  static const List<String> _labels = [
    "Home",
    "My Connections",
    "Explore",
    "Chats",
    "More",
  ];

  static const List<String> _icons = [
    "assets/icons/Home.svg",
    "assets/icons/people.svg",
    "assets/icons/Location.svg",
    "assets/icons/chat 2.svg",
    "assets/icons/More Circle.svg",
  ];

  late HomeProvider homeProvider;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Tracks which tabs have been visited — pages are built lazily
  final Set<int> _visitedTabs = {};
  // Cache built pages so they are not rebuilt on revisit
  final Map<int, Widget> _pageCache = {};

  static Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const BrowesPage();
      case 2:
        return const MapScreen();
      case 3:
        return const ChatScreen();
      case 4:
        return const SettingsScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  void initState() {
    super.initState();

    homeProvider = Provider.of<HomeProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeProvider.setSelectPage(widget.initialIndex);

      if (pendingNotificationData != null) {
        final data = pendingNotificationData!;
        pendingNotificationData = null;
        Future.delayed(const Duration(milliseconds: 500), () {
          routeNotification(data);
        });
      }

      homeProvider.getCurrentLatAndLong(context).then((_) {
        homeProvider.startLocationUpdates();
      });
      homeProvider.localData(context);

      // Initialize dynamic deep link listener and run deferred detection checks
      DeepLinkService().init();
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          DeepLinkService().checkDeferredAttribution();
        }
      });

      // Staggered background preloading to prevent network congestion at startup
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          context.read<WishlistProvider>().fetchWishlist();
        }
      });
      Future.delayed(const Duration(milliseconds: 3000), () {
        if (mounted) {
          context.read<NotificationProvider>().getNotification(context);
        }
      });
      Future.delayed(const Duration(milliseconds: 4500), () {
        if (mounted) {
          context.read<ChattingProvider>().getChatUserList(context);
        }
      });
    });
    _visitedTabs.add(widget.initialIndex);
    _pageCache[widget.initialIndex] = _buildPage(widget.initialIndex);
  }

  DateTime? lastBackPress;

  @override
  void dispose() {
    homeProvider.stopLocationUpdates();
    super.dispose();
  }

  void onTabTap(int index) {
    // Dismiss keyboard when switching screen
    FocusScope.of(context).unfocus();

    if (!_visitedTabs.contains(index)) {
      _visitedTabs.add(index);
      _pageCache[index] = _buildPage(index);
    }
    // Analytics: track which tab was tapped
    AnalyticsService.logTabSwitched(_labels[index], index);
    homeProvider.setSelectPage(index);
  }

  @override
  Widget build(BuildContext context) {
    homeProvider = Provider.of<HomeProvider>(context);
    final currentIndex = homeProvider.selectPageIndex;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        final homeProvider = Provider.of<HomeProvider>(context, listen: false);

        if (homeProvider.selectPageIndex == 2) {
          showDialog(
            context: context,
            builder: (ctx) {
              final isDark = Theme.of(ctx).brightness == Brightness.dark;
              return AlertDialog(
                backgroundColor: isDark
                    ? const Color(0xFF1E2733)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Text(
                  "Exiting Map",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                content: Text(
                  "Are you sure you want to exit from Map exploration?",
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(
                      "Cancel",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      homeProvider.setSelectPage(0);
                    },
                    child: const Text(
                      "Exit",
                      style: TextStyle(
                        color: LColors.teal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        } else if (homeProvider.selectPageIndex != 0) {
          homeProvider.setSelectPage(0);
        } else {
          if (lastBackPress == null ||
              DateTime.now().difference(lastBackPress!) >
                  const Duration(seconds: 2)) {
            lastBackPress = DateTime.now();
            SnackbarHelper.showInfo(context, "Press back again to exit");
          } else {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _buildDrawer(context),
        body: Stack(
          children: List.generate(5, (i) {
            final built = _pageCache.containsKey(i);
            return Offstage(
              offstage: currentIndex != i,
              child: built ? _pageCache[i]! : const SizedBox.shrink(),
            );
          }),
        ),
        extendBody: false,
        bottomNavigationBar: _buildBottomBar(context, currentIndex, onTabTap),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final user = homeProvider.userlocalData.userLogin;
    final bgColor = isDark ? const Color(0xFF111E28) : LColors.background;

    return Drawer(
      backgroundColor: bgColor,
      child: SafeArea(
        child: Column(
          children: [
            // ── Profile Header ──────────────────────────────────────────
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                AnalyticsService.logOwnProfileViewed();
                Navigator.pushNamed(context, ProfilePage.profilePageRoute);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF1A2D3E), const Color(0xFF111E28)]
                        : [LColors.teal.withOpacity(0.08), LColors.background],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark
                          ? Colors.white.withOpacity(0.07)
                          : LColors.chipBorder,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: LColors.teal, width: 2.5),
                          ),
                          child: ClipOval(
                            child: CustomRoundedImage(
                              imageUrl: user?.profilePic ?? '',
                              radius: 30,
                              userName: user?.name ?? '',
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.green.shade400,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF1A2D3E)
                                    : Colors.white,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.white
                                  : LColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          if (user?.currentRole?.isNotEmpty == true)
                            Text(
                              user!.currentRole!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? LColors.textSecondaryDk
                                    : LColors.textSecondary,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.remove_red_eye_outlined,
                                size: 11,
                                color: LColors.teal,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'View Profile',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: LColors.teal,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? Colors.white24 : LColors.textHint,
                    ),
                  ],
                ),
              ),
            ),

            // ── Quick Actions Row ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Row(
                children: [
                  _quickAction(
                    context,
                    isDark: isDark,
                    icon: Icons.edit_outlined,
                    label: 'Edit Profile',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(
                        context,
                        EditProfile.editProfileRoute,
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  _quickAction(
                    context,
                    isDark: isDark,
                    icon: Icons.qr_code_2_rounded,
                    label: 'My QR Code',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QrCodeScreen(
                            qrData: preferences.uid,
                            title: 'My QR Code',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── Menu Items ───────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CONNECT
                    _drawerSectionHeader(context, 'Connect'),
                    const SizedBox(height: 8),
                    _drawerTile(
                      context,
                      Icons.people_outline,
                      'Connection Requests',
                      () {
                        Navigator.pop(context);
                        AnalyticsService.logConnectionRequestScreenViewed();
                        Navigator.pushNamed(
                          context,
                          ConnectionRequestScreen.route,
                        );
                      },
                    ),
                    // _drawerTile(context, Icons.favorite_outline_rounded, 'Favourites', () {
                    //   Navigator.pop(context);
                    //   AnalyticsService.logWishlistScreenViewed();
                    //   Navigator.pushNamed(context, WishlistScreen.wishlistScreenRoute);
                    // }),
                    // _drawerTile(context, Icons.share_outlined, 'Invite Friends', () {
                    //   Navigator.pop(context);
                    //   AnalyticsService.logInviteFriendsTapped();
                    //   _showInviteDialog(context);
                    // }),
                    _drawerTile(
                      context,
                      Icons.swipe_left_outlined,
                      'Skipped Profiles',
                      () {
                        Navigator.pop(context);
                        AnalyticsService.logSkippedProfilesViewed();
                        Navigator.pushNamed(context, SkippedUsersScreen.route);
                      },
                    ),
                    // const SizedBox(height: 20),

                    // // DISCOVER
                    // _drawerSectionHeader(context, 'Discover'),
                    // const SizedBox(height: 8),
                    // _drawerTile(context, Icons.location_city_outlined, 'Spaces', () {
                    //   Navigator.pop(context);
                    //   AnalyticsService.logSpacesScreenViewed();
                    //   Navigator.pushNamed(context, SpacesListScreen.route);
                    // }),
                    // _drawerTile(context, Icons.phone_in_talk_outlined, 'Import Contacts', () {
                    //   Navigator.pop(context);
                    //   Navigator.pushNamed(context, FindPeopleScreen.findPeopleScreenRoute);
                    // }),
                    // _drawerTile(context, Icons.star_border_rounded, 'Subscription', () {
                    //   Navigator.pop(context);
                    //   AnalyticsService.logPremiumScreenViewed(source: 'drawer');
                    //   Navigator.pushNamed(context, SubscriptionScreen.subscriptionScreenRoute);
                    // }),
                    const SizedBox(height: 20),

                    // LEGAL & SUPPORT
                    _drawerSectionHeader(context, 'Support & Legal'),
                    const SizedBox(height: 8),
                    _drawerTile(
                      context,
                      Icons.help_outline_rounded,
                      'Help Center',
                      () {
                        Navigator.pop(context);
                        Navigator.pushNamed(
                          context,
                          HelpCenterScreen.helpCenterScreenRoute,
                        );
                      },
                    ),
                    // _drawerTile(context, Icons.quiz_outlined, 'FAQs', () {
                    //   Navigator.pop(context);
                    //   AnalyticsService.logFaqScreenViewed();
                    //   Navigator.pushNamed(context, FaqsPage.faqsPageRoute);
                    // }),
                    // _drawerTile(context, Icons.support_agent_outlined, 'Contact Support', () {
                    //   Navigator.pop(context);
                    //   AnalyticsService.logContactSupportTapped();
                    //   Navigator.pushNamed(context, ContactUsPage.contactUsPageRoute);
                    // }),
                    // _drawerTile(context, Icons.privacy_tip_outlined, 'Privacy Policy', () {
                    //   Navigator.pop(context);
                    //   Navigator.pushNamed(context, PrivacyPolicyPage.privacyPolicyPageRoute);
                    // }),
                    // _drawerTile(context, Icons.gavel_outlined, 'Terms & Conditions', () {
                    //   Navigator.pop(context);
                    //   Navigator.pushNamed(context, TermsAndConditionsPage.termsAndConditionsPageRoute);
                    // }),
                    const SizedBox(height: 20),

                    // APP
                    _drawerSectionHeader(context, 'App'),
                    const SizedBox(height: 8),
                    _drawerTile(
                      context,
                      Icons.settings_outlined,
                      'Settings',
                      () {
                        Navigator.pop(context);
                        onTabTap(4);
                      },
                    ),
                    const SizedBox(height: 8),
                    _drawerTile(context, Icons.logout, 'Logout', () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Logout'),
                          content: const Text(
                            'Are you sure you want to logout?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                AnalyticsService.logLogout();
                                AnalyticsService.clearUser();
                                Preferences.clear();
                                preferences.clear();
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AuthScreen.authScreenRoute,
                                  (r) => false,
                                );
                              },
                              child: Text(
                                'Logout',
                                style: TextStyle(color: Colors.red.shade400),
                              ),
                            ),
                          ],
                        ),
                      );
                    }, isLogout: true),
                  ],
                ),
              ),
            ),

            // ── App Version Footer ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'NexSpace v1.1',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white24 : LColors.textHint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInviteDialog(BuildContext context) {
    final uid = preferences.uid;
    final link = 'https://nexspace.com/ref/$uid';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Invite Friends'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Share your referral link with friends and grow your network!',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LColors.teal.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: LColors.teal.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      link,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : LColors.textPrimary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: link));
                      Navigator.pop(dialogCtx);
                      SnackbarHelper.showSuccess(
                        context,
                        'Referral link copied!',
                      );
                    },
                    child: Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: LColors.teal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('Close', style: TextStyle(color: LColors.teal)),
          ),
        ],
      ),
    );
  }

  Widget _quickAction(
    BuildContext context, {
    required bool isDark,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? LColors.surfaceDark : LColors.surface,
            borderRadius: BorderRadius.circular(LRadius.md),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : LColors.chipBorder,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: LColors.teal),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : LColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerSectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
        color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
      ),
    );
  }

  Widget _drawerTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isLogout = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isLogout
        ? Colors.red.shade400
        : (isDark ? Colors.white : LColors.textPrimary);
    final iconColor = isLogout ? Colors.red.shade400 : LColors.teal;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? LColors.surfaceDark : LColors.surface,
          borderRadius: BorderRadius.circular(LRadius.md),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.06) : LColors.chipBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isLogout
                    ? Colors.red.withOpacity(0.08)
                    : (isDark ? LColors.chipBgDark : LColors.tealBg),
                borderRadius: BorderRadius.circular(LRadius.sm),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: isDark ? Colors.white24 : LColors.textHint,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    int currentIndex,
    void Function(int) onTabTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF111E27) : Colors.white;
    final border = isDark
        ? Colors.white.withOpacity(0.07)
        : const Color(0xFFEAEEF2);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: List.generate(_labels.length, (i) {
              final isSelected = currentIndex == i;
              final isCenter = i == 2;
              final color = isSelected
                  ? (isDark ? const Color(0xFF00E5FF) : const Color(0xFF00838F))
                  : (isDark ? const Color(0xFF6B8A9E) : LColors.textSecondary);

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTabTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Center tab gets a filled active pill
                      if (isCenter)
                        Container(
                          width: 44,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isSelected ? color : Colors.transparent,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              _icons[i],
                              width: 20,
                              height: 20,
                              colorFilter: ColorFilter.mode(
                                isSelected
                                    ? (isDark
                                          ? const Color(0xFF111E27)
                                          : Colors.white)
                                    : color,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        )
                      else if (i == 3)
                        Consumer<ChattingProvider>(
                          builder: (context, chatProv, child) {
                            final unread = chatProv.totalUnreadCount;
                            if (unread == 0) return child!;
                            return Badge(
                              label: Text(unread > 9 ? '9+' : '$unread'),
                              backgroundColor: const Color(0xFFFF3B30),
                              child: child!,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withOpacity(0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: SvgPicture.asset(
                              _icons[i],
                              width: 22,
                              height: 22,
                              colorFilter: ColorFilter.mode(
                                color,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        )
                      else
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withOpacity(0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: SvgPicture.asset(
                            _icons[i],
                            width: 22,
                            height: 22,
                            colorFilter: ColorFilter.mode(
                              color,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      const SizedBox(height: 3),
                      Text(
                        _labels[i],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: color,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
