import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';

class ProfessionalProfile extends StatelessWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const ProfessionalProfile({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  Widget build(BuildContext context) {
    final roles = <String>[
      "Founder / Co-founder 👑",
      "Investor / Advisor 💼",
      "Freelancer / Consultant 👩‍💻",
      "Working Professional 👨‍💼",
      "Student 🧑‍🎓",
    ];

    final industries = <String>[
      "Tech / IT 👩‍💻",
      "Marketing & Sales 📣",
      "Finance 📊",
      "Design / Creative 🎨",
      "Real Estate 🏡",
      "Legal ⚖️",
      "Healthcare 🩺",
      "Hospitality 🏭",
      "Manufacturing",
      "Other ❓"
    ];

    final experienceLevels = <String>[
      "0–2 years",
      "3–5 years",
      "6–10 years",
      "10+ years",
    ];

    final companyTypes = <String>[
      "Startup 🚀",
      "Corporate 🏢",
      "Self-employed 👨‍💼",
    ];
    // Extra bottom padding so content scrolls above the floating Continue button
    // Increased to 160 to ensure Company Name field is fully visible
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom + 160.0;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: bottomPadding,
          left: 20,
          right: 20,
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)
                        ?.translate("Your professional profile 💼") ??
                    "Your professional profile 💼",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizBoxH(size: 0.012),
              Text(
                AppLocalizations.of(context)?.translate(
                        "Tell us what you do so we can match you better.") ??
                    "Tell us what you do so we can match you better.",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: LColors.textSecondary),
              ),
              const SizBoxH(size: 0.032),
              Text(
                AppLocalizations.of(context)
                        ?.translate("A. What best describes you?") ??
                    "A. What best describes you?",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizBoxH(size: 0.018),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: roles.map((role) {
                  final isSelected =
                      onBordingProvider.selectedProfessionalRole == role;
                  return InkWell(
                    onTap: () => onBordingProvider.setProfessionalRole(role),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? LColors.teal : LColors.tealBg,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        role,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : LColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizBoxH(size: 0.032),
              Text(
                AppLocalizations.of(context)?.translate("B. Industry") ??
                    "B. Industry",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizBoxH(size: 0.018),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: industries.map((industry) {
                  final isSelected =
                      onBordingProvider.selectedIndustries.contains(industry);
                  return InkWell(
                    onTap: () => onBordingProvider.toggleIndustry(industry),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? LColors.teal : LColors.tealBg,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        industry,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : LColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (onBordingProvider.selectedIndustries.contains("Other ❓")) ...[
                const SizBoxH(size: 0.02),
                TextFieldPro(
                  controller: onBordingProvider.otherIndustryController,
                  hintText: "e.g. Education",
                  labelText: "Type your industry",
                  textalingn: TextAlign.start,
                  onChangee: onBordingProvider.updateOtherIndustry,
                ),
              ],
              const SizBoxH(size: 0.012),
              Text(
                "You can pick up to 5.",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: LColors.textSecondary,
                    ),
              ),
              const SizBoxH(size: 0.032),
              Text(
                "C. Experience level",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizBoxH(size: 0.018),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: experienceLevels.map((level) {
                  final isSelected =
                      onBordingProvider.selectedExperienceLevel == level;
                  return InkWell(
                    onTap: () => onBordingProvider.setExperienceLevel(level),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? LColors.teal : LColors.tealBg,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        level,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : LColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizBoxH(size: 0.032),
              Text(
                "D. Company / Venture",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizBoxH(size: 0.018),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: companyTypes.map((type) {
                  final isSelected =
                      onBordingProvider.selectedCompanyType == type;
                  return InkWell(
                    onTap: () => onBordingProvider.setCompanyType(type),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? LColors.teal : LColors.tealBg,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        type,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : LColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              // Hide company name when self-employed is chosen
              if (onBordingProvider.selectedCompanyType !=
                  "Self-employed 👨‍💼") ...[
                const SizBoxH(size: 0.032),
                Text(
                  "E. Company Name",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizBoxH(size: 0.018),
                TextFieldPro(
                  controller: onBordingProvider.companyNameController,
                  hintText: "Enter your company name (optional)",
                  labelText: "Company Name",
                  textalingn: TextAlign.start,
                ),
              ],
            ],
          ),
        ),
      );
  }
}
