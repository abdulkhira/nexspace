import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../../language/localization/app_localization.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class TermsAndConditionsPage extends StatefulWidget {
  static const String termsAndConditionsPageRoute = "/termsAndConditionsPage";

  const TermsAndConditionsPage({super.key});

  @override
  State<TermsAndConditionsPage> createState() => _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends State<TermsAndConditionsPage>
    with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'terms_and_conditions_screen';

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
    var profileProvider = Provider.of<ProfileProvider>(context);
    if (profileProvider.privacyPolicy == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: LAppBar(
            title:
                AppLocalizations.of(context)?.translate('Terms and conditions') ??
                    'Terms and conditions'),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    var description = profileProvider.privacyPolicy!.pagelist
            ?.where(
              (element) => element.title == "Terms & Conditions",
            )
            .first
            .description ??
        "";
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(
          title:
              AppLocalizations.of(context)?.translate('Terms and conditions') ??
                  'Terms and conditions'),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              (description.isNotEmpty)
                  ? HtmlWidget(
                      description,
                      textStyle: TextStyle(
                          color: Theme.of(context).indicatorColor,
                          fontSize: MediaQuery.of(context).size.height / 50,
                          fontFamily: 'Gilroy Normal'),
                    )
                  : Text(
                      "",
                      style: TextStyle(
                          color: Theme.of(context).indicatorColor,
                          fontSize: MediaQuery.of(context).size.height / 50,
                          fontFamily: 'Gilroy Normal'),
                    ),
            ]),
          ),
        ),
      ),
    );
  }
}
