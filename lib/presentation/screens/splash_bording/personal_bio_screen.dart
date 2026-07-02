import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';

class PersonalBioScreen extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;

  const PersonalBioScreen({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  State<PersonalBioScreen> createState() => _PersonalBioScreenState();
}

class _PersonalBioScreenState extends State<PersonalBioScreen> {
  int _charCount = 0;

  @override
  void initState() {
    super.initState();
    _charCount = widget.onBordingProvider.personalBio.text.length;
    widget.onBordingProvider.personalBio.addListener(_onBioChanged);
  }

  @override
  void dispose() {
    widget.onBordingProvider.personalBio.removeListener(_onBioChanged);
    super.dispose();
  }

  void _onBioChanged() {
    if (mounted) {
      setState(() {
        _charCount = widget.onBordingProvider.personalBio.text.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final showWarning = _charCount > 0 && _charCount < 20;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)?.translate("Tell people about yourself ✨") ?? "Tell people about yourself ✨",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizBoxH(size: 0.010),
          Text(
            AppLocalizations.of(context)?.translate("Share your hobbies, interests, personality, passions, lifestyle, or anything that helps others know you better.") ??
                "Share your hobbies, interests, personality, passions, lifestyle, or anything that helps others know you better.",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
          ),
          const SizBoxH(size: 0.024),
          TextField(
            controller: widget.onBordingProvider.personalBio,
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
                      ?.translate("I love traveling, hiking on weekends, playing board games, and exploring new coffee shops...") ??
                  "I love traveling, hiking on weekends, playing board games, and exploring new coffee shops...",
              hintStyle:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: showWarning ? Colors.amber.shade700 : Theme.of(context).dividerTheme.color!)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: showWarning ? Colors.amber.shade700 : Theme.of(context).dividerTheme.color!)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: showWarning ? Colors.amber.shade800 : LColors.teal)),
              contentPadding: const EdgeInsets.all(16),
            ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizBoxH(size: 0.008),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (showWarning)
                Text(
                  AppLocalizations.of(context)?.translate("Must be at least 20 characters") ??
                      "Must be at least 20 characters",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.amber.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                )
              else
                const SizedBox.shrink(),
              Text(
                "$_charCount / 500",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _charCount >= 500
                          ? Colors.red
                          : (showWarning ? Colors.amber.shade800 : LColors.textSecondary),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
