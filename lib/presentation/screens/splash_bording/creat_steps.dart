import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_state.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/bottombar.dart';
import 'package:nexspace/presentation/screens/splash_bording/create_account.dart';
import 'package:nexspace/presentation/screens/splash_bording/looking_for.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/screens/splash_bording/onboarding_resume_dialog.dart';
import 'package:nexspace/presentation/screens/splash_bording/otp_screen.dart';
import 'package:nexspace/presentation/screens/splash_bording/professional_profile.dart';
import 'package:nexspace/presentation/screens/splash_bording/profile_picture.dart';
import 'package:nexspace/presentation/screens/splash_bording/select_age_widget.dart';
import 'package:nexspace/presentation/screens/splash_bording/select_gender.dart';
import 'package:nexspace/presentation/screens/splash_bording/select_language.dart';
import 'package:nexspace/presentation/screens/splash_bording/select_location.dart';
import 'package:nexspace/presentation/screens/splash_bording/skills_expertise.dart';
import 'package:nexspace/presentation/screens/splash_bording/social_links.dart';
import 'package:nexspace/presentation/screens/splash_bording/professional_bio_screen.dart';
import 'package:nexspace/presentation/screens/splash_bording/personal_bio_screen.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/onboarding_persistence_service.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/core/ui.dart';

class CreatSteps extends StatefulWidget {
  static const String creatStepsRoute = "/creatSteps";
  const CreatSteps({super.key});

  @override
  State<CreatSteps> createState() => _CreatStepsState();
}

class _CreatStepsState extends State<CreatSteps> {
  @override
  void initState() {
    super.initState();

    AnalyticsService.logScreenView('onboarding_steps');
    AnalyticsService.logOnboardingStepStarted(0, 'create_account');

    // Check for incomplete onboarding on init
    _checkAndRestoreOnboarding();

    BlocProvider.of<OnbordingCubit>(context).smstypeapi(context);

    // BlocProvider.of<OnbordingCubit>(context)
    //     .relationGoalListApi()
    //     .then((value) {
    //   onBordingProvider.setRelationGoalModel(value);
    // });

    BlocProvider.of<OnbordingCubit>(context).getInterestApi().then((value) {
      onBordingProvider.setInterestModel(value);
    });

    BlocProvider.of<OnbordingCubit>(context).languagelistApi().then((value) {
      onBordingProvider.setlanguageModel(value);
    });

    // BlocProvider.of<OnbordingCubit>(context).religionApi().then((value) {
    //   onBordingProvider.setreligionModel(value);
    // });
  }

  @override
  void dispose() {
    super.dispose();
    onBordingProvider.desposee();
  }

  /// Check for incomplete onboarding and restore or show dialog
  Future<void> _checkAndRestoreOnboarding() async {
    final hasIncomplete = await onBordingProvider.hasIncompleteOnboarding();
    if (hasIncomplete && mounted) {
      final step = await OnboardingPersistenceService.getCurrentStep();
      // Show resume dialog
      OnboardingResumeDialog.show(
        context: context,
        currentStep: step,
        onContinue: () async {
          // Restore data and navigate to saved step
          await onBordingProvider.restoreOnboardingData();
        },
        onStartNew: () async {
          // Clear old progress
          await onBordingProvider.clearOnboardingProgress();
        },
      );
    }
  }

  late OnBordingProvider onBordingProvider;
  late OnbordingCubit onbordingCubit;

  @override
  Widget build(BuildContext context) {
    onBordingProvider = Provider.of<OnBordingProvider>(context);
    onbordingCubit = Provider.of<OnbordingCubit>(context);
    return PopScope(
      canPop: onBordingProvider.stepsCount == 0 ? true : false,
      onPopInvoked: (b) async {
        if (onBordingProvider.stepsCount == 0) {
          // await GoogleSignIn().signOut();
          // await FacebookAuth.instance.logOut();
        } else {
          onBordingProvider.updatestepsCount(onBordingProvider.stepsCount - 1);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        bottomNavigationBar: (onBordingProvider.stepsCount == 0 ||
                onBordingProvider.stepsCount == 1)
            ? null
            : Padding(
                padding: const EdgeInsets.only(
                    left: 20, right: 20, bottom: 20, top: 10),
                child: MainButton(
                  onTap: () {
                    final int step = onBordingProvider.stepsCount;
                    // Step 2: Profile pic (step3) - no validation, allow continue
                    if (step == 2) {
                      onBordingProvider
                          .saveStepFormData(2, context: context)
                          .then((_) {
                        onBordingProvider.saveStepProgress(2).then((_) {
                          AnalyticsService.logOnboardingStepCompleted(
                              2, 'profile_picture');
                          onBordingProvider.updatestepsCount(3);
                        });
                      });
                    } else if (step == 3) {
                      // Step 3: Birthdate (step4)
                      if (onBordingProvider.bdatePicker != null) {
                        onBordingProvider
                            .saveStepFormData(3, context: context)
                            .then((_) {
                          onBordingProvider.saveStepProgress(3).then((_) {
                            AnalyticsService.logOnboardingStepCompleted(
                                3, 'select_age');
                            onBordingProvider.updatestepsCount(4);
                          });
                        });
                      } else {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Please select your date of birth") ??
                                "Please select your date of birth");
                      }
                    } else if (step == 4) {
                      // Step 4: Gender (step5)
                      if (onBordingProvider.select >= 0) {
                        onBordingProvider
                            .saveStepFormData(4, context: context)
                            .then((_) {
                          onBordingProvider.saveStepProgress(4).then((_) {
                            AnalyticsService.logOnboardingStepCompleted(
                                4, 'select_gender');
                            onBordingProvider.updatestepsCount(5);
                          });
                        });
                      } else {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)
                                    ?.translate("Please select gender") ??
                                "Please select gender");
                      }
                    } else if (step == 5) {
                      // Step 5: City (step6) - no provider field, allow continue
                      onBordingProvider
                          .saveStepFormData(5, context: context)
                          .then((_) {
                        onBordingProvider.saveStepProgress(5).then((_) {
                          AnalyticsService.logOnboardingStepCompleted(
                              5, 'select_location');
                          onBordingProvider.updatestepsCount(6);
                        });
                      });
                    } else if (step == 6) {
                      // Step 6: Languages (step7)
                      if (onBordingProvider.selectedLanguage.isNotEmpty) {
                        onBordingProvider
                            .saveStepFormData(6, context: context)
                            .then((_) {
                          onBordingProvider.saveStepProgress(6).then((_) {
                            AnalyticsService.logOnboardingStepCompleted(
                                6, 'select_language');
                            onBordingProvider.updatestepsCount(7);
                          });
                        });
                      } else {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Please select at least one language") ??
                                "Please select at least one language");
                      }
                    } else if (step == 7) {
                      // Step 7: Professional profile (step8)
                      if (onBordingProvider.selectedProfessionalRole != null &&
                          onBordingProvider.selectedIndustries.isNotEmpty) {
                        onBordingProvider
                            .saveStepFormData(7, context: context)
                            .then((_) {
                          onBordingProvider.saveStepProgress(7).then((_) {
                            AnalyticsService.logOnboardingStepCompleted(
                                7, 'professional_profile');
                            onBordingProvider.updatestepsCount(8);
                          });
                        });
                      } else if (onBordingProvider.selectedProfessionalRole ==
                          null) {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Please select what best describes you") ??
                                "Please select what best describes you");
                      } else {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Please select at least one industry") ??
                                "Please select at least one industry");
                      }
                    } else if (step == 8) {
                      // Step 8: Professional Bio [NEW]
                      final text = onBordingProvider.bio.text.trim();
                      if (text.isEmpty) {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Please write a professional bio") ??
                                "Please write a professional bio");
                      } else if (text.length > 500) {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Professional bio cannot exceed 500 characters") ??
                                "Professional bio cannot exceed 500 characters");
                      } else {
                        onBordingProvider
                            .saveStepFormData(8, context: context)
                            .then((_) {
                          onBordingProvider.saveStepProgress(8).then((_) {
                            AnalyticsService.logOnboardingStepCompleted(
                                8, 'professional_bio');
                            onBordingProvider.updatestepsCount(9);
                          });
                        });
                      }
                    } else if (step == 9) {
                      // Step 9: What are you looking for (previously step 8)
                      if (onBordingProvider.selectedLookingFor.isNotEmpty) {
                        onBordingProvider
                            .saveStepFormData(9, context: context)
                            .then((_) {
                          onBordingProvider.saveStepProgress(9).then((_) {
                            AnalyticsService.logOnboardingStepCompleted(
                                9, 'looking_for');
                            onBordingProvider.updatestepsCount(10);
                          });
                        });
                      } else {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Please select at least one option") ??
                                "Please select at least one option");
                      }
                    } else if (step == 10) {
                      // Step 10: Personal Bio [NEW]
                      final text = onBordingProvider.personalBio.text.trim();
                      if (text.isEmpty) {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Please write a personal bio") ??
                                "Please write a personal bio");
                      } else if (text.length < 20) {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Personal bio must be at least 20 characters") ??
                                "Personal bio must be at least 20 characters");
                      } else if (text.length > 500) {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Personal bio cannot exceed 500 characters") ??
                                "Personal bio cannot exceed 500 characters");
                      } else {
                        onBordingProvider
                            .saveStepFormData(10, context: context)
                            .then((_) {
                          onBordingProvider.saveStepProgress(10).then((_) {
                            AnalyticsService.logOnboardingStepCompleted(
                                10, 'personal_bio');
                            onBordingProvider.updatestepsCount(11);
                          });
                        });
                      }
                    } else if (step == 11) {
                      // Dismiss keyboard first so text field value is committed
                      FocusScope.of(context).unfocus();
                      // Step 11: Skills (previously step 9)
                      if (onBordingProvider.selectedSkills.isNotEmpty) {
                        // Small delay to ensure keyboard dismissed and text committed
                        Future.delayed(const Duration(milliseconds: 100), () {
                          onBordingProvider
                              .saveStepFormData(11, context: context)
                              .then((_) {
                            onBordingProvider.saveStepProgress(11).then((_) {
                              AnalyticsService.logOnboardingStepCompleted(
                                  11, 'skills_expertise');
                              onBordingProvider.updatestepsCount(12);
                            });
                          });
                        });
                      } else {
                        SnackbarHelper.showError(
                            context,
                            AppLocalizations.of(context)?.translate(
                                    "Please select at least one skill") ??
                                "Please select at least one skill");
                      }
                    } else if (step == 12) {
                      // Save step 12 data before API call
                      onBordingProvider.saveStepFormData(12, context: context);
                      onBordingProvider.saveStepProgress(12);
                      // Step 12: Social links (previously step 10) - validate URLs first
                      final urlError = SocialLinks.validate(onBordingProvider);
                      if (urlError != null) {
                        SnackbarHelper.showError(context, urlError);
                        return;
                      }
                      // Validate help text field (skills step asks user to confirm)
                      BlocProvider.of<OnbordingCubit>(context)
                          .registerUserApi(
                              name: onBordingProvider.name.text,
                              email: onBordingProvider.emailController.text,
                              mobile: onBordingProvider.mobileNumber.text,
                              ccode: "+${onBordingProvider.ccode}",
                              bday: onBordingProvider.bdatePicker != null
                                  ? onBordingProvider.bdatePicker!
                                      .toString()
                                      .split(" ")
                                      .first
                                  : "",
                              searchPreference: onBordingProvider
                                  .maleFemaleBoth(onBordingProvider.select1),
                              rediusSearch: onBordingProvider.kmCounter
                                  .toStringAsFixed(2),
                              relationGoal:
                                  onBordingProvider.relationGoal.toString(),
                              profileBio: onBordingProvider.bio.text,
                              personalBio: onBordingProvider.personalBio.text,
                              intrest: onBordingProvider.selectHobi.join(","),
                              language:
                                  onBordingProvider.selectedLanguage.join(","),
                              password: onBordingProvider.password.text,
                              refCode: onBordingProvider.referelCode.text,
                              gender: onBordingProvider
                                  .maleFemaleOther(onBordingProvider.select),
                              lat: onBordingProvider.lat.toString(),
                              long: onBordingProvider.long.toString(),
                              religon:
                                  onBordingProvider.selectReligion.toString(),
                              images: onBordingProvider.profileImage != null
                                  ? [onBordingProvider.profileImage!]
                                  : [],
                              city:
                                  onBordingProvider.locationNameController.text,
                              lookingFor: onBordingProvider.selectedLookingFor
                                  .join(","),
                              skills:
                                  onBordingProvider.selectedSkills.join(","),
                              helpTopics:
                                  onBordingProvider.helpTextController.text,
                              currentRole:
                                  onBordingProvider.selectedProfessionalRole ??
                                      "",
                              industry: onBordingProvider.selectedIndustries
                                  .join(","),
                              experienceYears:
                                  onBordingProvider.selectedExperienceLevel ??
                                      "",
                              companyType:
                                  onBordingProvider.selectedCompanyType ?? "",
                              companyName:
                                  onBordingProvider.companyNameController.text,
                              instagramUrl: onBordingProvider.instagramController.text,
                              facebookUrl: onBordingProvider.facebookController.text,
                              linkedinUrl: onBordingProvider.linkedinController.text,
                              context: context)
                          .then((value) {
                        if (value.result == true) {
                          // Analytics: onboarding complete + profile created
                          AnalyticsService.logOnboardingStepCompleted(
                              10, 'social_links');
                          AnalyticsService.logOnboardingCompleted();
                          AnalyticsService.logProfileCreated();
                          onBordingProvider.name.text = "";
                          onBordingProvider.mobileNumber.text = "";
                          onBordingProvider.ccode = "91";
                          onBordingProvider.bdatePicker = null;
                          onBordingProvider.select1 = -1;
                          onBordingProvider.kmCounter = 10;
                          onBordingProvider.relationGoal = -1;
                          onBordingProvider.bio.text = "";
                          onBordingProvider.personalBio.text = "";
                          onBordingProvider.selectHobi = [];
                          onBordingProvider.selectedLanguage = [];
                          onBordingProvider.selectedLookingFor = [];
                          onBordingProvider.selectedSkills = [];
                          onBordingProvider.helpTextController.clear();
                          onBordingProvider.password.text = "";
                          onBordingProvider.referelCode.text = "";
                          onBordingProvider.select = -1;
                          onBordingProvider.lat = 0.0;
                          onBordingProvider.long = 0.0;
                          onBordingProvider.selectReligion = -1;
                          onBordingProvider.images = [];
                          // Clear onboarding persistence on success
                          onBordingProvider.clearOnboardingProgress();
                          // Navigation is handled by BlocConsumer listening to CompletSteps
                        } else {
                          SnackbarHelper.showError(
                              context, value.responseMsg.toString());
                        }
                      }).catchError((error) {
                        // Handle API errors (network, timeout, server errors)
                        SnackbarHelper.showError(context,
                            "Registration failed: ${error.toString()}");
                      });
                    }
                  },
                  // backgroundColor: LColors.teal,
                  title: 'Continue',
                  bgColor: (onBordingProvider.stepsCount == 3 &&
                          onBordingProvider.bdatePicker == null)
                      ? AppColors.greyLight
                      : LColors.teal,
                  radius: 80,
                ),
              ),
        // backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(65),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    onBordingProvider.stepsCount == 0
                        ? const SizedBox()
                        : InkWell(
                            onTap: () {
                              onBordingProvider.updatestepsCount(
                                  onBordingProvider.stepsCount - 1);
                            },
                            child: SvgPicture.asset(
                              "assets/icons/BackIcon.svg",
                              height: 25,
                              width: 25,
                              colorFilter: ColorFilter.mode(
                                  Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.color ??
                                      Colors.black,
                                  BlendMode.srcIn),
                            ),
                          ),
                    const SizBoxW(size: 0.05),
                    Expanded(
                      child: Stack(
                        children: [
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                                color: Theme.of(context).dividerTheme.color!,
                                borderRadius: BorderRadius.circular(10)),
                            width: MediaQuery.of(context).size.width,
                          ),
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                                color: LColors.teal,
                                borderRadius: BorderRadius.circular(10)),
                            width: onBordingProvider.stepsCount == 0
                                ? 10
                                : (onBordingProvider.stepsCount * 2.2) *
                                    (MediaQuery.of(context).size.width * 0.027),
                          ),
                        ],
                      ),
                    ),
                    const SizBoxW(size: 0.05),
                    Text("${onBordingProvider.stepsCount + 1}/13")
                  ]),
                ],
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Builder(builder: (context) {
                switch (onBordingProvider.stepsCount) {
                  case 0:
                    return CreateAccount(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 1:
                    return OtpScreen(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 2:
                    return ProfilePicture(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 3:
                    return SelectAgeWidget(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 4:
                    return SelectGender(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 5:
                    return SelectLocation(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 6:
                    return SelectLanguage(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 7:
                    return ProfessionalProfile(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 8:
                    return ProfessionalBioScreen(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 9:
                    return LookingFor(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 10:
                    return PersonalBioScreen(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 11:
                    return SkillsExpertise(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  case 12:
                    return SocialLinks(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                  default:
                    return CreateAccount(
                      onBordingProvider: onBordingProvider,
                      onbordingCubit: onbordingCubit,
                    );
                }
              }),
              BlocConsumer<OnbordingCubit, OnbordingState>(
                  listener: (context, state) {
                if (state is CompletSteps) {
                  Navigator.pushNamedAndRemoveUntil(
                      context, BottomBar.bottomBarRoute, (route) => false);
                }
                if (state is ErrorState) {
                  SnackbarHelper.showError(context, state.error);
                }
              }, builder: (context, state) {
                if (state is LoadingState) {
                  return Container(
                    color: Colors.black26,
                    child: Center(
                        child: CircularProgressIndicator(color: LColors.teal)),
                  );
                } else {
                  // Use IgnorePointer so this transparent SizedBox doesn't block taps
                  return const IgnorePointer(child: SizedBox.shrink());
                }
              })
            ],
          ),
        ),
      ),
    );
  }
}
