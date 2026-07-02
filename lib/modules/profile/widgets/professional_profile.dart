import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nexspace/modules/profile/cubit/edit_profile_cubit.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/update_profile_model.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';

class ProfessionalProfileWidget extends StatefulWidget {
  final UserDataModel userLogin;
  final bool isCurrentUser;
  final VoidCallback? onTapEdit;
  const ProfessionalProfileWidget({super.key, required this.userLogin, this.isCurrentUser = true, this.onTapEdit});

  @override
  State<ProfessionalProfileWidget> createState() => _ProfessionalProfileWidgetState();
}

class _ProfessionalProfileWidgetState extends State<ProfessionalProfileWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: LColors.tealBg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Professional Profile 💼"),
              if (widget.isCurrentUser)
                InkWell(onTap: widget.onTapEdit, child: SvgPicture.asset("assets/icons/edit.svg"))
            ],
          ),
          SizBoxH(size: 0.012),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.translate("Current Role") ?? "Current Role",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                ),
                Text(widget.userLogin.currentRole ?? "")
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.translate("Industry") ?? "Industry",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                ),
                Text(widget.userLogin.industry?.join("\n") ?? "")
              ],
            ),
          ),
          if (widget.isCurrentUser)
            Container(
              margin: EdgeInsets.symmetric(vertical: 8),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)?.translate("Experience") ?? "Experience",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                  ),
                  Text(widget.userLogin.experienceYears ?? "")
                ],
              ),
            ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.translate("Company Type") ?? "Company Type",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                ),
                Text(widget.userLogin.companyType ?? "")
              ],
            ),
          ),
          if (widget.isCurrentUser)
            Container(
              margin: EdgeInsets.symmetric(vertical: 8),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)?.translate("Company / Venture") ?? "Company / Venture",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                  ),
                  Text(widget.userLogin.companyName ?? "")
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class EditProfessionalProfileSheet extends StatefulWidget {
  final String? role;
  final List<String> industries;
  final String? experience;
  final String? companyType;
  final String? companyName;

  const EditProfessionalProfileSheet({
    super.key,
    this.role,
    required this.industries,
    this.experience,
    this.companyType,
    this.companyName,
  });

  @override
  State<EditProfessionalProfileSheet> createState() => _EditProfessionalProfileSheetState();
}

class _EditProfessionalProfileSheetState extends State<EditProfessionalProfileSheet> {
  String? selectedRole;
  List<String> selectedIndustries = [];
  String? selectedExperience;
  String? selectedCompanyType;

  final TextEditingController companyController = TextEditingController();

  final roles = [
    "Founder / Co-founder 👑",
    "Investor / Advisor 💼",
    "Freelancer / Consultant 👩‍💻",
    "Working Professional 👨‍💼",
    "Student 🧑‍🎓",
  ];

  final industries = [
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

  final experienceLevels = [
    "0–2 years",
    "3–5 years",
    "6–10 years",
    "10+ years",
  ];

  final companyTypes = [
    "Startup 🚀",
    "Corporate 🏢",
    "Self-employed 👨‍💼",
  ];

  @override
  void initState() {
    selectedRole = widget.role;
    selectedIndustries = widget.industries;
    selectedExperience = widget.experience;
    selectedCompanyType = widget.companyType;
    companyController.text = widget.companyName ?? "";
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, controller) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: controller,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 50,
                    decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(20)),
                  ),
                ),

                const SizBoxH(size: 0.02),

                Text(
                  "Edit Professional Profile 💼",
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizBoxH(size: 0.03),

                /// ROLE
                Text("What best describes you?", style: Theme.of(context).textTheme.bodyMedium),

                const SizBoxH(size: 0.018),

                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: roles.map((role) {
                    final isSelected = selectedRole == role;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedRole = role;
                        });
                      },
                      child: _chip(role, isSelected),
                    );
                  }).toList(),
                ),

                const SizBoxH(size: 0.03),

                /// INDUSTRY
                Text("Industry", style: Theme.of(context).textTheme.bodyMedium),

                const SizBoxH(size: 0.018),

                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: industries.map((industry) {
                    final isSelected = selectedIndustries.contains(industry);

                    return InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedIndustries.remove(industry);
                          } else {
                            if (selectedIndustries.length < 5) {
                              selectedIndustries.add(industry);
                            }
                          }
                        });
                      },
                      child: _chip(industry, isSelected),
                    );
                  }).toList(),
                ),

                const SizBoxH(size: 0.03),

                /// EXPERIENCE
                Text("Experience level", style: Theme.of(context).textTheme.bodyMedium),

                const SizBoxH(size: 0.018),

                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: experienceLevels.map((level) {
                    final isSelected = selectedExperience == level;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedExperience = level;
                        });
                      },
                      child: _chip(level, isSelected),
                    );
                  }).toList(),
                ),

                const SizBoxH(size: 0.03),

                /// COMPANY
                Text("Company / Venture", style: Theme.of(context).textTheme.bodyMedium),

                TextField(
                  controller: companyController,
                  decoration: InputDecoration(
                    hintText: "Company name",
                    filled: true,
                    fillColor: LColors.tealBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizBoxH(size: 0.018),

                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: companyTypes.map((type) {
                    final isSelected = selectedCompanyType == type;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedCompanyType = type;
                        });
                      },
                      child: _chip(type, isSelected),
                    );
                  }).toList(),
                ),

                const SizBoxH(size: 0.04),
                MainButton(
                  onTap: () async {
                    UpdateProfileModel model = UpdateProfileModel(
                      currentRole: selectedRole,
                      industry: selectedIndustries.join(", "),
                      experienceYears: selectedExperience,
                      companyType: selectedCompanyType,
                      companyName: companyController.text.trim(),
                    );

                    await context.read<EditProfileCubit>().updateUserProfile(
                          profile: model,
                          isOtp: false,
                          context: context,
                        );
                    Navigator.pop(context);
                  },
                  title: 'Update',
                  bgColor: LColors.teal,
                  radius: 80,
                ),

                const SizBoxH(size: 0.04),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(String text, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? LColors.teal : LColors.tealBg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isSelected ? Colors.white : LColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
