import 'package:flutter/material.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../../language/localization/app_localization.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class FaqsPage extends StatefulWidget {
  static const String faqsPageRoute = "/faqsPage";

  const FaqsPage({super.key});

  @override
  State<FaqsPage> createState() => _FaqsPageState();
}

class _FaqsPageState extends State<FaqsPage> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'faq_screen';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ProfileProvider>(context, listen: false);
      if (provider.faqModel == null) {
        provider.faqApi(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var profileProvider = Provider.of<ProfileProvider>(context);
    if (profileProvider.faqModel == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: LAppBar(
            title: AppLocalizations.of(context)?.translate('FAQs') ?? 'FAQs'),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    var faqs = profileProvider.faqModel!.faqData ?? [];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(
          title: AppLocalizations.of(context)?.translate('FAQs') ?? 'FAQs'),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          itemCount: faqs.length,
          itemBuilder: (context, result) {
            return _faqTile(
              context,
              faqs[result].question ?? "",
              faqs[result].answer ?? "",
            );
          },
        ),
      ),
    );
  }

  Widget _faqTile(BuildContext context, String question, String answer) {
    return Padding(
      padding: EdgeInsetsGeometry.only(bottom: 8),
      child: ExpansionTile(
        backgroundColor: LColors.tealBg,
        collapsedBackgroundColor: LColors.tealBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        collapsedShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        title: Text(
          question,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 16,
                color: LColors.tealDark,
                fontWeight: FontWeight.w500,
              ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              answer,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: LColors.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
