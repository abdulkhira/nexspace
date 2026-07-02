import 'dart:async';

import 'package:flutter/services.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

class OtpScreen extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const OtpScreen({super.key, required this.onBordingProvider, required this.onbordingCubit});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  int? otpvarable;
  Timer? _otpTimer;
  int _otpCountdown = 60; // 60 seconds countdown

  @override
  void initState() {
    super.initState();
    // Clear any previously typed OTP so back-and-return shows a blank field
    widget.onBordingProvider.otpController.clear();
    if (_otpCountdown == 60 && (_otpTimer == null || !_otpTimer!.isActive)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startOtpCountdown();
      });
    }
    AnalyticsService.logScreenView('otp_screen');
    AnalyticsService.logOtpRequested(method: 'phone');
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    super.dispose();
  }

  void _startOtpCountdown() {
    _otpCountdown = 60;
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_otpCountdown > 0) {
        setState(() {
          _otpCountdown--;
        });
      } else {
        _otpTimer?.cancel();
        setState(() {});
      }
    });
  }

  void _resendOtp() {
    if (_otpCountdown > 0) return; // Don't allow resend if countdown is active

    var ccode = widget.onBordingProvider.ccode;
    var mobile = widget.onBordingProvider.mobileNumber.text;
    // Resend OTP
    widget.onbordingCubit.generateOtp(context, ccode: ccode, mobile: mobile, type: "register").then((value) {
      _startOtpCountdown();
      SnackbarHelper.showError(context, "OTP sent successfully");
    });
  }

  void verifyOtp() {
    if (widget.onBordingProvider.otpController.text.isEmpty) {
      SnackbarHelper.showError(
          context, AppLocalizations.of(context)?.translate("Please enter OTP") ?? "Please enter OTP");
      return;
    }
    FocusScope.of(context).unfocus();
    var mobile = widget.onBordingProvider.mobileNumber.text;
    widget.onbordingCubit
        .verifyOtp(context,
            ccode: widget.onBordingProvider.ccode, mobile: mobile, otp: widget.onBordingProvider.otpController.text)
        .then((value) {
      if (value == true) {
        AnalyticsService.logOtpVerified(method: 'phone');
        // Move to step 3 after OTP verification
        widget.onBordingProvider.updatestepsCount(2);
      } else {
        SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate("OTP Invalid") ?? "OTP Invalid");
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
        top: 20,
      ),
      child: Column(
        children: [
          Container(
            height: 120,
            width: 120,
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(shape: BoxShape.circle, color: LColors.tealBg),
            child: Image.asset("assets/icons/message.png"),
          ),
          SizBoxH(size: 0.012),
          Text(
            AppLocalizations.of(context)?.translate("Verify your number") ?? "Verify your number",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          RichText(
              text: TextSpan(
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: LColors.textSecondary, fontWeight: FontWeight.w500),
                  children: [
                TextSpan(
                    text: AppLocalizations.of(context)?.translate("We have sent OTP to ") ?? "We have sent OTP to "),
                TextSpan(text: widget.onBordingProvider.mobileNumber.text.toString())
              ])),
          const SizBoxH(size: 0.02),
          TextFieldPro(
            textalingn: TextAlign.start,
            format: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            inputType: TextInputType.number,
            controller: widget.onBordingProvider.otpController,
            labelText: "Enter Code",
            hintText: AppLocalizations.of(context)?.translate("Code") ?? "Code",
            onChangee: (value) {
              if (value.length == 6) {
                verifyOtp();
              }
            },
          ),
          const SizBoxH(size: 0.02),
          MainButton(
            title: AppLocalizations.of(context)?.translate("Confirm Code") ?? "Confirm Code",
            radius: 80,
            bgColor: LColors.teal,
            onTap: verifyOtp,
          ),
          const SizBoxH(size: 0.012),
          _otpCountdown > 0
              ? RichText(
                  text: TextSpan(
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
                      children: [
                      TextSpan(
                          text: AppLocalizations.of(context)?.translate("You can get new code in ") ??
                              "You can get new code in "),
                      TextSpan(
                          text: "$_otpCountdown ${AppLocalizations.of(context)?.translate("seconds") ?? "seconds"}",
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(fontWeight: FontWeight.w600, color: LColors.teal)),
                    ]))
              : GestureDetector(
                  onTap: _resendOtp,
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
                      children: [
                        TextSpan(
                            text: AppLocalizations.of(context)?.translate("Didn't receive code? ") ??
                                "Didn't receive code? "),
                        TextSpan(
                            text: AppLocalizations.of(context)?.translate("Resend") ?? "Resend",
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: LColors.teal,
                                decoration: TextDecoration.underline)),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
