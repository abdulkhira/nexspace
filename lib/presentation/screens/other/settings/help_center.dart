import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nexspace/presentation/screens/other/settings/privacy_policy.dart';
import 'package:nexspace/presentation/screens/other/settings/terms_and_conditions.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/screens/other/settings/faq_screen.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/profile_provider.dart';
import 'package:nexspace/presentation/screens/other/settings/dynamic_page.dart';
import 'package:provider/provider.dart';

class HelpCenterScreen extends StatefulWidget {
  static const String helpCenterScreenRoute = "/HelpCenterScreen";

  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen>
    with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'help_center_screen';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ProfileProvider>(context, listen: false);
      if (provider.privacyPolicy == null) {
        provider.pageListApi(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    if (profileProvider.privacyPolicy == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: LAppBar(
            title: AppLocalizations.of(context)?.translate('Help Center') ??
                'Help Center'),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    final customPages = profileProvider.privacyPolicy!.pagelist ?? [];
    final dynamicPages = customPages
        .where((p) =>
            p.title != "Privacy Policy" &&
            p.title != "Terms & Conditions" &&
            p.title != "Terms and Conditions")
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(
          title: AppLocalizations.of(context)?.translate('Help Center') ??
              'Help Center'),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          _helpTile(
            context,
            title: AppLocalizations.of(context)?.translate("FAQs") ?? "FAQs",
            onTap: () => Navigator.pushNamed(context, FaqsPage.faqsPageRoute),
          ),
          _helpTile(
            context,
            title: AppLocalizations.of(context)
                    ?.translate("Terms and conditions") ??
                "Terms and conditions",
            onTap: () => Navigator.pushNamed(
                context, TermsAndConditionsPage.termsAndConditionsPageRoute),
          ),
          _helpTile(
            context,
            title: AppLocalizations.of(context)?.translate("Privacy policy") ??
                "Privacy policy",
            onTap: () => Navigator.pushNamed(
                context, PrivacyPolicyPage.privacyPolicyPageRoute),
          ),
          ...dynamicPages.map((p) => _helpTile(
                context,
                title: p.title ?? '',
                onTap: () => Navigator.pushNamed(
                  context,
                  DynamicPage.route,
                  arguments: {
                    'title': p.title ?? '',
                    'content': p.description ?? '',
                  },
                ),
              )),
        ],
      ),
    );
  }

  Widget _helpTile(
    BuildContext context, {
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: LColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            SvgPicture.asset(
              "assets/icons/Arrow - Right 2.svg",
              height: 18,
              width: 18,
              colorFilter:
                  ColorFilter.mode(LColors.textSecondary, BlendMode.srcIn),
            ),
          ],
        ),
      ),
    );
  }
}
