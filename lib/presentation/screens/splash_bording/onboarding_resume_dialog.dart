import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

/// Dialog shown when user has incomplete onboarding
class OnboardingResumeDialog extends StatelessWidget {
  final int currentStep;
  final VoidCallback onContinue;
  final VoidCallback onStartNew;

  const OnboardingResumeDialog({
    Key? key,
    required this.currentStep,
    required this.onContinue,
    required this.onStartNew,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: LColors.teal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline_rounded,
                size: 30,
                color: LColors.teal,
              ),
            ),
            const SizedBox(height: 20),
            // Title
            Text(
              'Incomplete Profile',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            // Description
            Text(
              'You already have an incomplete profile at step ${currentStep + 1} of 9.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Do you want to continue where you left off or start over?',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Continue button
            MainButton(
              title: 'Continue Signup',
              bgColor: LColors.teal,
              onTap: () {
                Navigator.pop(context);
                onContinue();
              },
            ),
            const SizedBox(height: 12),
            // Start new button
            MainButton(
              title: 'Start New',
              bgColor: Colors.transparent,
              titleColor: LColors.teal,
              onTap: () {
                Navigator.pop(context);
                onStartNew();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Show the dialog
  static Future<void> show({
    required BuildContext context,
    required int currentStep,
    required VoidCallback onContinue,
    required VoidCallback onStartNew,
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => OnboardingResumeDialog(
        currentStep: currentStep,
        onContinue: onContinue,
        onStartNew: onStartNew,
      ),
    );
  }
}
