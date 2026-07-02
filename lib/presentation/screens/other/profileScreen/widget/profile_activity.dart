import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';

class ProfileActivity extends StatelessWidget {
  final UserDataModel userLogin;
  const ProfileActivity({super.key, required this.userLogin});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
          color: LColors.tealBg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Profile Activity 📈️"),
          SizBoxH(size: 0.012),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)?.translate("Profile Views") ??
                    "Profile Views",
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: LColors.textSecondary),
              ),
              Text(
                "${userLogin.profileViews ?? "0"}",
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(fontSize: 24),
              ),
            ],
          ),
          // Column(
          //   crossAxisAlignment: CrossAxisAlignment.start,
          //   children: [
          //     Text(
          //       AppLocalizations.of(context)?.translate("Response Rate") ??
          //           "Response Rate",
          //       style: Theme.of(context)
          //           .textTheme
          //           .bodySmall
          //           ?.copyWith(color: LColors.textSecondary),
          //     ),
          //     Text(
          //       "${userLogin.responseRate ?? "0"}%",
          //       style: Theme.of(context)
          //           .textTheme
          //           .bodyLarge
          //           ?.copyWith(color: Colors.green, fontSize: 24),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }
}
