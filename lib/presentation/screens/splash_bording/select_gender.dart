import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../language/localization/app_localization.dart';

class SelectGender extends StatelessWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const SelectGender({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  Widget build(BuildContext context) {
    // App-theme colour palette — no emojis, no pronouns
    final genders = [
      _GenderOption(
        label: 'Man',
        icon: Icons.male_rounded,
        solidColor: const Color(0xFF1A5FA8), // brand blue
        lightColor: const Color(0xFFDEEAF7),
      ),
      _GenderOption(
        label: 'Woman',
        icon: Icons.female_rounded,
        solidColor: const Color(0xFF05678D), // brand teal-blue
        lightColor: const Color(0xFFD4EEF7),
      ),
      _GenderOption(
        label: 'Non-binary',
        icon: Icons.transgender_rounded,
        solidColor: const Color(0xFF264682), // brand deep blue
        lightColor: const Color(0xFFD6DFF0),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)?.translate("Your gender ⭐️") ?? "Your gender ⭐️",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizBoxH(size: 0.010),
          Text(
            AppLocalizations.of(context)?.translate("Select the gender that best represents you.") ??
                "Select the gender that best represents you.",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
          ),
          const SizBoxH(size: 0.032),
          Row(
            children: List.generate(genders.length, (i) {
              final g = genders[i];
              final isSelected = onBordingProvider.select == i;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i < genders.length - 1 ? 14 : 0,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onBordingProvider.updateMaleFemale(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
                      decoration: BoxDecoration(
                        // Solid app-colour when selected, light tint when not
                        color: isSelected ? g.solidColor : g.lightColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? g.solidColor : g.solidColor.withOpacity(0.2),
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: g.solidColor.withOpacity(0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                )
                              ]
                            : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Solid filled icon circle
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? Colors.white.withOpacity(0.25) : g.solidColor.withOpacity(0.15),
                            ),
                            child: Icon(
                              g.icon,
                              size: 36,
                              color: isSelected ? Colors.white : g.solidColor,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            g.label,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: isSelected ? Colors.white : g.solidColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                          ),
                          const SizedBox(height: 10),
                          // Checkmark indicator
                          AnimatedOpacity(
                            opacity: isSelected ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check_rounded, size: 14, color: g.solidColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _GenderOption {
  final String label;
  final IconData icon;
  final Color solidColor;
  final Color lightColor;

  const _GenderOption({
    required this.label,
    required this.icon,
    required this.solidColor,
    required this.lightColor,
  });
}
