import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_state.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/bottombar.dart';
import 'package:nexspace/presentation/screens/splash_bording/creat_steps.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/modules/auth/cubit/auth_cubit.dart';
import 'package:nexspace/modules/auth/cubit/auth_state_old.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/utils/validation_utils.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class EmailLoginScreen extends StatefulWidget {
  const EmailLoginScreen({super.key});
  static const String loginRoute = "/emailLoginScreen";

  @override
  State<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends State<EmailLoginScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'email_login_screen';

  late OnBordingProvider onBordingProvider;
  @override
  void initState() {
    super.initState();
    BlocProvider.of<OnbordingCubit>(context).smstypeapi(context);
    onBordingProvider = Provider.of<OnBordingProvider>(context, listen: false);
    onBordingProvider.mobileNumber.text = '';
  }

  late OnbordingCubit onbordingCubit;

  int? otpvarable;
  bool? rememberMe = false;
  @override
  Widget build(BuildContext context) {
    onBordingProvider = Provider.of<OnBordingProvider>(context);
    onbordingCubit = Provider.of<OnbordingCubit>(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // const Row(
                    //   mainAxisAlignment: MainAxisAlignment.start,
                    //   children: [
                    //     BackButtons(),
                    //   ],
                    // ),

                    const SizBoxH(size: 0.04),
                    Container(
                      height: 64,
                      width: 64,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(color: LColors.teal, borderRadius: BorderRadius.circular(12)),
                      child: Image.asset(
                        'assets/Image/logo-white.png',
                      ),
                    ),
                    const SizBoxH(size: 0.04),
                    Text(
                      AppLocalizations.of(context)?.translate("Welcome back!") ?? "Welcome back!",
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizBoxH(size: 0.01),
                    // Text(
                    //   AppLocalizations.of(context)?.translate(
                    //           "Welcome back! Please enter your details.") ??
                    //       "Welcome back! Please enter your details.",
                    //   style: Theme.of(context).textTheme.bodyMedium,
                    // ),
                    const SizBoxH(size: 0.04),
                    TextFieldPro(
                      controller: onBordingProvider.emailLogin,
                      inputType: TextInputType.emailAddress,
                      labelText: "Email",
                      hintText: "e.g., example@company.com",
                      textalingn: TextAlign.start,
                    ),
                    const SizBoxH(size: 0.02),
                    TextFieldPro(
                        surfixOntap: () {
                          onBordingProvider.updatebloginPass();
                        },
                        obscureText: onBordingProvider.loginpassObs,
                        textalingn: TextAlign.start,
                        labelText: "Password",
                        suffixIconPath:
                            onBordingProvider.loginpassObs ? "assets/icons/eye-slash.svg" : "assets/icons/eye.svg",
                        controller: onBordingProvider.passwordLogin,
                        hintText: AppLocalizations.of(context)?.translate("Password") ?? "Password"),
                    const SizBoxH(size: 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                                checkColor: Colors.white,
                                activeColor: LColors.teal,
                                value: rememberMe,
                                onChanged: (val) {
                                  setState(() {
                                    rememberMe = val;
                                  });
                                }),
                            Text(
                              'Remember Me',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w500, color: LColors.tealDark),
                            )
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            AnalyticsService.logForgotPassword();
                            _showForgotPasswordSheet(context);
                          },
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(
                              color: LColors.teal,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizBoxH(size: 0.02),
                    MainButton(
                      title: AppLocalizations.of(context)?.translate("Sign In") ?? "Sign In",
                      titleColor: Colors.white,
                      bgColor: LColors.teal,
                      radius: 80,
                      onTap: () {
                        final email = onBordingProvider.emailLogin.text.trim();
                        final password = onBordingProvider.passwordLogin.text;

                        if (email.isEmpty) {
                          SnackbarHelper.showError(context, "Please enter your email");
                          return;
                        }
                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
                          SnackbarHelper.showError(context, "Please enter a valid email address");
                          return;
                        }
                        if (password.isEmpty) {
                          SnackbarHelper.showError(context, "Please enter your password");
                          return;
                        }

                        AnalyticsService.logLogin(method: 'email');
                        BlocProvider.of<OnbordingCubit>(context).loginWithEmailPass(
                          context: context,
                          email: email,
                          password: password,
                        );
                      },
                    ),
                    const SizBoxH(size: 0.02),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(color: LColors.tealDark, fontSize: 16, fontWeight: FontWeight.w500),
                        children: [
                          const TextSpan(text: "Don't have an account? "),
                          TextSpan(
                            text: "Sign Up",
                            style: TextStyle(
                              color: LColors.teal,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                onBordingProvider.updatestepsCount(0);
                                Navigator.pushNamed(context, CreatSteps.creatStepsRoute);
                              },
                          ),
                        ],
                      ),
                    )
                    // onbordingCubit.smaTypeApiModel?.socialLoginEnabled == "No" ? const SizedBox() :    LoginWithButton(
                    //     bgColor: Colors.transparent,
                    //     title: AppLocalizations.of(context)?.translate("Connect with Google") ?? "Connect with Google",
                    //     iconpath: "assets/icons/google.svg",textColor: Theme.of(context).indicatorColor,
                    //     onTap: () {
                    //       BlocProvider.of<AuthCubit>(context).signInWithGoogle(context);
                    //     }),
                    // const SizBoxH(size: 0.018),
                    // onbordingCubit.smaTypeApiModel?.socialLoginEnabled == "No" ? const SizedBox() :  LoginWithButton(
                    //   bgColor: Colors.transparent,
                    //   // title: "Connect with Facebook".tr,
                    //   title: AppLocalizations.of(context)?.translate("Connect with Facebook") ?? "Connect with Facebook",
                    //   iconpath: "assets/icons/facebook.svg",
                    //     textColor: Theme.of(context).indicatorColor,
                    //   onTap: () {
                    //     BlocProvider.of<AuthCubit>(context)
                    //         .signInWithFacebook(context);
                    //   },
                    // ),
                    // const SizBoxH(size: 0.018),
                    // onbordingCubit.smaTypeApiModel?.socialLoginEnabled == "No" ? SizedBox() :  LoginWithButton(
                    //   bgColor: Colors.transparent,
                    //   // title: "Connect with Apple".tr,
                    //   title: AppLocalizations.of(context)?.translate("Connect with Apple") ?? "Connect with Apple",
                    //   iconpath: "assets/icons/applelogo.svg",
                    //   textColor: Theme.of(context).indicatorColor,
                    //   onTap: () {
                    //     BlocProvider.of<AuthCubit>(context).signInWithApple(context);
                    //   },
                    // ),
                  ],
                ),
              ),
            ),
            BlocConsumer<OnbordingCubit, OnbordingState>(listener: (context, state) {
              if (state is ErrorState) {
                SnackbarHelper.showError(context, state.error);
              }
              if (state is CompletSteps) {
                _navigateAfterLogin(context, onboardingCompleted: state.onboardingCompleted);
              }
            }, builder: (context, state) {
              if (state is LoadingState) {
                return Center(child: CircularProgressIndicator(color: LColors.teal));
              } else {
                return const IgnorePointer(child: SizedBox.shrink());
              }
            }),
            BlocConsumer<AuthCubit, AuthStates>(listener: (context, state) {
              if (state is AuthErrorState) {
                SnackbarHelper.showError(context, state.errorMessage);
              }

              if (state is AuthLoggedInState) {
                Navigator.pushNamed(context, CreatSteps.creatStepsRoute);
                onBordingProvider.setDataInFildes(state.firebaseuser);
              }

              if (state is AuthUserHomeState) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  BottomBar.bottomBarRoute,
                  (route) => false,
                );
              }
            }, builder: (context, state) {
              if (state is AuthLoading) {
                return Center(child: CircularProgressIndicator(color: LColors.teal));
              } else {
                return const IgnorePointer(child: SizedBox.shrink());
              }
            })
          ],
        ),
      ),
    );
  }

  void _navigateAfterLogin(BuildContext context, {required bool onboardingCompleted}) {
    if (!mounted || !context.mounted) return;
    if (onboardingCompleted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => BottomBar()),
        (route) => false,
      );
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const CreatSteps()),
        (route) => false,
      );
    }
  }

  void _showForgotPasswordSheet(BuildContext context) {
    final mobileController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    String ccode = "91";
    bool otpSent = false;
    bool obscureNew = true;
    bool obscureConfirm = true;
    String? errorMessage;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24, right: 24, top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reset Password',
                    style: Theme.of(ctx).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  otpSent
                      ? 'Enter the OTP sent to your number and set a new password.'
                      : 'Enter your registered mobile number to receive an OTP.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                if (!otpSent) ...[
                  IntlPhoneField(
                    controller: mobileController,
                    initialCountryCode: "IN",
                    keyboardType: TextInputType.number,
                    showCountryFlag: false,
                    disableLengthCheck: true,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    onCountryChanged: (c) => ccode = c.dialCode,
                    onChanged: (v) => mobileController.text = v.number,
                    decoration: InputDecoration(
                      hintText: "e.g., 999*****00",
                      filled: true,
                      fillColor: Theme.of(ctx).cardColor,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: LColors.teal),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Theme.of(ctx).dividerTheme.color!),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: LColors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: LColors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: LColors.red, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorMessage!,
                              style: TextStyle(color: LColors.red, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  MainButton(
                    title: 'Send OTP',
                    bgColor: LColors.teal,
                    radius: 80,
                    onTap: () {
                      final mobile = mobileController.text.trim();
                      
                      // Validate mobile number format
                      String? validationError = ValidationUtils.validateMobileNumber(mobile);
                      if (validationError != null) {
                        setSheetState(() => errorMessage = validationError);
                        return;
                      }
                      
                      // Get cleaned mobile number
                      String? cleanedMobile = ValidationUtils.getCleanMobileNumber(mobile);
                      if (cleanedMobile == null) {
                        setSheetState(() => errorMessage = 'Please enter a valid 10-digit mobile number');
                        return;
                      }
                      
                      // Clear error on success
                      setSheetState(() => errorMessage = null);
                      
                      final cubit = BlocProvider.of<OnbordingCubit>(context);
                      cubit.checkAccountExists(context, number: cleanedMobile, ccode: ccode).then((exists) {
                        if (!mounted || !ctx.mounted) return;
                        if (!exists) {
                          setSheetState(() => errorMessage = 'No account is registered with this mobile number');
                          return;
                        }
                        
                        cubit.generateOtp(context,
                                ccode: ccode, mobile: cleanedMobile, type: 'forgot')
                            .then((sent) {
                          if (!mounted || !ctx.mounted) return;
                          if (sent == true) {
                            setSheetState(() => otpSent = true);
                          }
                        });
                      });
                    },
                  ),
                ] else ...[
                  TextFieldPro(
                    controller: onBordingProvider.otpController,
                    inputType: TextInputType.number,
                    labelText: 'OTP',
                    hintText: 'Enter 6-digit OTP',
                    textalingn: TextAlign.start,
                    format: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFieldPro(
                    controller: newPasswordController,
                    inputType: TextInputType.visiblePassword,
                    labelText: 'New Password',
                    hintText: 'Min. 6 characters',
                    textalingn: TextAlign.start,
                    obscureText: obscureNew,
                    suffixIconPath: obscureNew
                        ? "assets/icons/eye-slash.svg"
                        : "assets/icons/eye.svg",
                    surfixOntap: () => setSheetState(() => obscureNew = !obscureNew),
                  ),
                  const SizedBox(height: 12),
                  TextFieldPro(
                    controller: confirmPasswordController,
                    inputType: TextInputType.visiblePassword,
                    labelText: 'Confirm Password',
                    hintText: 'Re-enter new password',
                    textalingn: TextAlign.start,
                    obscureText: obscureConfirm,
                    suffixIconPath: obscureConfirm
                        ? "assets/icons/eye-slash.svg"
                        : "assets/icons/eye.svg",
                    surfixOntap: () => setSheetState(() => obscureConfirm = !obscureConfirm),
                  ),
                  const SizedBox(height: 16),
                  if (errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: LColors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: LColors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: LColors.red, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorMessage!,
                              style: TextStyle(color: LColors.red, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  MainButton(
                    title: 'Reset Password',
                    bgColor: LColors.teal,
                    radius: 80,
                    onTap: () {
                      final otp = onBordingProvider.otpController.text.trim();
                      final newPass = newPasswordController.text;
                      final confirmPass = confirmPasswordController.text;
                      final mobile = mobileController.text.trim();
                      
                      // Validate OTP
                      if (otp.isEmpty) {
                        setSheetState(() => errorMessage = 'Please enter the OTP');
                        return;
                      }
                      if (otp.length != 6) {
                        setSheetState(() => errorMessage = 'OTP must be 6 digits');
                        return;
                      }
                      
                      // Validate mobile
                      String? mobileError = ValidationUtils.validateMobileNumber(mobile);
                      if (mobileError != null) {
                        setSheetState(() => errorMessage = mobileError);
                        return;
                      }
                      
                      String? cleanedMobile = ValidationUtils.getCleanMobileNumber(mobile);
                      if (cleanedMobile == null) {
                        setSheetState(() => errorMessage = 'Please enter a valid mobile number');
                        return;
                      }
                      
                      // Validate password
                      final passwordError = ValidationUtils.validatePassword(newPass);
                      if (passwordError != null) {
                        setSheetState(() => errorMessage = passwordError);
                        return;
                      }
                      if (newPass != confirmPass) {
                        setSheetState(() => errorMessage = 'Passwords do not match');
                        return;
                      }
                      
                      // Clear error on success
                      setSheetState(() => errorMessage = null);
                      
                      final cubit = BlocProvider.of<OnbordingCubit>(context);
                      cubit.verifyOtp(context, ccode: ccode, mobile: cleanedMobile, otp: otp, type: 'forgot').then((isValid) {
                        if (!mounted || !ctx.mounted) return;
                        if (isValid == true) {
                          cubit.forgotPassApi(
                            mobile: cleanedMobile,
                            password: newPass,
                            ccode: ccode,
                            context: context,
                          );
                          Navigator.pop(ctx);
                        } else {
                          setSheetState(() {
                            errorMessage = 'Invalid OTP';
                          });
                        }
                      });
                    },
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          );
        });
      },
    );
  }
}
