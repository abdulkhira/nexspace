import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';

class ProfessionalBioScreen extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;

  const ProfessionalBioScreen({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  State<ProfessionalBioScreen> createState() => _ProfessionalBioScreenState();
}

class _ProfessionalBioScreenState extends State<ProfessionalBioScreen> {
  int _charCount = 0;

  @override
  void initState() {
    super.initState();
    _charCount = widget.onBordingProvider.bio.text.length;
    widget.onBordingProvider.bio.addListener(_onBioChanged);
  }

  @override
  void dispose() {
    widget.onBordingProvider.bio.removeListener(_onBioChanged);
    super.dispose();
  }

  void _onBioChanged() {
    if (mounted) {
      setState(() {
        _charCount = widget.onBordingProvider.bio.text.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)?.translate("Professional Bio 💼") ?? "Professional Bio 💼",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizBoxH(size: 0.010),
          Text(
            AppLocalizations.of(context)?.translate("Describe your professional background, career goals, or expertise.") ??
                "Describe your professional background, career goals, or expertise.",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
          ),
          const SizBoxH(size: 0.024),
          TextField(
            controller: widget.onBordingProvider.bio,
            maxLines: 5,
            maxLength: 500,
            buildCounter: (
              BuildContext context, {
              required int currentLength,
              required bool isFocused,
              required int? maxLength,
            }) {
              return null;
            },
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)
                      ?.translate("Write about your skills, current role, achievements, or career aspirations...") ??
                  "Write about your skills, current role, achievements, or career aspirations...",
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
          const SizBoxH(size: 0.008),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "$_charCount / 500",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _charCount >= 500 ? Colors.red : LColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
