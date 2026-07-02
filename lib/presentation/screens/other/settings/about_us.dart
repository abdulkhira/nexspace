import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../../language/localization/app_localization.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class AboutNexSpacePage extends StatefulWidget {
  static const String aboutNexSpacePageRoute = "/aboutNexSpacePage";

  const AboutNexSpacePage({super.key});

  @override
  State<AboutNexSpacePage> createState() => _AboutNexSpacePageState();
}

class _AboutNexSpacePageState extends State<AboutNexSpacePage> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'about_us_screen';

  static const String _aboutBodyText = '''
Welcome to NexSpace — where meaningful professional relationships begin.

We believe networking should be authentic, productive, and valuable, not just collecting connections. That's why we built NexSpace to help professionals connect based on shared industries, skills, and goals — not just job titles.

Our intelligent matching system connects you with professionals who align with your expertise, ambitions, and professional values, making every interaction purposeful. Whether you're seeking mentorship, collaboration, career opportunities, or industry insights, NexSpace helps you build genuine professional relationships that matter.

Our Vision
To create a professional ecosystem where every connection adds value, every conversation creates opportunity, and every professional can find the right people to grow with.

How We're Different
• Quality Over Quantity: We prioritize meaningful connections over volume
• Professional Depth: Matching based on skills, experience, and professional goals
• Authentic Engagement: Tools designed for real professional conversations
• Industry-Focused: Tailored networking within your professional sphere

At NexSpace, we're not just building another social network — we're creating a platform where professional growth happens through genuine connections.
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(title: AppLocalizations.of(context)?.translate('About NexSpace') ?? 'About NexSpace'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              Image.asset("assets/Image/onboarding2.png", height: 300, width: 300),
              const SizedBox(height: 16),
              SizedBox(
                width:280,
                child: Text(
                  AppLocalizations.of(context)?.translate("Empowering Professional NexSpaces") ?? "Empowering Professional NexSpaces",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: LColors.tealDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 24
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)?.translate("about_nexspace_body") ?? _aboutBodyText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: LColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
