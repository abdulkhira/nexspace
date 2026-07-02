import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:provider/provider.dart';

// Your Imports
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_state.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/bottombar.dart';
import 'package:nexspace/presentation/screens/splash_bording/creat_steps.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/utils/validation_utils.dart';

import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class MobileLoginScreen extends StatefulWidget {
  const MobileLoginScreen({super.key});
  static const String loginRoute = "/loginScreen";

  @override
  State<MobileLoginScreen> createState() => _MobileLoginScreenState();
}

class _MobileLoginScreenState extends State<MobileLoginScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'mobile_login_screen';

  late OnBordingProvider onBordingProvider;
  bool isOtpSent = false; // Toggle flag
  bool _isSendingOtp = false;

  Timer? _otpTimer;
  int _otpCountdown = 60;

  @override
  void initState() {
    super.initState();
    onBordingProvider = Provider.of<OnBordingProvider>(context, listen: false);
    onBordingProvider.mobileLogin.text = '';
    onBordingProvider.otpController.text = '';
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    super.dispose();
  }

  void _startOtpCountdown() {
    setState(() => _otpCountdown = 60);
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_otpCountdown > 0) {
        setState(() => _otpCountdown--);
      } else {
        _otpTimer?.cancel();
      }
    });
  }

  void _handleMainAction() {
    String mobile = onBordingProvider.mobileLogin.text.trim();

    if (!isOtpSent) {
      if (_isSendingOtp) return;

      // PHASE 1: SEND OTP
      // Validate mobile number format
      String? validationError = ValidationUtils.validateMobileNumber(mobile);
      if (validationError != null) {
        SnackbarHelper.showError(context, validationError);
        return;
      }

      // Get cleaned mobile number (10 digits)
      String? cleanedMobile = ValidationUtils.getCleanMobileNumber(mobile);
      if (cleanedMobile == null) {
        SnackbarHelper.showError(context, "Please enter a valid 10-digit mobile number");
        return;
      }

      setState(() {
        _isSendingOtp = true;
      });

      // Call your generate OTP method
      context
          .read<OnbordingCubit>()
          .generateOtp(context, ccode: onBordingProvider.ccode, mobile: cleanedMobile, type: "login")
          .then((value) {
        if (!mounted) return;
        setState(() {
          _isSendingOtp = false;
        });
        if (value == true) {
          AnalyticsService.logOtpRequested(method: 'phone');
          setState(() => isOtpSent = true);
          _startOtpCountdown();
        }
      }).catchError((error) {
        if (!mounted) return;
        setState(() {
          _isSendingOtp = false;
        });
      });
    } else {
      // PHASE 2: VERIFY OTP & LOGIN
      if (onBordingProvider.otpController.text.isEmpty) {
        SnackbarHelper.showError(context, "Please enter OTP");
        return;
      }
      if (onBordingProvider.otpController.text.length != 6) {
        SnackbarHelper.showError(context, "Please enter a valid 6-digit OTP");
        return;
      }
      FocusScope.of(context).unfocus();
      AnalyticsService.logOtpVerified(method: 'phone');
      AnalyticsService.logLogin(method: 'phone');
      context.read<OnbordingCubit>().loginWithOtp(
            context: context,
            ccode: onBordingProvider.ccode,
            mobile: onBordingProvider.mobileLogin.text,
            otp: onBordingProvider.otpController.text,
            type: 'login',
          );
    }
  }

  /// Navigate based on the onboardingCompleted flag already returned by the login API.
  /// Do NOT make a second checkOnboardingStatus call — it returns stale/null data
  /// for pre-existing users and incorrectly routes them back to signup.
  void _navigateAfterLogin(BuildContext context, {required bool onboardingCompleted}) {
    if (!mounted || !context.mounted) return;
    if (onboardingCompleted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const BottomBar()),
        (route) => false,
      );
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const CreatSteps()),
        (route) => false,
      );
    }
  }

  /// Handle incomplete onboarding - restore data and redirect to onboarding
  void _restoreAndContinueOnboarding(BuildContext context, IncompleteOnboardingState state) {
    if (!mounted || !context.mounted) return;
    
    // Restore user's saved onboarding progress from local storage
    onBordingProvider.restoreOnboardingData().then((_) {
      if (!mounted || !context.mounted) return;
      // Navigate to onboarding flow to continue
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const CreatSteps()),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    onBordingProvider = Provider.of<OnBordingProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizBoxH(size: 0.07),
                  // App Logo or Icon
                  Container(
                    height: 80,
                    width: 80,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isOtpSent ? LColors.tealBg : LColors.teal,
                      shape: isOtpSent ? BoxShape.circle : BoxShape.rectangle,
                      borderRadius: isOtpSent ? null : BorderRadius.circular(12),
                    ),
                    child: Image.asset(isOtpSent ? "assets/icons/message.png" : 'assets/Image/logo-white.png'),
                  ),
                  const SizBoxH(size: 0.03),

                  // Dynamic Title
                  Text(
                    isOtpSent ? "Verify your number" : "Welcome back!",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizBoxH(size: 0.01),

                  // Dynamic Subtitle
                  isOtpSent
                      ? RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: LColors.textSecondary),
                            children: [
                              const TextSpan(text: "We have sent OTP to "),
                              TextSpan(
                                  text: onBordingProvider.mobileLogin.text,
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      : Text("Login quickly with your phone number", style: Theme.of(context).textTheme.bodyMedium),

                  const SizBoxH(size: 0.04),

                  // INPUT FIELDS
                  if (!isOtpSent) ...[
                    // Phone Field
                    IntlPhoneField(
                      initialCountryCode: "IN",
                      keyboardType: TextInputType.number,
                      cursorColor: Colors.black,
                      showCountryFlag: false,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      disableLengthCheck: true,
                      controller: onBordingProvider.mobileLogin,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      dropdownIcon: const Icon(
                        Icons.arrow_drop_down,
                      ),
                      dropdownTextStyle: Theme.of(context).textTheme.bodyMedium,
                      style: Theme.of(context).textTheme.bodyMedium!,
                      onCountryChanged: (value) {
                        onBordingProvider.ccode = onBordingProvider.updateVeriable(value.dialCode);
                        print("++++++${onBordingProvider.ccode}");
                      },
                      onChanged: (value) {
                        onBordingProvider.updateNameFiled(
                            controller: onBordingProvider.mobileLogin, value: value.number);
                      },
                      decoration: InputDecoration(
                        helperText: null,
                        hintText: "e.g., 999*****00",
                        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: LColors.teal,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Theme.of(context).dividerTheme.color!,
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        border: OutlineInputBorder(
                          borderSide: const BorderSide(),
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      invalidNumberMessage:
                          AppLocalizations.of(context)?.translate("Please enter your mobile number") ??
                              "Please enter your mobile number",
                    ),
                  ] else ...[
                    // OTP Field
                    TextFieldPro(
                      controller: onBordingProvider.otpController,
                      inputType: TextInputType.number,
                      format: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                      labelText: "Enter Code",
                      hintText: "Code",
                      onChangee: (value) {
                        if (value.length == 6) {
                          _handleMainAction();
                        }
                      },
                    ),
                    const SizBoxH(size: 0.02),
                    // Resend Timer Logic
                    _buildTimerUI(),
                  ],

                  const SizBoxH(size: 0.04),

                  // MAIN ACTION BUTTON
                  MainButton(
                    title: isOtpSent ? "Confirm & Login" : "Send OTP",
                    bgColor: LColors.teal,
                    radius: 80,
                    isEnabled: !_isSendingOtp,
                    isLoading: _isSendingOtp && !isOtpSent,
                    onTap: _handleMainAction,
                  ),

                  const SizBoxH(size: 0.03),

                  // Switch back to Phone / Sign Up
                  if (isOtpSent)
                    TextButton(
                      onPressed: () {
                        onBordingProvider.otpController.clear();
                        setState(() => isOtpSent = false);
                      },
                      child: Text("Edit Phone Number", style: TextStyle(color: LColors.teal)),
                    )
                  else ...[
                    Spacer(),
                    _buildSignUpLink(),
                    const SizBoxH(size: 0.02),
                  ]
                ],
              ),
            ),
            // Loading Overlay
            BlocConsumer<OnbordingCubit, OnbordingState>(
              listener: (context, state) {
                if (state is ErrorState) {
                  // This will show the "OTP Invalid" message from your API
                  SnackbarHelper.showError(context, state.error);
                }

                if (state is IncompleteOnboardingState) {
                  // User has incomplete onboarding - restore saved data and continue
                  _restoreAndContinueOnboarding(context, state);
                }

                if (state is CompletSteps) {
                  _navigateAfterLogin(context, onboardingCompleted: state.onboardingCompleted);
                }
              },
              builder: (context, state) {
                if (state is LoadingState) {
                  return Container(
                    color: Colors.black26,
                    child: Center(child: CircularProgressIndicator(color: LColors.teal)),
                  );
                }
                return const IgnorePointer(child: SizedBox.shrink());
              },
            ),
          ],
        ),
      ),
    );
  }

  void _resendOtp() {
    if (_isSendingOtp) return;

    String mobile = onBordingProvider.mobileLogin.text.trim();
    String? cleanedMobile = ValidationUtils.getCleanMobileNumber(mobile);
    if (cleanedMobile == null) {
      SnackbarHelper.showError(context, "Please enter a valid 10-digit mobile number");
      return;
    }

    setState(() {
      _isSendingOtp = true;
    });

    context
        .read<OnbordingCubit>()
        .generateOtp(context, ccode: onBordingProvider.ccode, mobile: cleanedMobile, type: "login")
        .then((value) {
      if (!mounted) return;
      setState(() {
        _isSendingOtp = false;
      });
      if (value == true) {
        AnalyticsService.logOtpRequested(method: 'phone');
        _startOtpCountdown();
      }
    }).catchError((error) {
      if (!mounted) return;
      setState(() {
        _isSendingOtp = false;
      });
    });
  }

  Widget _buildTimerUI() {
    if (_isSendingOtp) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(color: LColors.teal, strokeWidth: 1.5),
          ),
          const SizedBox(width: 8),
          Text(
            "Resending code...",
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: LColors.textSecondary),
          ),
        ],
      );
    }

    return _otpCountdown > 0
        ? Text("Resend code in $_otpCountdown seconds", style: Theme.of(context).textTheme.labelMedium)
        : GestureDetector(
            onTap: _resendOtp,
            child: Text("Resend Code",
                style: TextStyle(
                    color: LColors.teal, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
          );
  }

  Widget _buildSignUpLink() {
    return RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black, fontSize: 16),
        children: [
          const TextSpan(text: "Don't have an account? "),
          TextSpan(
            text: "Sign Up",
            style: TextStyle(color: LColors.teal, fontWeight: FontWeight.bold),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                Navigator.pushNamed(context, CreatSteps.creatStepsRoute);
              },
          ),
        ],
      ),
    );
  }
}
