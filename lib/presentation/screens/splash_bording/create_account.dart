import 'package:flutter/gestures.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/other/settings/privacy_policy.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/utils/validation_utils.dart';
import '../../../language/localization/app_localization.dart';
import '../../widgets/main_button.dart';
import '../auth/mobile_login_screen.dart';
import 'package:nexspace/core/ui.dart';

class CreateAccount extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;

  const CreateAccount(
      {super.key,
      required this.onBordingProvider,
      required this.onbordingCubit});

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  bool? isPrivacyPolicyChecked = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Padding(
        padding: EdgeInsets.only(
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 64,
                width: 64,
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: LColors.teal,
                    borderRadius: BorderRadius.circular(12)),
                child: Image.asset(
                  'assets/Image/logo-white.png',
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                AppLocalizations.of(context)?.translate("Create an Account!") ??
                    "Create an Account!",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 16),
            TextFieldPro(
              labelText: "Full Name",
              controller: widget.onBordingProvider.name,
              hintText: AppLocalizations.of(context)?.translate("John Doe") ??
                  "John Doe",
              onChangee: (e) {
                widget.onBordingProvider.updateNameFiled(
                    controller: widget.onBordingProvider.name, value: e);
              },
              textalingn: TextAlign.start,
              inputType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              format: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))
              ],
              suffixIconPath: widget.onBordingProvider.name.text.isEmpty
                  ? ""
                  : "assets/icons/verify.svg",
            ),
            const SizedBox(height: 14),
            // TextFieldPro(
            //   controller: onBordingProvider.phone,
            //   labelText:
            //       AppLocalizations.of(context)?.translate("Phone") ?? "Phone",
            //   hintText:
            //       AppLocalizations.of(context)?.translate("e.g.,999******00") ??
            //           "e.g.,999******00",
            //   readOnly: onBordingProvider.isEmailEdite,
            //   onChangee: (e) {
            //     onBordingProvider.updateNameFiled(
            //         controller: onBordingProvider.phone, value: e);
            //   },
            //   textalingn: TextAlign.start,
            //   suffixIconPath: onBordingProvider.phone.text.isEmpty
            //       ? ""
            //       : "assets/icons/verify.svg",
            // ),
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
              controller: widget.onBordingProvider.mobileNumber,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              dropdownIcon: const Icon(
                Icons.arrow_drop_down,
              ),
              dropdownTextStyle: Theme.of(context).textTheme.bodyMedium,
              style: Theme.of(context).textTheme.bodyMedium!,
              onCountryChanged: (value) {
                widget.onBordingProvider.ccode =
                    widget.onBordingProvider.updateVeriable(value.dialCode);
                print("++++++${widget.onBordingProvider.ccode}");
              },
              onChanged: (value) {
                widget.onBordingProvider.updateNameFiled(
                    controller: widget.onBordingProvider.mobileNumber,
                    value: value.number);
              },
              decoration: InputDecoration(
                helperText: null,
                hintText: AppLocalizations.of(context)
                        ?.translate("e.g., 999*****00") ??
                    "e.g., 999*****00",
                hintStyle: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: LColors.textSecondary),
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
              invalidNumberMessage: AppLocalizations.of(context)
                      ?.translate("Please enter your mobile number") ??
                  "Please enter your mobile number",
            ),
            const SizedBox(height: 14),
            TextFieldPro(
              labelText: "Email",
              controller: widget.onBordingProvider.emailController,
              hintText: "example@email.com",
              inputType: TextInputType.emailAddress,
              textalingn: TextAlign.start,
              onChangee: (e) {
                widget.onBordingProvider.updateNameFiled(
                  controller: widget.onBordingProvider.emailController,
                  value: e,
                );
              },
              suffixIconPath:
                  widget.onBordingProvider.emailController.text.isEmpty
                      ? ""
                      : "assets/icons/verify.svg",
            ),
            const SizedBox(height: 14),
            TextFieldPro(
              controller: widget.onBordingProvider.password,
              inputType: TextInputType.visiblePassword,
              labelText: AppLocalizations.of(context)?.translate("Password") ??
                  "Password",
              hintText: AppLocalizations.of(context)?.translate("Password") ??
                  "Password",
              onChangee: (e) {
                widget.onBordingProvider.updateNameFiled(
                    controller: widget.onBordingProvider.password, value: e);
              },
              obscureText: widget.onBordingProvider.isLast,
              textalingn: TextAlign.start,
              surfixOntap: () {
                widget.onBordingProvider.updateIsLast();
              },
              suffixIconPath: widget.onBordingProvider.isLast
                  ? "assets/icons/eye-slash.svg"
                  : "assets/icons/eye.svg",
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                "Minimum 6 characters",
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
            const SizedBox(height: 10),
            // Extra spacing pushes confirm-password above keyboard
            const SizedBox(height: 8),
            TextFieldPro(
              controller: widget.onBordingProvider.confirmPassword,
              inputType: TextInputType.visiblePassword,
              labelText: "Confirm Password",
              hintText: "Confirm Password",
              obscureText: widget.onBordingProvider.isLast,
              textalingn: TextAlign.start,
              onChangee: (e) {
                widget.onBordingProvider.updateNameFiled(
                    controller: widget.onBordingProvider.confirmPassword,
                    value: e);
              },
              surfixOntap: () {
                widget.onBordingProvider.updateIsLast();
              },
              suffixIconPath: widget.onBordingProvider.isLast
                  ? "assets/icons/eye-slash.svg"
                  : "assets/icons/eye.svg",
            ),
            // Extra bottom padding ensures confirm-password is never hidden
            SizedBox(
                height: MediaQuery.of(context).viewInsets.bottom > 0 ? 20 : 20),
            GestureDetector(
              onTap: () {
                setState(() {
                  isPrivacyPolicyChecked = !isPrivacyPolicyChecked!;
                });
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      value: isPrivacyPolicyChecked,
                      activeColor: LColors.teal, // checked background
                      checkColor: Colors.white, // tick color
                      onChanged: (value) {
                        setState(() {
                          isPrivacyPolicyChecked = value!;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          color: LColors.tealDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Satoshi-Regular',
                        ),
                        children: [
                          const TextSpan(text: "I agree to the "),
                          TextSpan(
                            text: "Privacy Policy",
                            style: const TextStyle(
                              color: LColors.teal,
                              decoration: TextDecoration.underline,
                              fontFamily: 'Satoshi-Bold',
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.pushNamed(context,
                                    PrivacyPolicyPage.privacyPolicyPageRoute);
                              },
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            MainButton(
              title: AppLocalizations.of(context)?.translate("Sign Up") ??
                  "Sign Up",
              titleColor: Colors.white,
              bgColor: (isPrivacyPolicyChecked == true)
                  ? LColors.teal
                  : AppColors.greyLight,
              radius: 80,
              onTap: () async {
                final provider = widget.onBordingProvider;

                final name = provider.name.text.trim();
                final phone = provider.mobileNumber.text.trim();
                final email = provider.emailController.text.trim();
                final password = provider.password.text.trim();
                final confirmPassword = provider.confirmPassword.text.trim();

                // 🔹 Helper validators
                bool isValidEmail(String email) {
                  return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
                }

                // 🔹 Validation checks (clean & readable)
                if (name.isEmpty) {
                  SnackbarHelper.showError(context, "Please enter your name");
                  return;
                }

                if (phone.isEmpty) {
                  SnackbarHelper.showError(
                      context, "Please enter your phone number");
                  return;
                }

                if (email.isEmpty) {
                  SnackbarHelper.showError(context, "Please enter your email");
                  return;
                }

                if (!isValidEmail(email)) {
                  SnackbarHelper.showError(
                      context, "Please enter a valid email");
                  return;
                }

                final passwordError = ValidationUtils.validatePassword(password);
                if (passwordError != null) {
                  SnackbarHelper.showError(context, passwordError);
                  return;
                }

                if (confirmPassword.isEmpty) {
                  SnackbarHelper.showError(
                      context, "Please confirm your password");
                  return;
                }

                if (password != confirmPassword) {
                  SnackbarHelper.showError(context, "Passwords do not match");
                  return;
                }

                // Validate mobile number format
                String? mobileValidationError =
                    ValidationUtils.validateMobileNumber(phone);
                if (mobileValidationError != null) {
                  SnackbarHelper.showError(context, mobileValidationError);
                  return;
                }

                // Get cleaned mobile number
                String? cleanedMobile =
                    ValidationUtils.getCleanMobileNumber(phone);
                if (cleanedMobile == null) {
                  SnackbarHelper.showError(
                      context, "Please enter a valid 10-digit mobile number");
                  return;
                }

                if (isPrivacyPolicyChecked != true) {
                  SnackbarHelper.showError(
                      context, "Please accept privacy policy");
                  return;
                }

                try {
                  // 🔹 API Call
                  final mobileCheck =
                      await BlocProvider.of<OnbordingCubit>(context)
                          .mobileCheckApi(
                    context,
                    number: phone,
                    ccode: provider.ccode,
                  );

                  if (mobileCheck == false) {
                    return;
                  }

                  final otpSent = await widget.onbordingCubit.generateOtp(
                      context,
                      ccode: provider.ccode,
                      mobile: phone,
                      type: "register");

                  if (otpSent == true) {
                    // Save step 0 data before advancing to OTP step
                    await provider.saveStepFormData(0, context: context);
                    await provider.saveStepProgress(0);
                    provider.updatestepsCount(1);
                  }
                } catch (error) {
                  SnackbarHelper.showError(context, error.toString());
                }
              },
            ),
            const SizedBox(height: 16),
            Center(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: LColors.tealDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Satoshi-Regular',
                  ),
                  children: [
                    const TextSpan(text: "Already have an account? "),
                    TextSpan(
                      text: "Sign In",
                      style: const TextStyle(
                        color: LColors.teal,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        fontFamily: 'Satoshi-Bold',
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushNamed(
                              context, MobileLoginScreen.loginRoute);
                        },
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  bool isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }
}
