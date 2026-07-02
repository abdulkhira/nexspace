import 'dart:io';

import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../language/localization/app_localization.dart';
import '../../widgets/main_button.dart';

class ProfilePicture extends StatelessWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const ProfilePicture(
      {super.key,
      required this.onBordingProvider,
      required this.onbordingCubit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)
                    ?.translate("Select your profile pic 📸") ??
                "Select your profile pic 📸",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizBoxH(size: 0.012),
          Text(
            AppLocalizations.of(context)?.translate(
                    "Upload a profile photo to make a great first impression.") ??
                "Upload a profile photo to make a great first impression.",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: LColors.textSecondary),
          ),
          const SizBoxH(size: 0.04),
          Align(
            alignment: Alignment.center,
            child: InkWell(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              onTap: () {
                onBordingProvider.pickProfileImageFromGallery();
              },
              child: Container(
                height: 216,
                width: 216,
                decoration: BoxDecoration(
                    border: Border.all(width: 1, color: LColors.tealBg),
                    borderRadius: const BorderRadius.all(Radius.circular(12))),
                padding: const EdgeInsets.all(8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: LColors.tealBg,
                      borderRadius: const BorderRadius.all(Radius.circular(8))),
                  child: Center(
                    child: onBordingProvider.profileImage != null
                        ? ClipRRect(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(8)),
                            child: Image.file(
                              File(onBordingProvider.profileImage!.path),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          )
                        : Image.asset(
                            'assets/icons/upload.png',
                            height: 48,
                            width: 48,
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
              ),
            ),
          ),
          SizBoxH(size: 0.04),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: MainButton(
                  title: 'Take Photo',
                  bgColor: LColors.tealBg,
                  titleColor: LColors.tealDark,
                  radius: 80,
                  onTap: () {
                    onBordingProvider.pickProfileImageFromCamera();
                  },
                ),
              ),
              SizBoxW(size: 0.02),
              Expanded(
                child: MainButton(
                  title: 'Upload Photo',
                  bgColor: LColors.teal,
                  radius: 80,
                  onTap: () {
                    onBordingProvider.pickProfileImageFromGallery();
                  },
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
