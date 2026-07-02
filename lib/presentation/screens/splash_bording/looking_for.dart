import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/language/localization/app_localization.dart';

class LookingFor extends StatelessWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const LookingFor({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  Widget build(BuildContext context) {
    const List<String> lookingForOptions = [
      "Business networking",
      "Co-founder search",
      "Freelance opportunities",
      "Hiring / Recruiting",
      "Mentorship (Give)",
      "Mentorship (Receive)",
      "Investment / Pitching",
      "Casual professional coffee chats",
      "Fitness / Gym 💪",
      "Travel ✈️",
      "Coffee & Cafes ☕",
      "Reading 📖",
      "Music 🎵",
      "Sports ⚽",
      "Startups 🚀",
      "Investing 💸",
      "Art / Photography 📸",
    ];

    final bottomPadding = MediaQuery.of(context).viewInsets.bottom + 120.0;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding, left: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)?.translate("What are you looking for? 🤝") ?? "What are you looking for? 🤝",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizBoxH(size: 0.008),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)?.translate("Select what you're open to connecting for.") ??
                        "Select what you're open to connecting for.",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: LColors.textSecondary,
                        ),
                  ),
                ),
                Text(
                  "${onBordingProvider.selectedLookingFor.length}/5",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: onBordingProvider.selectedLookingFor.length >= 5 ? Colors.red : LColors.textSecondary,
                      ),
                ),
              ],
            ),
            const SizBoxH(size: 0.008),
            // Validation hint — shown only when nothing is selected
            if (onBordingProvider.selectedLookingFor.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  "Please select at least one option to continue",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.red.shade400,
                      ),
                ),
              ),
            const SizBoxH(size: 0.010),
            Wrap(
              spacing: 13,
              runSpacing: 13,
              children: lookingForOptions.map((option) {
                final isSelected = onBordingProvider.selectedLookingFor.contains(option);
                return InkWell(
                  onTap: () {
                    if (isSelected) {
                      onBordingProvider.removeLookingFor(option);
                    } else {
                      if (onBordingProvider.selectedLookingFor.length >= 5) {
                        SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate("You can select up to 5 interests") ??
                                "You can select up to 5 interests");
                        return;
                      }
                      onBordingProvider.addLookingFor(option);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? LColors.teal : LColors.tealBg,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      option,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isSelected ? Colors.white : LColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
