import 'package:flutter/material.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../../language/localization/app_localization.dart';
import '../../../widgets/main_button.dart';
import 'import_contacts_scanning_screen.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class FindPeopleScreen extends StatefulWidget {
  static const String findPeopleScreenRoute = "/findPeopleScreen";

  const FindPeopleScreen({super.key});

  @override
  State<FindPeopleScreen> createState() => _FindPeopleScreenState();
}

class _FindPeopleScreenState extends State<FindPeopleScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'find_people_screen';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(title: AppLocalizations.of(context)?.translate('Find People') ?? 'Find People'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(color: LColors.tealBg,shape: BoxShape.circle),
                child: Image.asset("assets/Image/find-people.png"),
              ),
              const SizedBox(height: 40),
              Text(
                AppLocalizations.of(context)?.translate("Find People You Know") ?? "Find People You Know",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: LColors.tealDark,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)?.translate(
                      "We'll scan your contacts to find people already on the platform so you can send connection requests.",
                    ) ??
                    "We'll scan your contacts to find people already on the platform so you can send connection requests.",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: LColors.textSecondary,
                      height: 1.4,
                    ),
                textAlign: TextAlign.center,
              ),
              SizBoxH(size: 0.018),
              MainButton(
                radius: 100,
                bgColor: LColors.teal,
                title: AppLocalizations.of(context)?.translate("Find People") ?? "Find People",
                onTap: () => _onFindPeople(context),
              ),
              SizBoxH(size: 0.012),
              Text(
                AppLocalizations.of(context)?.translate("Your contacts are never stored or shared.") ??
                    "Your contacts are never stored or shared.",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: LColors.textSecondary,
                      fontSize: 14,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onFindPeople(BuildContext context) async {
    var status = await Permission.contacts.status;

    if (status.isPermanentlyDenied) {
      if (!context.mounted) return;
      _showPermanentlyDeniedDialog(context);
      return;
    }

    if (status.isDenied) {
      status = await Permission.contacts.request();
    }

    if (!context.mounted) return;

    if (status.isGranted) {
      Navigator.of(context).pushNamed(ImportContactsScanningScreen.importContactsScanningRoute);
    } else if (status.isPermanentlyDenied) {
      _showPermanentlyDeniedDialog(context);
    } else {
      _showDeniedExplanationDialog(context);
    }
  }

  void _showDeniedExplanationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context)?.translate("Contacts Permission Required") ?? "Contacts Permission Required",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          AppLocalizations.of(context)?.translate(
            "We need contact permission to search for registered NexSpace users in your contact book. Your contacts are processed securely and never stored permanently."
          ) ?? "We need contact permission to search for registered NexSpace users in your contact book. Your contacts are processed securely and never stored permanently.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              AppLocalizations.of(context)?.translate("Cancel") ?? "Cancel",
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Permission.contacts.request().then((status) {
                if (status.isGranted && context.mounted) {
                  Navigator.of(context).pushNamed(ImportContactsScanningScreen.importContactsScanningRoute);
                }
              });
            },
            child: Text(
              AppLocalizations.of(context)?.translate("Try Again") ?? "Try Again",
              style: TextStyle(color: LColors.teal, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showPermanentlyDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context)?.translate("Permission Blocked") ?? "Permission Blocked",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          AppLocalizations.of(context)?.translate(
            "Contact permission has been permanently denied. Please enable it in system settings to use this feature."
          ) ?? "Contact permission has been permanently denied. Please enable it in system settings to use this feature.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              AppLocalizations.of(context)?.translate("Cancel") ?? "Cancel",
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: Text(
              AppLocalizations.of(context)?.translate("Open Settings") ?? "Open Settings",
              style: TextStyle(color: LColors.teal, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
