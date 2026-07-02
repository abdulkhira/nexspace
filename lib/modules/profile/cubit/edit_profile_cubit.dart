import 'package:fluttertoast/fluttertoast.dart';
import 'package:nexspace/modules/profile/cubit/edit_profile_state_old.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/localdatabase.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/screens/other/editProfile/editprofile_provider.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/update_profile_model.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit() : super(EditInitState());
  final DioClient _api = DioClient();

  Future mobileCheckApi({required String number, required String ccode}) async {
    try {
      Map body = {"mobile": number, "ccode": "+$ccode"};
      Response response = await _api.post("${Config.baseUrlApi}${Config.mobileCheck}", data: body);
      if (response.data["Result"] == "false") {
        Fluttertoast.showToast(msg: response.data["ResponseMsg"]);
      }
      return response.data["Result"];
    } catch (e) {
      emit(EditErrorState(e.toString()));
      rethrow;
    }
  }

  sendOtpFunction({required String number, context}) async {
    emit(EditInnerLoadingState());
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: number,
        verificationCompleted: (PhoneAuthCredential credential) {},
        verificationFailed: (FirebaseAuthException e) {
          emit(EditErrorState(e.toString()));
        },
        codeSent: (String verificationId, int? resendToken) {
          Provider.of<EditProfileProvider>(context, listen: false).vericitionId = verificationId;
          Provider.of<EditProfileProvider>(context, listen: false).otpBottomSheet(context);
          emit(EditSuccess());
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      emit(EditErrorState(e.toString()));
    }
  }

  Future<UserModel> updateUserProfile({
    required UpdateProfileModel profile,
    required bool isOtp,
    required BuildContext context,
    List? oldImages,
  }) async {
    emit(EditInerLoadingState());
    try {
      Map<String, dynamic> map = profile.toJson();
      FormData formData = FormData.fromMap(map);

      if (profile.images != null && profile.images!.isNotEmpty) {
        formData.fields.add(MapEntry("size", profile.images!.length.toString()));
        if (profile.images!.length == 1 && (oldImages ?? []).isEmpty) {
          formData.files.add(MapEntry(
            "profile_pic",
            await MultipartFile.fromFile(profile.images!.first,
                filename: profile.images!.first.split('/').last),
          ));
        } else {
          for (int i = 0; i < profile.images!.length; i++) {
            formData.files.add(MapEntry(
              "otherpic$i",
              await MultipartFile.fromFile(profile.images![i],
                  filename: profile.images![i].split('/').last),
            ));
          }
        }
      }

      Response response = await dioClient.post("${Config.baseUrlApi}${Config.editProfile}", data: formData);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          emit(EditComplete());
          SnackbarHelper.showSuccess(context, response.data["ResponseMsg"]);
          await Preferences.saveUserDetails(response.data);
          Provider.of<HomeProvider>(context, listen: false).localData(context);
          Provider.of<EditProfileProvider>(context, listen: false).dataTransfer(context);
          return UserModel.fromJson(response.data);
        } else {
          emit(EditErrorState(response.data["ResponseMsg"] ?? "Failed to update profile"));
          return UserModel.fromJson(response.data);
        }
      } else {
        emit(EditErrorState(response.data["ResponseMsg"] ?? "Server Error"));
        return UserModel.fromJson(response.data);
      }
    } catch (e) {
      emit(EditErrorState(e.toString()));
      rethrow;
    }
  }

  Future<UserModel> updateUserData({
    required String name, required String email, required String mobile,
    required String ccode, required String bday, required String searchPreference,
    required String rediusSearch, required String relationGoal, required String profileBio,
    required String personalBio,
    required String intrest, required String language, required String password,
    required String gender, required String lat, required String long,
    required String religon, required String imlist, required String uid,
    required String height, required List images, required bool isOtp, context,
  }) async {
    emit(EditInerLoadingState());
    try {
      FormData formData = FormData.fromMap({
        'name': name, 'email': email, 'mobile': mobile, 'ccode': "+$ccode",
        'birth_date': bday, 'search_preference': searchPreference,
        'radius_search': rediusSearch, 'relation_goal': relationGoal,
        'profile_bio': profileBio, 'personal_bio': personalBio, 'interest': intrest, 'language': language,
        'password': password, 'gender': gender, 'lats': lat, 'longs': long,
        'imlist': imlist, 'uid': uid, 'religion': religon, 'size': images.length, 'height': height,
        for (int a = 0; a < images.length; a++)
          'otherpic$a': await MultipartFile.fromFile(images[a].path, filename: images[a].path.split('/').last),
      });
      Response response = await dioClient.post("${Config.baseUrlApi}${Config.editProfile}", data: formData);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          emit(EditComplete());
          await Preferences.saveUserDetails(response.data);
          Provider.of<HomeProvider>(context, listen: false).localData(context);
          Provider.of<EditProfileProvider>(context, listen: false).dataTransfer(context);
          SnackbarHelper.showSuccess(context, response.data["ResponseMsg"]);
          if (isOtp) Navigator.pop(context);
          Navigator.pop(context);
          return UserModel.fromJson(response.data);
        } else {
          emit(EditErrorState(response.data["ResponseMsg"]));
          return UserModel.fromJson(response.data);
        }
      } else {
        emit(EditErrorState(response.data["ResponseMsg"]));
        return UserModel.fromJson(response.data);
      }
    } catch (e) {
      emit(EditErrorState(e.toString()));
      rethrow;
    }
  }

  loadingState() => emit(EditLoadingState());
  compeltDataTransfer() => emit(EditDataTransfer());
}
