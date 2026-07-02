import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';

class SkillAndExperience extends StatelessWidget {
  final UserDataModel userLogin;
  final bool isCurrentUser;
  final VoidCallback? onTapEdit;

  const SkillAndExperience(
      {super.key,
      required this.userLogin,
      this.isCurrentUser = true,
      this.onTapEdit});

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Skill & Expertise 🧠"),
              if (isCurrentUser)
                InkWell(
                    onTap: onTapEdit,
                    child: SvgPicture.asset("assets/icons/edit.svg"))
            ],
          ),
          SizBoxH(size: 0.012),
          Text(
            AppLocalizations.of(context)?.translate("Top Skills") ??
                "Top Skills",
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: LColors.textSecondary),
          ),
          SizBoxH(size: 0.012),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(userLogin.skills?.length ?? 0, (index) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: LColors.tealBorder),
                ),
                child: Text(
                  userLogin.skills![index].toString(),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: LColors.tealDark),
                ),
              );
            }),
          ),
          SizBoxH(size: 0.012),
          if (userLogin.helpTopics != null &&
              userLogin.helpTopics!.isNotEmpty) ...[
            Text(
              AppLocalizations.of(context)
                      ?.translate("People usually ask me for help with") ??
                  "People usually ask me for help with",
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: LColors.textSecondary),
            ),
            Text(
              userLogin.helpTopics ?? "",
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }
}

class EditSkillsExpertiseSheet extends StatefulWidget {
  final List<String> selectedSkills;
  final String helpTopic;

  const EditSkillsExpertiseSheet({
    super.key,
    required this.selectedSkills,
    required this.helpTopic,
  });

  @override
  State<EditSkillsExpertiseSheet> createState() =>
      _EditSkillsExpertiseSheetState();
}

class _EditSkillsExpertiseSheetState extends State<EditSkillsExpertiseSheet> {
  List<String> selectedSkills = [];

  final TextEditingController helpController = TextEditingController();

  final List<String> skills = [
    "Product 📦",
    "Marketing 📢",
    "Sales 💰",
    "Tech / Coding </>",
    "Finance 📊",
    "Operations 🛠️",
    "Legal ⚖️",
    "Branding 🎨",
    "Strategy ♟️",
  ];

  @override
  void initState() {
    selectedSkills = List.from(widget.selectedSkills);
    helpController.text = widget.helpTopic;
    super.initState();
  }

  void toggleSkill(String skill) {
    setState(() {
      if (selectedSkills.contains(skill)) {
        selectedSkills.remove(skill);
      } else {
        if (selectedSkills.length < 5) {
          selectedSkills.add(skill);
        } else {
          SnackbarHelper.showError(context, "You can select up to 5 skills");
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (_, controller) {
        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: controller,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Drag handle
                Center(
                  child: Container(
                    height: 4,
                    width: 50,
                    decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(20)),
                  ),
                ),

                const SizBoxH(size: 0.02),

                Text(
                  "Edit Skills & Expertise 🧠",
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizBoxH(size: 0.03),

                /// SKILLS
                Text(
                  "Top skills you bring (pick up to 5)",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),

                const SizBoxH(size: 0.018),

                Wrap(
                  spacing: 13,
                  runSpacing: 13,
                  children: skills.map((skill) {
                    final isSelected = selectedSkills.contains(skill);

                    return InkWell(
                      onTap: () => toggleSkill(skill),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color:
                              isSelected ? LColors.teal : LColors.tealBg,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          skill,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: isSelected
                                        ? Colors.white
                                        : LColors.textSecondary,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizBoxH(size: 0.04),

                /// HELP TEXT
                Text(
                  "One thing people usually ask you for help with",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),

                const SizBoxH(size: 0.018),

                TextField(
                  controller: helpController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText:
                        "e.g., Product strategy, pitching decks, hiring...",
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),

                const SizBoxH(size: 0.04),

                /// SAVE BUTTON
                MainButton(
                  onTap: () {
                    Navigator.pop(context, {
                      "skills": selectedSkills,
                      "help_topics": helpController.text
                    });
                  },
                  title: 'Update',
                  bgColor: LColors.teal,
                  radius: 80,
                ),

                const SizBoxH(size: 0.02),
              ],
            ),
          ),
        );
      },
    );
  }
}
