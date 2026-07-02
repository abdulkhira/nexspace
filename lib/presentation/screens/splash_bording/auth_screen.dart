import 'dart:async';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/auth/cubit/auth_cubit.dart';
import 'package:nexspace/modules/auth/cubit/auth_state_old.dart';
import 'package:nexspace/presentation/screens/auth/email_login_screen.dart';
import 'package:nexspace/presentation/screens/auth/mobile_login_screen.dart';
import 'package:nexspace/presentation/screens/splash_bording/creat_steps.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/bottombar.dart';
import 'package:nexspace/presentation/screens/other/settings/privacy_policy.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  static const String authScreenRoute = "/authScreen";
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  late OnBordingProvider onBordingProvider;
  late bool isPrivacyPolicyChecked = false;

  @override
  void initState() {
    _requestCameraPermission();
    setOnbordingFalse();
    BlocProvider.of<OnbordingCubit>(context).smstypeapi(context);
    super.initState();
    AnalyticsService.logScreenView('auth_screen');
  }

  late OnbordingCubit onbordingCubit;

  Future<void> _requestCameraPermission() async {}

  setOnbordingFalse() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.setBool("Onbording", false);
  }

  /// Validate privacy policy before any social login
  bool _checkPrivacyPolicy() {
    if (!isPrivacyPolicyChecked) {
      SnackbarHelper.showError(context, "Please accept the Privacy Policy to continue");
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    onBordingProvider = Provider.of<OnBordingProvider>(context);
    onbordingCubit = Provider.of<OnbordingCubit>(context);
    return Scaffold(
        body: BlocListener<AuthCubit, AuthStates>(
      listener: (context, state) {
        if (state is AuthErrorState) {
          SnackbarHelper.showError(context, state.errorMessage);
        }
        if (state is AuthLoggedInState) {
          // New user — go to onboarding
          onBordingProvider.setDataInFildes(state.firebaseuser);
          Navigator.pushNamed(context, CreatSteps.creatStepsRoute);
        }
        if (state is AuthUserHomeState) {
          // Existing user — go home
          Navigator.pushNamedAndRemoveUntil(context, BottomBar.bottomBarRoute, (route) => false);
        }
      },
      child: Container(
          padding: const EdgeInsets.all(16),
          height: double.infinity,
          width: double.infinity,
          decoration: const BoxDecoration(
              gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF06597A),
              Color(0xFF0A1E36),
            ],
          )),
          child: BlocBuilder<AuthCubit, AuthStates>(
            builder: (context, authState) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    child: Stack(alignment: Alignment.center, children: [
                      Image.asset('assets/Image/get_started.png'),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: const BorderRadius.all(Radius.circular(24)),
                              border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.18),
                                  blurRadius: 25,
                                  offset: const Offset(0, 10),
                                ),
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, -2),
                                ),
                              ],
                            ),
                            height: 110,
                            width: 110,
                            padding: const EdgeInsets.all(12),
                            child: const Image(
                              image: AssetImage("assets/Image/logo.png"),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "NexSpace",
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              fontFamily: 'Satoshi-Bold',
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Why not connect",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withOpacity(0.85),
                              fontFamily: 'Satoshi-Medium',
                              letterSpacing: 0.3,
                            ),
                          )
                        ],
                      )
                    ]),
                  ),
                  const SizedBox(height: 30),
                  // Show loading spinner over buttons when authenticating
                  if (authState is AuthLoading)
                    const CircularProgressIndicator(color: Colors.white)
                  else ...[
                    MainButton(
                      iconpath: 'assets/icons/fi_phone.svg',
                      iconColor: isPrivacyPolicyChecked ? const Color(0xFF004D65) : Colors.white.withOpacity(0.35),
                      title: AppLocalizations.of(context)?.translate("Continue with Mobile") ?? "Continue with Mobile",
                      bgColor: isPrivacyPolicyChecked ? Colors.white : Colors.white.withOpacity(0.06),
                      titleColor: isPrivacyPolicyChecked ? const Color(0xFF004D65) : Colors.white.withOpacity(0.35),
                      borderColor: isPrivacyPolicyChecked ? null : Colors.white.withOpacity(0.12),
                      radius: 100,
                      iconSize: 16,
                      titleFontSize: 16,
                      onTap: () {
                        if (_checkPrivacyPolicy()) {
                          AnalyticsService.logLogin(method: 'phone');
                          onBordingProvider.updatestepsCount(0);
                          Navigator.pushNamed(context, MobileLoginScreen.loginRoute);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    MainButton(
                      iconpath: 'assets/icons/mail.svg',
                      iconColor: isPrivacyPolicyChecked ? const Color(0xFF004D65) : Colors.white.withOpacity(0.35),
                      title: AppLocalizations.of(context)?.translate("Continue with Email") ?? "Continue with Email",
                      bgColor: isPrivacyPolicyChecked ? Colors.white : Colors.white.withOpacity(0.06),
                      titleColor: isPrivacyPolicyChecked ? const Color(0xFF004D65) : Colors.white.withOpacity(0.35),
                      borderColor: isPrivacyPolicyChecked ? null : Colors.white.withOpacity(0.12),
                      radius: 100,
                      iconSize: 16,
                      titleFontSize: 16,
                      onTap: () {
                        if (_checkPrivacyPolicy()) {
                          AnalyticsService.logLogin(method: 'email');
                          onBordingProvider.updatestepsCount(0);
                          Navigator.pushNamed(context, EmailLoginScreen.loginRoute);
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Checkbox(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        value: isPrivacyPolicyChecked,
                        activeColor: Colors.white,
                        checkColor: LColors.teal,
                        fillColor: WidgetStateProperty.resolveWith<Color>(
                          (states) {
                            if (states.contains(WidgetState.selected)) {
                              return Colors.white;
                            }
                            return Colors.transparent;
                          },
                        ),
                        side: BorderSide(
                          color: Colors.white.withOpacity(0.5),
                          width: 1,
                        ),
                        onChanged: (value) {
                          setState(() {
                            isPrivacyPolicyChecked = value!;
                          });
                        },
                      ),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Satoshi-Regular',
                          ),
                          children: [
                            const TextSpan(text: "I agree to the "),
                            TextSpan(
                              text: "Privacy Policy",
                              style: const TextStyle(
                                color: Color(0xFF8CD8F5),
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                                decorationColor: Color(0xFF8CD8F5),
                                fontFamily: 'Satoshi-Bold',
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.pushNamed(context, PrivacyPolicyPage.privacyPolicyPageRoute);
                                },
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 22),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Satoshi-Regular',
                      ),
                      children: [
                        const TextSpan(text: "Don't have an account? "),
                        TextSpan(
                          text: "Sign Up",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                            fontFamily: 'Satoshi-Bold',
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              AnalyticsService.logSignUp(method: 'phone');
                              Navigator.pushNamed(context, CreatSteps.creatStepsRoute);
                            },
                        ),
                      ],
                    ),
                  )
                ],
              );
            },
          )),
    ));
  }
}
