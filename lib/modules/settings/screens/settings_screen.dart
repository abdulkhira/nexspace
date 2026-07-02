import 'package:flutter/material.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/data/localdatabase.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/modules/connections/screens/connection_request_screen.dart';
import 'package:nexspace/presentation/screens/other/settings/about_us.dart';
import 'package:nexspace/presentation/screens/other/settings/contact_us.dart';
import 'package:nexspace/presentation/screens/other/settings/find_people_screen.dart';
import 'package:nexspace/presentation/screens/other/settings/help_center.dart';
import 'package:nexspace/presentation/screens/other/settings/subscription_screen.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/screens/Splash_Bording/auth_screen.dart';

class SettingsScreen extends StatelessWidget {
  static const String settingsScreenRoute = "/settingsScreen";

  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Log settings screen viewed on every build entry
    AnalyticsService.logSettingsScreenViewed();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      appBar: LAppBar(
        title: AppLocalizations.of(context)?.translate('Settings') ?? 'Settings',
        showBack: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUpgradeBanner(context),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader(
                      context, AppLocalizations.of(context)?.translate("Additional Settings") ?? "Additional Settings"),
                  const SizedBox(height: 12),
                  // _settingsTile(
                  //   context,
                  //   icon: Icons.work_outline_rounded,
                  //   title: 'WorkBuddy Mode',
                  //   onTap: () => Navigator.pushNamed(context, WorkBuddyScreen.route),
                  // ),
                  // _settingsTile(
                  //   context,
                  //   icon: Icons.location_city_outlined,
                  //   title: 'NexSpace Spaces',
                  //   onTap: () => Navigator.pushNamed(context, SpacesScreen.route),
                  // ),
                  _settingsTile(
                    context,
                    icon: Icons.people_outline,
                    title: "Connection Requests",
                    onTap: () {
                      Navigator.pushNamed(context, ConnectionRequestScreen.route);
                    },
                  ),
                  _settingsTile(
                    context,
                    icon: Icons.phone_in_talk_outlined,
                    title: AppLocalizations.of(context)?.translate("Import Contacts") ?? "Import Contacts",
                    onTap: () {
                      Navigator.pushNamed(
                          context, FindPeopleScreen.findPeopleScreenRoute);
                    },
                  ),
                  _settingsTile(
                    context,
                    icon: Icons.star_border,
                    title: AppLocalizations.of(context)?.translate("Subscription") ?? "Subscription",
                    onTap: () {
                      AnalyticsService.logPremiumScreenViewed(source: 'settings');
                      Navigator.pushNamed(
                          context, SubscriptionScreen.subscriptionScreenRoute);
                    },
                  ),
                  // _settingsTile(
                  //   context,
                  //   icon: Icons.credit_card_outlined,
                  //   title: AppLocalizations.of(context)?.translate("Payment Methods") ?? "Payment Methods",
                  //   onTap: () {
                  //     Navigator.pushNamed(context,
                  //         PaymentMethodsScreen.paymentMethodsScreenRoute);
                  //   },
                  // ),
                  const SizedBox(height: 24),
                  _sectionHeader(context, AppLocalizations.of(context)?.translate("Others") ?? "Others"),
                  const SizedBox(height: 12),
                  _settingsTile(
                    context,
                    icon: Icons.help_outline,
                    title: AppLocalizations.of(context)?.translate("Help Center") ?? "Help Center",
                    onTap: () => Navigator.pushNamed(context, HelpCenterScreen.helpCenterScreenRoute),
                  ),
                  _settingsTile(
                    context,
                    icon: Icons.support_agent_outlined,
                    title: AppLocalizations.of(context)?.translate("Contact Support") ?? "Contact Support",
                    onTap: () => Navigator.pushNamed(context, ContactUsPage.contactUsPageRoute),
                  ),
                  _settingsTile(
                    context,
                    icon: Icons.info_outline,
                    title: AppLocalizations.of(context)?.translate("About NexSpace") ?? "About NexSpace",
                    onTap: () => Navigator.pushNamed(context, AboutNexSpacePage.aboutNexSpacePageRoute),
                  ),
                  _settingsTile(context,
                      icon: Icons.logout,
                      title: AppLocalizations.of(context)?.translate("Logout") ?? "Logout",
                      isLogout: true, onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext ctx) {
                        return AlertDialog(
                          title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
                          content: const Text('Are you sure you want to logout?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                AnalyticsService.logLogout();
                                AnalyticsService.clearUser();
                                Preferences.clear();
                                preferences.clear();
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AuthScreen.authScreenRoute,
                                  (route) => false,
                                );
                              },
                              child: Text('Logout',
                                  style: TextStyle(
                                      color: Colors.red.shade400,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        );
                      },
                    );
                  }),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpgradeBanner(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, SubscriptionScreen.subscriptionScreenRoute),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        height: 116,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [LColors.teal, Color(0xFF264682)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(LRadius.lg),
          boxShadow: LShadows.card,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(LRadius.lg),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, top: 18, bottom: 18, right: 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        borderRadius: BorderRadius.circular(LRadius.pill),
                      ),
                      child: const Text('PREMIUM',
                          style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppLocalizations.of(context)?.translate('Upgrade Membership Now!') ?? 'Upgrade Membership Now!',
                      maxLines: 2,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16, height: 1.3),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppLocalizations.of(context)?.translate('Unlock more. Explore further') ?? 'Unlock more. Explore further',
                      style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: -16, top: -8, bottom: -8,
                child: Container(
                  width: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 12)],
                  ),
                  child: ClipOval(
                    child: Image.asset('assets/Image/img1.jpg', fit: BoxFit.cover),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
        color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
      ),
    );
  }

  Widget _settingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    bool isLogout = false,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isLogout
        ? Colors.red.shade400
        : (isDark ? Colors.white : LColors.textPrimary);
    final iconColor = isLogout ? Colors.red.shade400 : LColors.teal;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? LColors.surfaceDark : LColors.surface,
          borderRadius: BorderRadius.circular(LRadius.md),
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.06) : LColors.chipBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: isLogout
                    ? Colors.red.withOpacity(0.08)
                    : (isDark ? LColors.chipBgDark : LColors.tealBg),
                borderRadius: BorderRadius.circular(LRadius.sm),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
            ),
            Icon(Icons.chevron_right_rounded, size: 18,
                color: isDark ? Colors.white24 : LColors.textHint),
          ],
        ),
      ),
    );
  }
}
