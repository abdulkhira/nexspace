import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_state.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/core/push_notification_function.dart';
import 'package:nexspace/data/localdatabase.dart';
import 'package:nexspace/data/models/getinterest_model.dart';
import 'package:nexspace/data/models/languagemodel.dart';
import 'package:nexspace/data/models/relationGoalModel.dart';
import 'package:nexspace/data/models/religionmodel.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/extra_otp_code/msg_api_model.dart';
import 'package:nexspace/extra_otp_code/sms_type_api_model.dart';
import 'package:nexspace/extra_otp_code/twilyo_api_model.dart';
import 'package:nexspace/core/referral_service.dart';
import 'package:nexspace/core/network/deep_link_service.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/Splash_Bording/auth_screen.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';

class OnbordingCubit extends Cubit<OnbordingState> {
  OnbordingCubit() : super(InitState());

  final DioClient _api = DioClient();

  sendOtpFunction({required String number, context, required bool isForgot}) async {
    emit(LoadingState());
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: number,
        verificationCompleted: (PhoneAuthCredential credential) {},
        verificationFailed: (FirebaseAuthException e) {
          emit(ErrorState(e.toString()));
        },
        codeSent: (String verificationId, int? resendToken) {
          Provider.of<OnBordingProvider>(context, listen: false).vericitionId = verificationId;
          emit(otpComplete());
          Provider.of<OnBordingProvider>(context, listen: false).otpBottomSheet(context, isForgot);
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      emit(ErrorState(e.toString()));
    }
  }

  Future mobileCheckApi(context, {required String number, required String ccode}) async {
    try {
      Map body = {"mobile": number, "ccode": "+$ccode"};
      Response response = await _api.post("${Config.baseUrlApi}${Config.mobileCheck}", data: body);
      if (context is BuildContext && !context.mounted) return response.data["Result"];
      if (response.data["Result"] == false) {
        SnackbarHelper.showError(context, response.data["ResponseMsg"]);
      }
      return response.data["Result"];
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  Future<bool> checkAccountExists(context, {required String number, required String ccode}) async {
    try {
      final dio = Dio();
      final body = {"mobile": number, "ccode": "+$ccode"};
      final response = await dio.post("${Config.baseUrlApi}${Config.mobileCheck}", data: body);
      if (response.statusCode == 200 && response.data != null) {
        return response.data["Result"] == false || response.data["Result"] == "false";
      }
      return false;
    } on DioException catch (e) {
      if (e.response != null && e.response!.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map;
        if (data["Result"] == false || data["Result"] == "false") {
          return true; // Account exists!
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<RelationGoalModel> relationGoalListApi() async {
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.relationGoalList}");
      if (response.statusCode == 200) return RelationGoalModel.fromJson(response.data);
      emit(ErrorState(response.statusMessage.toString()));
      return RelationGoalModel.fromJson(response.data);
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  Future<InterestModel> getInterestApi() async {
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.getInterestList}");
      if (response.statusCode == 200) return InterestModel.fromJson(response.data);
      emit(ErrorState(response.statusMessage.toString()));
      return InterestModel.fromJson(response.data);
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  Future<LanguageModel> languagelistApi() async {
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.languagelist}");
      if (response.statusCode == 200) return LanguageModel.fromJson(response.data);
      emit(ErrorState(response.statusMessage.toString()));
      return LanguageModel.fromJson(response.data);
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  Future<ReligionModel> religionApi() async {
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.religionlist}");
      if (response.statusCode == 200) return ReligionModel.fromJson(response.data);
      emit(ErrorState(response.statusMessage.toString()));
      return ReligionModel.fromJson(response.data);
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  Future<UserModel> registerUserApi({
    required String name, required String email, required String mobile,
    required String ccode, required String bday, required String searchPreference,
    required String rediusSearch, required String relationGoal, required String profileBio,
    required String personalBio,
    required String intrest, required String language, required String password,
    required String refCode, required String gender, required String lat,
    required String long, required String religon, required List images,
    required String city, required String lookingFor, required String skills,
    required String helpTopics, required String currentRole, required String industry,
    required String experienceYears, required String companyType, required String companyName,
    required String instagramUrl, required String facebookUrl, required String linkedinUrl,
    required context,
  }) async {
    emit(LoadingState());
    try {
      if (preferences.fcmToken == "") {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          preferences.fcmToken = token;
        }
      }
      
      // Handle profile image upload with error handling
      MultipartFile? profilePic;
      if (images.isNotEmpty && images[0] != null) {
        try {
          debugPrint('📸 Processing profile image: ${images[0].path}');
          final file = File(images[0].path);
          if (await file.exists()) {
            profilePic = await MultipartFile.fromFile(images[0].path, filename: images[0].path.split('/').last);
            debugPrint('✅ Profile image ready for upload');
          } else {
            debugPrint('⚠️ Profile image file does not exist: ${images[0].path}');
          }
        } catch (e) {
          debugPrint('❌ Error processing profile image: $e');
        }
      }
      
      FormData formData = FormData.fromMap({
        'name': name, 'email': email, 'mobile': mobile, 'ccode': ccode,
        'birth_date': bday, 'search_preference': searchPreference, 'radius_search': rediusSearch,
        'relation_goal': relationGoal, 'profile_bio': profileBio, 'personal_bio': personalBio, 'interest': intrest,
        'language': language, 'password': password, 'refercode': refCode, 'gender': gender,
        'lats': lat, 'longs': long, 'religion': religon, 'size': images.length, 'city': city,
        'looking_for': lookingFor, 'skills': skills, 'help_topics': helpTopics,
        'current_role': currentRole, 'industry': industry, 'experience_years': experienceYears,
        'company_type': companyType, 'company_name': companyName, 'instagram_url': instagramUrl,
        'facebook_url': facebookUrl, 'linkedin_url': linkedinUrl, 'device_token': preferences.fcmToken,
        'profile_pic': profilePic,
      });
      Response response = await _api.post("${Config.baseUrlApi}${Config.regiseruser}", data: formData);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          emit(CompletSteps());
          final newUid = response.data["UserLogin"]["id"].toString();
          preferences.uid = newUid;
          if (response.data["deep_link_base_url"] != null) {
            preferences.deepLinkBaseUrl = response.data["deep_link_base_url"].toString();
          }
          Preferences.saveUserDetails(response.data);
          
          // Mark onboarding as complete on backend
          await _markOnboardingComplete(newUid);
          
          // Convert any pending QR referral attribution
          ReferralService().convertReferral(newUid);
          DeepLinkService().convertPendingReferralAndRedirect();
          initPlatformState().then((value) {
            Provider.of<OnBordingProvider>(context, listen: false).getCurrentLatAndLong(context);
          });
          OneSignal.User.addTagWithKey("user_id", response.data["UserLogin"]["id"]);
          return UserModel.fromJson(response.data);
        } else {
          emit(ErrorState(response.data["ResponseMsg"]));
          return UserModel.fromJson(response.data);
        }
      } else {
        emit(ErrorState(response.data["ResponseMsg"]));
        return UserModel.fromJson(response.data);
      }
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  Future loginWithEmailPass({required String email, required String password, required context}) async {
    emit(LoadingState());
    try {
      if (preferences.fcmToken == "") {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          preferences.fcmToken = token;
        }
      }
      Map data = {"email": email, "password": password, "device_token": preferences.fcmToken};
      Response response = await _api.post("${Config.baseUrlApi}${Config.userLogin}", data: data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          emit(CompletSteps());
          preferences.uid = response.data["UserLogin"]["id"].toString();
          if (response.data["deep_link_base_url"] != null) {
            preferences.deepLinkBaseUrl = response.data["deep_link_base_url"].toString();
          }
          Preferences.saveUserDetails(response.data);
          OneSignal.User.addTagWithKey("user_id", response.data["UserLogin"]["id"]);
          initPlatformState();
          DeepLinkService().convertPendingReferralAndRedirect();
        } else {
          emit(ErrorState(response.data["ResponseMsg"]));
        }
      } else {
        emit(ErrorState(response.data["ResponseMsg"]));
      }
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  Future loginWithOtp({required String ccode, required String mobile, required String otp, required context, String type = 'login'}) async {
    emit(LoadingState());
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        preferences.fcmToken = token;
      }
      Map data = {'ccode': ccode, "mobile": mobile, "otp": otp, "device_token": preferences.fcmToken, "type": type};
      Response response = await _api.post("${Config.baseUrlApi}${Config.loginWithOtp}", data: data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          // Check if user has incomplete onboarding
          if (response.data["incomplete_onboarding"] == true) {
            // Save user details but emit incomplete state
            preferences.uid = response.data["UserLogin"]["id"].toString();
            if (response.data["deep_link_base_url"] != null) {
              preferences.deepLinkBaseUrl = response.data["deep_link_base_url"].toString();
            }
            Preferences.saveUserDetails(response.data);
            emit(IncompleteOnboardingState(
              currentStep: response.data["onboarding_step"] ?? 0,
              userData: response.data["UserLogin"],
            ));
          } else {
            // Treat null/missing onboarding_completed as true (pre-existing registered users)
            final bool isOnboardingDone = response.data["onboarding_completed"] != false;
            preferences.uid = response.data["UserLogin"]["id"].toString();
            if (response.data["deep_link_base_url"] != null) {
              preferences.deepLinkBaseUrl = response.data["deep_link_base_url"].toString();
            }
            Preferences.saveUserDetails(response.data);
            OneSignal.User.addTagWithKey("user_id", response.data["UserLogin"]["id"]);
            initPlatformState();
            DeepLinkService().convertPendingReferralAndRedirect();
            emit(CompletSteps(onboardingCompleted: isOnboardingDone));
          }
        } else {
          emit(ErrorState(response.data["ResponseMsg"]));
        }
      } else {
        emit(ErrorState(response.data["ResponseMsg"]));
      }
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  Future forgotPassApi({required String mobile, required String password, required String ccode, required context}) async {
    try {
      Map data = {"mobile": mobile, "password": password, "ccode": "+$ccode"};
      Response response = await _api.post("${Config.baseUrlApi}${Config.forgetPassword}", data: data);
      if (context is BuildContext && !context.mounted) return;
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          Navigator.pushNamedAndRemoveUntil(context, AuthScreen.authScreenRoute, (route) => false);
          emit(ErrorState(response.data["ResponseMsg"]));
        } else {
          Navigator.pop(context);
          Navigator.pop(context);
          emit(ErrorState(response.data["ResponseMsg"]));
        }
      } else {
        emit(ErrorState(response.data["ResponseMsg"]));
      }
    } catch (e) {
      emit(ErrorState(e.toString()));
      rethrow;
    }
  }

  SmaTypeApiModel? smaTypeApiModel;

  Future smstypeapi(context) async {
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.smstypeapi}");
      var data1;
      if (response.data is String) {
        data1 = jsonDecode(response.data);
      } else {
        data1 = response.data;
      }
      if (context is BuildContext && !context.mounted) return data1;
      if (response.statusCode == 200) {
        if (data1["Result"] == true) {
          smaTypeApiModel = smaTypeApiModelFromJson(jsonEncode(data1));
          return data1;
        } else {
          SnackbarHelper.showError(context, "${data1["ResponseMsg"]}");
        }
      } else {
        SnackbarHelper.showError(context, "${data1["ResponseMsg"]}");
      }
    } catch (e) {
      if (context is BuildContext && context.mounted) {
        SnackbarHelper.showError(context, "Error: $e");
      }
      rethrow;
    }
  }

  Future generateOtp(context, {required String ccode, required String mobile, required String type}) async {
    Map data = {'ccode': ccode, 'mobile': mobile, 'type': type};
    try {
      var response = await _api.post("${Config.baseUrlApi}${Config.generateOtp}", data: data);
      if (response.statusCode == 200) {
        if (context is BuildContext && !context.mounted) return response.data["Result"] == true;
        if (response.data["otp"] != null) {
          SnackbarHelper.showInfo(context, "OTP: ${response.data["otp"]}");
        } else if (response.data["Result"] == true) {
          SnackbarHelper.showSuccess(context, response.data["ResponseMsg"].toString());
        } else {
          final errorMsg = response.data["ResponseMsg"].toString();
          if (errorMsg.contains("Account does not exist") || errorMsg.toLowerCase().contains("sign up")) {
            SnackbarHelper.showError(
              context,
              errorMsg,
              action: SnackBarAction(
                label: 'Sign Up',
                textColor: Colors.white,
                onPressed: () {
                  Navigator.pushNamed(context, "/creatSteps");
                },
              ),
            );
          } else {
            SnackbarHelper.showError(context, errorMsg);
          }
        }
      }
      return response.data["Result"] == true;
    } catch (e) {
      if (context is BuildContext && context.mounted) {
        SnackbarHelper.showError(context, e.toString());
      }
    }
    return false;
  }

  Future verifyOtp(context, {required String ccode, required String mobile, required String otp, String type = 'signup'}) async {
    Map data = {'ccode': ccode, 'mobile': mobile, 'otp': otp, 'type': type};
    try {
      var response = await _api.post("${Config.baseUrlApi}${Config.verifyOtp}", data: data);
      if (context is BuildContext && !context.mounted) return response.data["Result"] == true;
      if (response.data["Result"] == true) {
        SnackbarHelper.showSuccess(context, response.data["ResponseMsg"].toString());
      } else {
        SnackbarHelper.showError(context, response.data["ResponseMsg"].toString());
      }
      return response.data["Result"] == true;
    } catch (e) {
      if (context is BuildContext && context.mounted) {
        SnackbarHelper.showError(context, e.toString());
      }
    }
    return false;
  }

  late MsgApiModel msgApiModel;

  Future msgotpapi({required String mobile, required context}) async {
    Map data = {'mobile': mobile};
    try {
      var response = await _api.post("${Config.baseUrlApi}${Config.msgotpapi}", data: data);
      if (response.statusCode == 200) msgApiModel = MsgApiModel.fromJson(response.data);
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  late TwilioApiModel twilioApiModel;

  Future twilyootp({required String mobile, required context}) async {
    Map data = {'mobile': mobile};
    try {
      var response = await _api.post("${Config.baseUrlApi}${Config.twilyootpapi}", data: data);
      if (response.statusCode == 200) twilioApiModel = TwilioApiModel.fromJson(response.data);
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ONBOARDING BACKEND SYNC METHODS
  // ─────────────────────────────────────────────────────────────────────────

  /// Mark onboarding as complete on backend
  Future<void> _markOnboardingComplete(String userId) async {
    try {
      await _api.post(
        "${Config.baseUrlApi}${Config.onboardingMarkComplete}",
        data: {'user_id': userId},
      );
    } catch (e) {
      debugPrint('Failed to mark onboarding complete: $e');
    }
  }

  /// Save onboarding progress to backend
  Future<bool> saveOnboardingProgressBackend({
    required String mobile,
    required int step,
    required Map<String, dynamic> data,
  }) async {
    debugPrint('📤 saveOnboardingProgressBackend called - mobile: $mobile, step: $step');
    debugPrint('📤 API URL: ${Config.baseUrlApi}${Config.onboardingSaveProgress}');
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.onboardingSaveProgress}",
        data: {
          'mobile': mobile,
          'step': step,
          'data': data,
        },
      );
      debugPrint('📥 API Response: ${response.data}');
      return response.data["Result"] == true;
    } catch (e) {
      debugPrint('❌ Failed to save onboarding progress: $e');
      return false;
    }
  }

  /// Get onboarding progress from backend
  Future<Map<String, dynamic>?> getOnboardingProgressBackend(String mobile) async {
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.onboardingGetProgress}",
        data: {'mobile': mobile},
      );
      if (response.data["Result"] == true) {
        return {
          'has_incomplete': response.data['has_incomplete'],
          'current_step': response.data['current_step'],
          'data': response.data['data'],
        };
      }
      return null;
    } catch (e) {
      debugPrint('Failed to get onboarding progress: $e');
      return null;
    }
  }

  /// Check onboarding status during login
  Future<Map<String, dynamic>> checkOnboardingStatus(String mobile) async {
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.onboardingCheckStatus}",
        data: {'mobile': mobile},
      );
      return {
        'exists': response.data['exists'] ?? false,
        'onboarding_completed': response.data['onboarding_completed'] ?? true,
        'current_step': response.data['current_step'] ?? 0,
        'status': response.data['status'] ?? 0,
      };
    } catch (e) {
      debugPrint('Failed to check onboarding status: $e');
      return {'exists': false, 'onboarding_completed': true, 'current_step': 0, 'status': 0};
    }
  }

  /// Clear onboarding progress on backend
  Future<bool> clearOnboardingProgressBackend(String mobile) async {
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.onboardingClearProgress}",
        data: {'mobile': mobile},
      );
      return response.data["Result"] == true;
    } catch (e) {
      debugPrint('Failed to clear onboarding progress: $e');
      return false;
    }
  }
}
