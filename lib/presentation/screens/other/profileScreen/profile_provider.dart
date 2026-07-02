import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/faqmodel.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/data/localdatabase.dart';
import 'package:nexspace/data/models/blocklistmodel.dart';
import 'package:nexspace/data/models/identi_verify_model.dart';
import 'package:nexspace/data/models/pageslist.dart';
import 'package:nexspace/data/models/profileimag.dart';
import 'package:nexspace/data/models/unblockapimodel.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/firebase/chatting_provider.dart';
import 'package:nexspace/presentation/screens/Splash_Bording/auth_screen.dart';

class ProfileProvider extends ChangeNotifier {
  PackageInfo? packageInfo;
  String? appName;
  String? packageName;

  UserModel userlocalData = UserModel();

  void loadUserProfile(context) {
    Preferences.fetchUserDetails().then((value) {
      userlocalData = userModelFromJson(value);
      notifyListeners();
    });

    _api
        .post(
          "${Config.baseUrlApi}${Config.userInfo}",
          data: {"uid": preferences.uid, "profile_id": preferences.uid},
        )
        .then((response) {
          if (response.statusCode == 200 && response.data["Result"] == true) {
            Preferences.saveUserDetails(response.data);
            Preferences.fetchUserDetails().then((value) {
              userlocalData = userModelFromJson(value);
              notifyListeners();
            });
          }
        })
        .catchError((e) {
          print("Error in loadUserProfile API update: $e");
        });
  }

  void getPackage() async {
    packageInfo = await PackageInfo.fromPlatform();

    appName = packageInfo!.appName;

    packageName = packageInfo!.packageName;

    notifyListeners();
  }

  bool isDartMode = false;

  changeMode() {
    isDartMode = !isDartMode;
    notifyListeners();
  }

  final DioClient _api = DioClient();
  FaqModel? faqModel;
  PrivacyPolicy? privacyPolicy;

  Future faqApi(context) async {
    Map data = {"uid": Provider.of<HomeProvider>(context, listen: false).uid};
    try {
      var response = await _api.post(
        "${Config.baseUrlApi}${Config.faq}",
        data: data,
      );
      if (response.statusCode == 200) {
        faqModel = FaqModel.fromJson(response.data);
        notifyListeners();
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  bool isLoading = false;
  Future pageListApi(context) async {
    try {
      var response = await _api.post("${Config.baseUrlApi}${Config.pageList}");
      if (response.statusCode == 200) {
        privacyPolicy = PrivacyPolicy.fromJson(response.data);
        isLoading = true;
        notifyListeners();
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  Future deleteAccountApi(context) async {
    Map data = {"uid": Provider.of<HomeProvider>(context, listen: false).uid};

    try {
      var response = await _api.post(
        "${Config.baseUrlApi}${Config.accDelete}",
        data: data,
      );
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          Provider.of<ChattingProvider>(
            context,
            listen: false,
          ).disconnectStreamUser();
          AnalyticsService.logAccountDeleted();
          AnalyticsService.clearUser();
          Navigator.pushNamedAndRemoveUntil(
            context,
            AuthScreen.authScreenRoute,
            (route) => false,
          );
          Provider.of<HomeProvider>(context, listen: false).setSelectPage(0);
          Preferences.clear();
        } else {
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
        }
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  Future deleteButtomSheet(context) {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          height: 225,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context)?.translate("Delete Account") ??
                    "Delete Account",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Divider(color: Theme.of(context).dividerTheme.color!),
              ),
              const SizedBox(height: 10),
              Text(
                AppLocalizations.of(
                      context,
                    )?.translate("Are you sure you want to delete account?") ??
                    "Are you sure you want to delete account?",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        height: 60,
                        margin: const EdgeInsets.all(15),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(45),
                        ),
                        child: Text(
                          AppLocalizations.of(context)?.translate("Cancel") ??
                              "Cancel",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        deleteAccountApi(context);
                      },
                      child: Container(
                        height: 60,
                        margin: const EdgeInsets.all(15),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: LColors.teal,
                          borderRadius: BorderRadius.circular(45),
                        ),
                        child: Text(
                          AppLocalizations.of(
                                context,
                              )?.translate("Yes, Remove") ??
                              "Yes, Remove",
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium!.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // BlockList api

  late BlocklistApi blocklistApi;

  Future blocklistaApi(context) async {
    Map data = {
      "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      "lats": Provider.of<HomeProvider>(context, listen: false).lat,
      "longs": Provider.of<HomeProvider>(context, listen: false).lng,
    };

    try {
      var response = await _api.post(
        "${Config.baseUrlApi}${Config.blocklist}",
        data: data,
      );
      if (response.statusCode == 200) {
        blocklistApi = BlocklistApi.fromJson(response.data);
        isLoading = true;
        notifyListeners();
      } else {
        notifyListeners();
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  // profile pic api

  late Profilepickimage profilepickimage;

  Future profilepicApi({required context, required String img}) async {
    Map data = {
      "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      "img": img,
    };

    try {
      var response = await _api.post(
        "${Config.baseUrlApi}${Config.pro_pic}",
        data: data,
      );
      print(" + + + + + + + + : ---------  ${response.data}");
      if (response.statusCode == 200) {
        Profilepickimage.fromJson(response.data);
        if (response.data["Result"] == true) {
          AnalyticsService.logProfilePictureUpdated();
          Preferences.saveUserDetails(response.data);
          Provider.of<HomeProvider>(context, listen: false).localData(context);
          notifyListeners();
          SnackbarHelper.showSuccess(context, response.data["ResponseMsg"]);
        } else {
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
        }
      } else {
        SnackbarHelper.showError(context, "Something went Wrong....!!!");
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  // identidoc pic api

  late IdentiDoc identiDoc;

  Future identiverifyApi({required context, required String img}) async {
    Map data = {
      "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      "img": img,
    };

    try {
      var response = await _api.post(
        "${Config.baseUrlApi}${Config.identifyapi}",
        data: data,
      );
      print(" + + + + + + + + : ---------  ${response.data}");
      if (response.statusCode == 200) {
        IdentiDoc.fromJson(response.data);
        if (response.data["Result"] == true) {
          Preferences.saveUserDetails(response.data);
          Provider.of<HomeProvider>(context, listen: false).localData(context);
          notifyListeners();
          SnackbarHelper.showSuccess(context, response.data["ResponseMsg"]);
        } else {
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
        }
      } else {
        SnackbarHelper.showError(
          context,
          AppLocalizations.of(
                context,
              )?.translate("Something went Wrong....!!!") ??
              "Something went Wrong....!!!",
        );
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  // ProfileBlock api

  late UnBlockApi unBlockApi;

  Future unblockApi({required context, required String profileblock}) async {
    Map data = {
      "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      "profile_id": profileblock,
    };

    try {
      var response = await _api.post(
        "${Config.baseUrlApi}${Config.unblockapikey}",
        data: data,
      );
      print(" + + + + + + + + : ---------  ${response.data}");
      if (response.statusCode == 200) {
        UnBlockApi.fromJson(response.data);
        if (response.data["Result"] == true) {
          SnackbarHelper.showSuccess(context, response.data["ResponseMsg"]);
          notifyListeners();
        } else {
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
        }
      } else {
        SnackbarHelper.showError(
          context,
          AppLocalizations.of(
                context,
              )?.translate("Something went Wrong....!!!") ??
              "Something went Wrong....!!!",
        );
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }
}
