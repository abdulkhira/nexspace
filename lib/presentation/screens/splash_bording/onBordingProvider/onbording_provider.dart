import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/data/models/relationGoalModel.dart';
import 'package:nexspace/extra_app_screen.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:otp_text_field/otp_field.dart';
import 'package:otp_text_field/otp_field_style.dart';
import 'package:otp_text_field/style.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/onboarding_persistence_service.dart';
import '../../../../data/localdatabase.dart';
import 'dart:io';
import '../../../../data/models/getinterest_model.dart';
import '../../../../data/models/languagemodel.dart';
import '../../../../data/models/religionmodel.dart';
import '../../../../language/localization/app_localization.dart';
import 'package:nexspace/core/utils/validation_utils.dart';
import '../../BottomNavBar/bottombar.dart';

class OnBordingProvider with ChangeNotifier {
  final name = TextEditingController();
  final mobileLogin = TextEditingController();
  final emailLogin = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final passwordLogin = TextEditingController();
  final referelCode = TextEditingController();
  final bio = TextEditingController();
  final personalBio = TextEditingController();
  final helpTextController = TextEditingController();
  final mobileNumber = TextEditingController();
  final otpController = TextEditingController();
  final emailController = TextEditingController();
  final languageContoller = TextEditingController();
  final hobieSearchContoller = TextEditingController();
  final religionSearchContoller = TextEditingController();
  final otherIndustryController = TextEditingController();
  final companyNameController = TextEditingController();
  final locationNameController = TextEditingController();
  final linkedinController = TextEditingController();
  final facebookController = TextEditingController();
  final instagramController = TextEditingController();
  String city = "";
  String state = "";
  String country = "";
  bool proisLast = true;

  updateProisLast(bool value) {
    proisLast = value;
    notifyListeners();
  }

  bool isLast = false;

  updateIsLast() {
    isLast = !isLast;
    notifyListeners();
  }

  desposee() {
    name.clear();
    password.clear();
    referelCode.clear();
    bio.clear();
    personalBio.clear();
    mobileNumber.clear();
    languageContoller.clear();
    hobieSearchContoller.clear();
    religionSearchContoller.clear();
    otherIndustryController.clear();
    companyNameController.clear();
    // phone.clear();
  }

  int onboradingCurrent = 0;
  PageController onbordingScroll = PageController();

  updateOnboradingCurrent(int value) {
    onboradingCurrent = value;
    notifyListeners();
  }

  List onBordingData = [
    {
      "title": "Find Your Professional Match",
      "subtitle": "Connect with professionals who align with your career goals and aspirations.",
      "image": "assets/Image/onboarding1.png",
    },
    {
      "title": "Build Meaningful Connections",
      "subtitle": "Network with like-minded individuals and grow your professional circle.",
      "image": "assets/Image/onboarding2.png",
    },
    {
      "title": "Discover Opportunities",
      "subtitle": "Unlock career opportunities and collaborations through your network.",
      "image": "assets/Image/onboarding3.png",
    },
    {
      "title": "Grow Your Career",
      "subtitle": "Take the next step in your professional journey with NexSpace",
      "image": "assets/Image/onboarding4.png",
    },
  ];

  List<XFile> images = [];
  final ImagePicker picker = ImagePicker();

  /// Profile image specifically selected during onboarding step 3
  XFile? profileImage;

  /// Custom industry value typed when "Other ❓" is selected
  String? otherIndustryValue;

  String ccode = "91";
  List manWoman = ["Man", "Woman", "Other"];
  List searchPref = ["Man", "Woman", "Both"];

  int select = -1;
  int select1 = -1;
  int stepsCount = 0;
  int selectReligion = -1;
  int relationGoal = -1;
  double kmCounter = 10;
  String otp = "";

  DateTime? bdatePicker;
  bool loginpassObs = true;

  updatebloginPass() {
    loginpassObs = !loginpassObs;
    notifyListeners();
  }

  updatebdate(DateTime date) {
    bdatePicker = date;
    notifyListeners();
  }

  RelationGoalModel? relationGoalData;
  InterestModel? getInterestModel;
  LanguageModel? languageModel;
  ReligionModel? religionModel;

  bool isEmailEdite = false;

  List selectHobi = [];
  List selectedLanguage = [];
  List<String> selectedLookingFor = [];
  List<String> selectedSkills = [];
  String? selectedProfessionalRole;
  List<String> selectedIndustries = [];
  String? selectedExperienceLevel;
  String? selectedCompanyType;
  List searchForLanguage = [];
  List searchForHobie = [];
  List searchForReligion = [];

  pickupImage(int index) async {
    if (images.length == index) {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        images.add(image);
        notifyListeners();
      }
    }
  }

  /// Pick profile image for onboarding (step 3) from gallery
  Future<void> pickProfileImageFromGallery() async {
    await _pickProfileImage(ImageSource.gallery);
  }

  /// Capture profile image for onboarding (step 3) from camera
  Future<void> pickProfileImageFromCamera() async {
    await _pickProfileImage(ImageSource.camera);
  }

  Future<void> _pickProfileImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      profileImage = image;
      notifyListeners();
    }
  }

  String vericitionId = "";

  otpBottomSheet(context, bool isForgot) {
    return showModalBottomSheet(
        context: context,
        isDismissible: false,
        isScrollControlled: true,
        builder: (BuildContext context) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20),
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("Awesome", style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 5),
                    RichText(
                        text: TextSpan(children: [
                      TextSpan(
                          text: AppLocalizations.of(context)?.translate("We have sent the OTP to") ??
                              "We have sent the OTP to",
                          style: Theme.of(context).textTheme.bodyMedium),
                      TextSpan(text: " +$ccode ${mobileNumber.text}", style: Theme.of(context).textTheme.bodyMedium),
                    ])),
                    const SizedBox(height: 10),
                    OTPTextField(
                      length: 6,
                      width: MediaQuery.of(context).size.width,
                      fieldWidth: 45,
                      keyboardType: TextInputType.number,
                      outlineBorderRadius: 8,
                      style: Theme.of(context).textTheme.headlineSmall!,
                      textFieldAlignment: MainAxisAlignment.spaceAround,
                      fieldStyle: FieldStyle.box,
                      otpFieldStyle: OtpFieldStyle(
                          borderColor: Theme.of(context).dividerTheme.color!,
                          errorBorderColor: Theme.of(context).dividerTheme.color!,
                          focusBorderColor: LColors.teal,
                          enabledBorderColor: Theme.of(context).dividerTheme.color!,
                          disabledBorderColor: Theme.of(context).dividerTheme.color!,
                          backgroundColor: Theme.of(context).cardColor),
                      onChanged: (value) {
                        otp = value;
                        print(";;;($otp)");
                        notifyListeners();
                      },
                    ),
                    const SizedBox(height: 20),
                    MainButton(
                      title: AppLocalizations.of(context)?.translate("Continue") ?? "Continue",
                      onTap: () async {
                        try {
                          PhoneAuthCredential credential =
                              PhoneAuthProvider.credential(verificationId: vericitionId, smsCode: otp);
                          await FirebaseAuth.instance.signInWithCredential(credential).then((value) {
                            if (value.user != null) {
                              if (isForgot) {
                                Navigator.pop(context);
                                newPassWord(context, mobileNumber.text, ccode);
                              } else {
                                updatestepsCount(2);
                                Navigator.pop(context);
                              }
                            }
                          });
                        } catch (e) {
                          print("Error for OTP-- ${e.toString()}");
                          SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate("OTP Invalid") ?? "OTP Invalid");
                        }
                      },
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }

  TextEditingController pass = TextEditingController();
  TextEditingController newPass = TextEditingController();

  newPassWord(context, mobileNumber, ccode) {
    return showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.translate("Password") ?? "Password",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(
                  height: 5,
                ),
                TextFieldPro(
                    controller: pass,
                    hintText: AppLocalizations.of(context)?.translate("Password") ?? "Password",
                    textalingn: TextAlign.start),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)?.translate("Confirm Password") ?? "Confirm Password",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(
                  height: 5,
                ),
                TextFieldPro(
                  controller: newPass,
                  hintText: AppLocalizations.of(context)?.translate("Confirm") ?? "Confirm",
                  textalingn: TextAlign.start,
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    Expanded(
                        child: MainButton(
                      title: AppLocalizations.of(context)?.translate("Submit") ?? "Submit",
                      onTap: () {
                        if (pass.text == newPass.text) {
                          final passwordError = ValidationUtils.validatePassword(newPass.text);
                          if (passwordError != null) {
                            SnackbarHelper.showError(context, passwordError);
                            return;
                          }
                          BlocProvider.of<OnbordingCubit>(context).forgotPassApi(
                              context: context, ccode: ccode, mobile: mobileNumber, password: newPass.text);
                        } else {
                          SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate("Password Not Match") ??
                                  "Password Not Match");
                        }
                      },
                    )),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  removeImages(int index) {
    images.removeAt(index);
    notifyListeners();
  }

  searchLanguage(s) {
    searchForLanguage = [];
    for (int i = 0; i < languageModel!.languagelist!.length; i++) {
      if (languageModel!.languagelist![i].title.toString().toLowerCase().contains(s.toLowerCase())) {
        final ids = languageModel!.languagelist!.map<String>((e) => e.id!).toSet();

        languageModel!.languagelist!.retainWhere((x) {
          return ids.remove(x.id);
        });

        searchForLanguage.add(i);
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  searchHobie(s) {
    searchForHobie = [];
    for (int i = 0; i < getInterestModel!.interestlist!.length; i++) {
      if (getInterestModel!.interestlist![i].title.toString().toLowerCase().contains(s.toLowerCase())) {
        final ids = getInterestModel!.interestlist!.map<String>((e) => e.id!).toSet();

        getInterestModel!.interestlist!.retainWhere((x) {
          return ids.remove(x.id);
        });

        searchForHobie.add(i);
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  searchReligion(s) {
    searchForReligion = [];
    for (int i = 0; i < religionModel!.religionlist!.length; i++) {
      if (religionModel!.religionlist![i].title.toString().toLowerCase().contains(s.toLowerCase())) {
        final ids = religionModel!.religionlist!.map<String>((e) => e.id!).toSet();

        religionModel!.religionlist!.retainWhere((x) {
          return ids.remove(x.id);
        });

        searchForReligion.add(i);
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  String maleFemaleOther(int value) {
    switch (value) {
      case 0:
        return "MALE";
      case 1:
        return "FEMALE";
      case 2:
        return "OTHER";
      default:
        return "";
    }
  }

  String maleFemaleBoth(int value) {
    switch (value) {
      case 0:
        return "MALE";
      case 1:
        return "FEMALE";
      case 2:
        return "BOTH";
      default:
        return "";
    }
  }

  addlanguage(value) {
    selectedLanguage.add(value);
    notifyListeners();
  }

  removelanguage(value) {
    selectedLanguage.remove(value);
    notifyListeners();
  }

  void setProfessionalRole(String value) {
    selectedProfessionalRole = value;
    notifyListeners();
  }

  void toggleIndustry(String value) {
    if (selectedIndustries.contains(value)) {
      selectedIndustries.remove(value);
    } else {
      selectedIndustries.add(value);
    }
    notifyListeners();
  }

  void setExperienceLevel(String value) {
    selectedExperienceLevel = value;
    notifyListeners();
  }

  void setCompanyType(String value) {
    selectedCompanyType = value;
    notifyListeners();
  }

  /// Keep a custom "Other" industry in sync with `selectedIndustries`
  void updateOtherIndustry(String value) {
    final text = value.trim();

    // Remove previously stored custom industry value, if any
    if (otherIndustryValue != null && selectedIndustries.contains(otherIndustryValue!)) {
      selectedIndustries.remove(otherIndustryValue!);
    }

    // Update current custom value
    otherIndustryValue = text.isEmpty ? null : text;

    // Add new custom industry if not empty
    if (otherIndustryValue != null && !selectedIndustries.contains(otherIndustryValue!)) {
      selectedIndustries.add(otherIndustryValue!);
    }

    notifyListeners();
  }

  addLookingFor(String value) {
    if (!selectedLookingFor.contains(value)) {
      selectedLookingFor.add(value);
      notifyListeners();
    }
  }

  removeLookingFor(String value) {
    selectedLookingFor.remove(value);
    notifyListeners();
  }

  addSkill(String value) {
    if (!selectedSkills.contains(value) && selectedSkills.length < 5) {
      selectedSkills.add(value.trim());
      notifyListeners();
    }
  }

  removeSkill(String value) {
    selectedSkills.remove(value);
    notifyListeners();
  }

  addInHobi(index) {
    selectHobi.add(index);
    notifyListeners();
  }

  removeHobi(index) {
    selectHobi.remove(index);
    notifyListeners();
  }

  updatekm(double value) {
    kmCounter = value;
    notifyListeners();
  }

  setreligionModel(ReligionModel value) {
    religionModel = value;
    notifyListeners();
  }

  setlanguageModel(LanguageModel value) {
    languageModel = value;
    notifyListeners();
  }

  setRelationGoalModel(RelationGoalModel value) {
    relationGoalData = value;
    notifyListeners();
  }

  setInterestModel(InterestModel value) {
    getInterestModel = value;
    notifyListeners();
  }

  updaterelationGoal(int value) {
    relationGoal = value;
    notifyListeners();
  }

  updatereligion(int value) {
    selectReligion = value;
    notifyListeners();
  }

  updatestepsCount(int value) {
    stepsCount = value;
    notifyListeners();
  }

  updateMaleFemale1(int value) {
    select1 = value;
    notifyListeners();
  }

  updateMaleFemale(int value) {
    select = value;
    notifyListeners();
  }

  updateNameFiled({required TextEditingController controller, value}) {
    if (controller.text != value) {
      controller.text = value;
    }
    notifyListeners();
  }

  updateVeriable(value2) {
    notifyListeners();
    return value2;
  }

  setDataInFildes(User userdata) {
    name.text = userdata.displayName ?? "";
    // phone.text = userdata.phoneNumber ?? "";
    mobileNumber.text = userdata.phoneNumber ?? "";
    if (userdata.email!.isNotEmpty) {
      isEmailEdite = true;
    } else {
      isEmailEdite = false;
    }
    notifyListeners();
  }

  double? lat;
  double? long;

  getCurrentLatAndLong(context) async {
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      showLocationPermissionDialog(context);
      return;
    }
    try {
      var currentLocation = await locateUser();
      lat = currentLocation.latitude;
      long = currentLocation.longitude;
      notifyListeners();
      nextPage(context);
    } catch (e) {
      showLocationPermissionDialog(context);
    }
  }

  Future<void> showLocationPermissionDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context)?.translate("Location Permission Required") ?? "Location Permission Required",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          AppLocalizations.of(context)?.translate(
            "This app requires location permission to show you professionals nearby. Please enable it in system settings."
          ) ?? "This app requires location permission to show you professionals nearby. Please enable it in system settings.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              AppLocalizations.of(context)?.translate("Cancel") ?? "Cancel",
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await Geolocator.openAppSettings();
            },
            child: Text(
              AppLocalizations.of(context)?.translate("Open Settings") ?? "Open Settings",
              style: TextStyle(color: LColors.teal, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  nextPage(context) {
    Future.delayed(const Duration(seconds: 1), () {
      Preferences.fetchUserDetails().then((value) async {
        SharedPreferences preferences = await SharedPreferences.getInstance();
        bool onBording = preferences.getBool("Onbording") ?? true;
        SharedPreferences prefs = await SharedPreferences.getInstance();
        String? maintain = prefs.getString("maintainanceenabled");
        print("+++++ maintainance_Enabled +++++ :- ${maintain}");
        if (value != null && value.toString().isNotEmpty) {
          maintain == "Yes"
              ? Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ExtraAppScreen(),
                  ))
              : Navigator.pushNamedAndRemoveUntil(context, BottomBar.bottomBarRoute, (route) => false);
        } else {
          if (onBording) {
            // Navigator.pushNamedAndRemoveUntil(context, OnBoardingScreen.onBoardingScreenRoute, (route) => false);
          } else {
            // maintain == "Yes"
            //     ? Navigator.push(
            //         context,
            //         MaterialPageRoute(
            //           builder: (context) => const ExtraAppScreen(),
            //         ))
            //     : Navigator.pushNamedAndRemoveUntil(context, AuthScreen.authScreenRoute, (route) => false);
          }

          // await GoogleSignIn().signOut();
          // await FacebookAuth.instance.logOut();
        }
      });
    });
  }

  Future<Position> locateUser() async {
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ONBOARDING PERSISTENCE METHODS
  // ─────────────────────────────────────────────────────────────────────────

  /// Save current step progress
  Future<void> saveStepProgress(int step) async {
    await OnboardingPersistenceService.saveCurrentStep(step);
    stepsCount = step;
    notifyListeners();
  }

  /// Save step data (form values, selections) - locally and to backend
  Future<void> saveStepFormData(int step, {BuildContext? context}) async {
    Map<String, dynamic> data = {};
    
    switch (step) {
      case 0: // Create Account
        data = {
          'name': name.text,
          'mobile': mobileNumber.text,
          'email': emailController.text,
          'password': password.text,
          'referralCode': referelCode.text,
        };
        await OnboardingPersistenceService.saveMobileNumber(mobileNumber.text);
        break;
      case 2: // Profile Picture
        if (profileImage != null) {
          final bytes = await File(profileImage!.path).readAsBytes();
          await OnboardingPersistenceService.saveProfileImage(bytes);
        }
        data = {'hasProfileImage': profileImage != null};
        break;
      case 3: // Age
        data = {'birthdate': bdatePicker?.toIso8601String()};
        break;
      case 4: // Gender
        data = {'gender': select >= 0 ? manWoman[select] : null};
        break;
      case 5: // Location
        data = {
          'city': city,
          'state': state,
          'country': country,
          'locationName': locationNameController.text,
        };
        break;
      case 6: // Language
        data = {'languages': selectedLanguage};
        break;
      case 7: // Professional Profile
        data = {
          'professionalRole': selectedProfessionalRole,
          'industries': selectedIndustries,
          'experienceLevel': selectedExperienceLevel,
          'companyName': companyNameController.text,
          'companyType': selectedCompanyType,
          'skills': selectedSkills,
        };
        break;
      case 8: // Professional Bio
        data = {'profile_bio': bio.text};
        break;
      case 9: // Looking For
        data = {
          'lookingFor': selectedLookingFor,
          'relationGoal': relationGoal >= 0 ? relationGoal : null,
        };
        break;
      case 10: // Personal Bio
        data = {'personal_bio': personalBio.text};
        break;
    }
    
    // Save locally first (always works)
    await OnboardingPersistenceService.saveStepData(step, data);
    
    // Sync to backend if context provided (best effort - don't block)
    if (context != null && mobileNumber.text.isNotEmpty) {
      debugPrint('🔄 Syncing step $step to backend for mobile: ${mobileNumber.text}');
      try {
        final cubit = context.read<OnbordingCubit>();
        final success = await cubit.saveOnboardingProgressBackend(
          mobile: mobileNumber.text,
          step: step,
          data: data,
        );
        debugPrint('✅ Backend sync result: $success for step $step');
      } catch (e) {
        debugPrint('❌ Backend sync failed (non-critical): $e');
      }
    } else {
      debugPrint('⚠️ Skipping backend sync - context: ${context != null}, mobile: ${mobileNumber.text.isNotEmpty}');
    }
  }

  /// Restore all saved onboarding data
  Future<void> restoreOnboardingData() async {
    final step = await OnboardingPersistenceService.getCurrentStep();
    final allData = await OnboardingPersistenceService.getAllStepData();
    
    stepsCount = step;
    
    // Restore data for each step
    for (int i = 0; i <= step; i++) {
      final stepData = Map<String, dynamic>.from(allData['step_$i'] ?? {});
      
      switch (i) {
        case 0: // Create Account
          name.text = stepData['name'] ?? '';
          mobileNumber.text = stepData['mobile'] ?? '';
          emailController.text = stepData['email'] ?? '';
          password.text = stepData['password'] ?? '';
          confirmPassword.text = stepData['password'] ?? '';
          referelCode.text = stepData['referralCode'] ?? '';
          break;
        case 3: // Age
          if (stepData['birthdate'] != null) {
            bdatePicker = DateTime.parse(stepData['birthdate']);
          }
          break;
        case 4: // Gender
          if (stepData['gender'] != null) {
            select = manWoman.indexOf(stepData['gender']);
          }
          break;
        case 5: // Location
          city = stepData['city'] ?? '';
          state = stepData['state'] ?? '';
          country = stepData['country'] ?? '';
          locationNameController.text = stepData['locationName'] ?? '';
          break;
        case 6: // Language
          if (stepData['languages'] != null) {
            selectedLanguage = List.from(stepData['languages']);
          }
          break;
        case 7: // Professional Profile
          selectedProfessionalRole = stepData['professionalRole'];
          if (stepData['industries'] != null) {
            selectedIndustries = List<String>.from(stepData['industries']);
          }
          selectedExperienceLevel = stepData['experienceLevel'];
          companyNameController.text = stepData['companyName'] ?? '';
          selectedCompanyType = stepData['companyType'];
          if (stepData['skills'] != null) {
            selectedSkills = List<String>.from(stepData['skills']);
          }
          break;
        case 8: // Professional Bio
          bio.text = stepData['profile_bio'] ?? '';
          break;
        case 9: // Looking For
          if (stepData['lookingFor'] != null) {
            selectedLookingFor = List<String>.from(stepData['lookingFor']);
          }
          relationGoal = stepData['relationGoal'] ?? -1;
          break;
        case 10: // Personal Bio
          personalBio.text = stepData['personal_bio'] ?? '';
          break;
      }
    }
    
    // Restore profile image if exists
    final imageBytes = await OnboardingPersistenceService.getProfileImage();
    if (imageBytes != null) {
      // Create temporary file for restored image
      final tempDir = await Directory.systemTemp.createTemp('onboarding_');
      final tempFile = File('${tempDir.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await tempFile.writeAsBytes(imageBytes);
      profileImage = XFile(tempFile.path);
    }
    
    notifyListeners();
  }

  /// Clear all onboarding progress
  Future<void> clearOnboardingProgress() async {
    await OnboardingPersistenceService.clearAllData();
    
    // Reset all fields
    stepsCount = 0;
    name.clear();
    mobileNumber.clear();
    emailController.clear();
    password.clear();
    referelCode.clear();
    profileImage = null;
    bdatePicker = null;
    select = -1;
    city = '';
    state = '';
    country = '';
    locationNameController.clear();
    selectedLanguage = [];
    selectedProfessionalRole = null;
    selectedIndustries = [];
    selectedExperienceLevel = null;
    companyNameController.clear();
    selectedCompanyType = null;
    selectedSkills = [];
    selectedLookingFor = [];
    relationGoal = -1;
    personalBio.clear();
    
    notifyListeners();
  }

  /// Check if incomplete onboarding exists
  Future<bool> hasIncompleteOnboarding() async {
    return await OnboardingPersistenceService.hasIncompleteOnboarding();
  }

  /// Get saved mobile number from incomplete signup
  Future<String?> getIncompleteSignupMobile() async {
    return await OnboardingPersistenceService.getMobileNumber();
  }
}
