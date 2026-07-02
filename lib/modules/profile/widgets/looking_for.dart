import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';

class LookingForWidget extends StatelessWidget {
  final UserDataModel userLogin;
  final bool isCurrentUser;
  final VoidCallback? onTapEdit;

  const LookingForWidget(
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
              Text("Looking For 🤝"),
              if (isCurrentUser)
                InkWell(
                    onTap: onTapEdit,
                    child: SvgPicture.asset("assets/icons/edit.svg"))
            ],
          ),
          SizBoxH(size: 0.012),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(userLogin.lookingFor?.length ?? 0, (index) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: LColors.tealBorder),
                ),
                child: Text(
                  userLogin.lookingFor![index].toString(),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: LColors.tealDark),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class EditLookingForSheet extends StatefulWidget {
  final List<String> selectedLookingFor;

  const EditLookingForSheet({
    super.key,
    required this.selectedLookingFor,
  });

  @override
  State<EditLookingForSheet> createState() => _EditLookingForSheetState();
}

class _EditLookingForSheetState extends State<EditLookingForSheet> {
  List<String> selected = [];

  final List<String> options = [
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

  @override
  void initState() {
    selected = List.from(widget.selectedLookingFor);
    super.initState();
  }

  void toggle(String value) {
    setState(() {
      if (selected.contains(value)) {
        selected.remove(value);
      } else {
        selected.add(value);
      }
    });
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
                /// drag handle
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
                  "Edit Looking For 🤝",
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizBoxH(size: 0.02),

                Text(
                  "Select what you’re open to connecting for",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),

                const SizBoxH(size: 0.02),

                Wrap(
                  spacing: 13,
                  runSpacing: 13,
                  children: options.map((option) {
                    final isSelected = selected.contains(option);

                    return InkWell(
                      onTap: () => toggle(option),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color:
                              isSelected ? LColors.teal : LColors.tealBg,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          option,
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

                MainButton(
                  onTap: () {
                    Navigator.pop(context, selected);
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
