import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';

class PersonalDetails extends StatelessWidget {
  final UserDataModel userLogin;
  final bool isCurrentUser;
  final VoidCallback? onTapEdit;
  const PersonalDetails(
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
              Text("Personal Details 🙎🏻‍♂️"),
              // Edit button removed per client request
            ],
          ),
          SizBoxH(size: 0.012),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)?.translate("Gender") ?? "Gender",
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: LColors.textSecondary),
              ),
              Text(
                userLogin.gender ?? "",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          SizBoxH(size: 0.008),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)?.translate("Birthday") ??
                    "Birthday",
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: LColors.textSecondary),
              ),
              Text(
                dateOfBirth(),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          SizBoxH(size: 0.008),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)?.translate("Location") ??
                    "Location",
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: LColors.textSecondary),
              ),
              Text(
                userLogin.city ?? "",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          SizBoxH(size: 0.008),
          if (userLogin.language != null && userLogin.language!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.translate("Languages") ??
                      "Languages",
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: LColors.textSecondary),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      List.generate(userLogin.language?.length ?? 0, (index) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: LColors.tealBorder),
                      ),
                      child: Text(
                        userLogin.language![index].toString(),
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
        ],
      ),
    );
  }

  String dateOfBirth() {
    if (userLogin.dob == null) return "";
    try {
      final date = userLogin.dob;
      return DateFormat("dd MMM yyyy").format(date!);
    } catch (e) {
      return "";
    }
  }
}

class EditPersonalDetailsSheet extends StatefulWidget {
  final String? gender;
  final DateTime? dob;
  final String? city;
  final List<String> languages;

  const EditPersonalDetailsSheet({
    super.key,
    this.gender,
    this.dob,
    this.city,
    required this.languages,
  });

  @override
  State<EditPersonalDetailsSheet> createState() =>
      _EditPersonalDetailsSheetState();
}

class _EditPersonalDetailsSheetState extends State<EditPersonalDetailsSheet> {
  late DateTime selectedDate;
  late TextEditingController cityController;

  String? selectedGender;
  List<String> selectedLanguages = [];

  final genders = ["Male", "Female", "Other"];

  final languages = [
    "English",
    "Hindi",
    "Gujarati",
    "Marathi",
    "Tamil",
    "Telugu",
    "Malayalam",
    "Bengali",
    "Punjabi",
    "Other?"
  ];

  @override
  void initState() {
    selectedGender = widget.gender;
    selectedLanguages = List.from(widget.languages);
    selectedDate = widget.dob ?? DateTime(2000, 1, 1);
    cityController = TextEditingController(text: widget.city ?? "");
    super.initState();
  }

  void toggleLanguage(String lang) {
    setState(() {
      if (selectedLanguages.contains(lang)) {
        selectedLanguages.remove(lang);
      } else {
        selectedLanguages.add(lang);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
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
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),

                const SizBoxH(size: 0.02),

                Text(
                  "Edit Personal Details 🙎🏻‍♂️",
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizBoxH(size: 0.03),

                /// GENDER
                Text("Gender", style: Theme.of(context).textTheme.bodyMedium),

                const SizBoxH(size: 0.012),

                Row(
                  children: genders.map((g) {
                    bool isSelected =
                        selectedGender?.toLowerCase() == g.toLowerCase();

                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: InkWell(
                        onTap: () {
                          setState(() => selectedGender = g);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color:
                                isSelected ? LColors.teal : LColors.tealBg,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            g,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : LColors.textSecondary,
                                ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizBoxH(size: 0.03),

                /// BIRTHDAY
                Text("Birthday", style: Theme.of(context).textTheme.bodyMedium),

                const SizBoxH(size: 0.012),

                SizedBox(
                  height: 180,
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: selectedDate,
                    maximumDate: DateTime.now(),
                    onDateTimeChanged: (date) {
                      setState(() => selectedDate = date);
                    },
                  ),
                ),

                const SizBoxH(size: 0.03),

                /// CITY
                TextFieldPro(
                  controller: cityController,
                  hintText: "e.g. Ahmedabad",
                  labelText: "City",
                  textCapitalization: TextCapitalization.words,
                ),

                const SizBoxH(size: 0.03),

                /// LANGUAGES
                Text("Languages",
                    style: Theme.of(context).textTheme.bodyMedium),

                const SizBoxH(size: 0.018),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: languages.map((lang) {
                    bool isSelected = selectedLanguages.contains(lang);

                    return InkWell(
                      onTap: () => toggleLanguage(lang),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color:
                              isSelected ? LColors.teal : LColors.tealBg,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          lang,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color:
                                    isSelected ? Colors.white : LColors.textSecondary,
                              ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizBoxH(size: 0.04),

                /// SAVE BUTTON

                MainButton(
                  onTap: () {
                    Navigator.pop(context, {
                      "gender": selectedGender,
                      "dob": DateFormat("yyyy-MM-dd").format(selectedDate),
                      "city": cityController.text,
                      "language": selectedLanguages.join(",")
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
