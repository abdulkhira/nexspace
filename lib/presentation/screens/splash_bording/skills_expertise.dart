import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';

class SkillsExpertise extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const SkillsExpertise({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  State<SkillsExpertise> createState() => _SkillsExpertiseState();
}

class _SkillsExpertiseState extends State<SkillsExpertise> {
  final TextEditingController _customSkillController = TextEditingController();
  bool _showCustomInput = false;
  final FocusNode _customFocus = FocusNode();

  static const List<String> _presetSkills = [
    "Product 📦",
    "Marketing 📢",
    "Sales 💰",
    "Tech / Coding </>",
    "Finance 📊",
    "Operations 🛠️",
    "Legal ⚖️",
    "Branding 🎨",
    "Strategy ♟️",
    "Design 🖌️",
    "HR / Talent 🤝",
    "Data / Analytics 📈",
  ];

  @override
  void dispose() {
    _customSkillController.dispose();
    _customFocus.dispose();
    super.dispose();
  }

  void _toggleSkill(String skill) {
    final skills = widget.onBordingProvider.selectedSkills;
    if (skills.contains(skill)) {
      widget.onBordingProvider.removeSkill(skill);
    } else {
      if (skills.length >= 5) {
        SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate("You can select up to 5 skills") ??
                "You can select up to 5 skills");
        return;
      }
      widget.onBordingProvider.addSkill(skill);
    }
    setState(() {});
  }

  void _addCustomSkill() {
    final text = _customSkillController.text.trim();
    if (text.isEmpty) return;
    final skills = widget.onBordingProvider.selectedSkills;
    if (skills.length >= 5) {
      SnackbarHelper.showError(context, "You can select up to 5 skills");
      return;
    }
    if (skills.contains(text)) {
      SnackbarHelper.showError(context, "Skill already added");
      return;
    }
    widget.onBordingProvider.addSkill(text);
    _customSkillController.clear();
    setState(() => _showCustomInput = false);
  }

  @override
  Widget build(BuildContext context) {
    final selectedSkills = widget.onBordingProvider.selectedSkills;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom + 120.0;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding, left: 20, right: 20),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)?.translate("Your skills & expertise 🧠") ??
                    "Your skills & expertise 🧠",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizBoxH(size: 0.010),
              Text(
                AppLocalizations.of(context)?.translate("Highlight what you're great at so others can reach out.") ??
                    "Highlight what you're great at so others can reach out.",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
              ),
              const SizBoxH(size: 0.018),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)?.translate("Top skills you bring (pick up to 5)") ??
                        "Top skills you bring (pick up to 5)",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    "${selectedSkills.length}/5",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: selectedSkills.length >= 5 ? Colors.red : LColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizBoxH(size: 0.014),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  // Preset skill chips
                  ..._presetSkills.map((skill) {
                    final isSelected = selectedSkills.contains(skill);
                    return GestureDetector(
                      onTap: () => _toggleSkill(skill),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? LColors.teal : LColors.tealBg,
                          borderRadius: BorderRadius.circular(100),
                          border: isSelected
                              ? null
                              : Border.all(color: LColors.tealBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              skill,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: isSelected ? Colors.white : LColors.textSecondary,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.check_circle, color: Colors.white, size: 14),
                            ]
                          ],
                        ),
                      ),
                    );
                  }),

                  // Custom added skills (not in preset list)
                  ...selectedSkills
                      .where((s) => !_presetSkills.contains(s))
                      .map((customSkill) => GestureDetector(
                            onTap: () => _toggleSkill(customSkill),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: LColors.teal,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    customSkill,
                                    style: const TextStyle(
                                        color: Colors.white, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.close, color: Colors.white, size: 14),
                                ],
                              ),
                            ),
                          )),

                  // "Add your own" chip
                  if (!_showCustomInput)
                    GestureDetector(
                      onTap: () {
                        if (selectedSkills.length >= 5) {
                          SnackbarHelper.showError(context, "You can select up to 5 skills");
                          return;
                        }
                        setState(() => _showCustomInput = true);
                        Future.delayed(const Duration(milliseconds: 80),
                            () => _customFocus.requestFocus());
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: LColors.teal, width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, color: LColors.teal, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              "Add your own",
                              style: TextStyle(
                                  color: LColors.teal, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              // Custom skill input field
              if (_showCustomInput) ...[
                const SizBoxH(size: 0.016),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customSkillController,
                        focusNode: _customFocus,
                        textCapitalization: TextCapitalization.words,
                        onSubmitted: (_) => _addCustomSkill(),
                        decoration: InputDecoration(
                          hintText: "e.g., Public Speaking, Fundraising...",
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: LColors.tealBorder)),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: LColors.teal)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _addCustomSkill,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: LColors.teal, shape: BoxShape.circle),
                        child: const Icon(Icons.check, color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => setState(() {
                        _showCustomInput = false;
                        _customSkillController.clear();
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: LColors.tealBg, shape: BoxShape.circle),
                        child: Icon(Icons.close, color: LColors.textSecondary, size: 20),
                      ),
                    ),
                  ],
                ),
              ],

              const SizBoxH(size: 0.036),
              Text(
                AppLocalizations.of(context)?.translate("One thing people usually ask you for help with") ??
                    "One thing people usually ask you for help with",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizBoxH(size: 0.014),
              TextField(
                controller: widget.onBordingProvider.helpTextController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)
                          ?.translate("e.g., Product strategy, pitching decks, hiring, debugging code...") ??
                      "e.g., Product strategy, pitching decks, hiring, debugging code...",
                  hintStyle:
                      Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Theme.of(context).dividerTheme.color!)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Theme.of(context).dividerTheme.color!)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: LColors.teal)),
                  contentPadding: const EdgeInsets.all(16),
                ),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
  }
}
