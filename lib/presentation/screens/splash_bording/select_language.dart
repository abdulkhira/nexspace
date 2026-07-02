import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';

class SelectLanguage extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const SelectLanguage({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  State<SelectLanguage> createState() => _SelectLanguageState();
}

class _SelectLanguageState extends State<SelectLanguage> {
  final TextEditingController _otherController = TextEditingController();
  final FocusNode _otherFocus = FocusNode();

  static const List<String> _languages = [
    "English 🇬🇧",
    "Hindi 🇮🇳",
    "Gujarati",
    "Marathi",
    "Tamil",
    "Telugu",
    "Malayalam",
    "Bengali",
    "Punjabi",
    "Kannada",
    "Urdu",
    "Other",
  ];

  bool get _otherSelected =>
      widget.onBordingProvider.selectedLanguage.contains("Other");

  @override
  void dispose() {
    _otherController.dispose();
    _otherFocus.dispose();
    super.dispose();
  }

  void _toggle(String lang) {
    final list = widget.onBordingProvider.selectedLanguage;
    setState(() {
      if (list.contains(lang)) {
        list.remove(lang);
        if (lang == "Other") _otherController.clear();
      } else {
        list.add(lang);
        if (lang == "Other") {
          Future.delayed(const Duration(milliseconds: 80),
              () => _otherFocus.requestFocus());
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 120,
        left: 20,
        right: 20,
        top: 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)?.translate("Preferred language 🌐") ??
                "Preferred language 🌐",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizBoxH(size: 0.010),
          Text(
            AppLocalizations.of(context)?.translate(
                    "Choose the language you're most comfortable communicating in.") ??
                "Choose the language you're most comfortable communicating in.",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: LColors.textSecondary),
          ),
          const SizBoxH(size: 0.018),
          // Use Wrap so chips never get clipped
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _languages.map((lang) {
              final isSelected =
                  widget.onBordingProvider.selectedLanguage.contains(lang);
              return GestureDetector(
                onTap: () => _toggle(lang),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
                        lang,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isSelected ? Colors.white : LColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.check, color: Colors.white, size: 14),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          // Show text input when "Other" is selected
          if (_otherSelected) ...[
            const SizBoxH(size: 0.018),
            TextFieldPro(
              controller: _otherController,
              focusNode: _otherFocus,
              hintText: "e.g., French, Japanese, Swahili...",
              labelText: "Specify language",
              textalingn: TextAlign.start,
              textCapitalization: TextCapitalization.words,
              onChangee: (val) {
                // Remove previous custom entry, add new one
                widget.onBordingProvider.selectedLanguage
                    .removeWhere((l) => !_languages.contains(l));
                if (val.trim().isNotEmpty) {
                  widget.onBordingProvider.selectedLanguage
                      .add(val.trim());
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
