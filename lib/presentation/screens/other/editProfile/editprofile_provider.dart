import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/relationGoalModel.dart';
import 'package:nexspace/data/models/religionmodel.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

import 'package:image_picker/image_picker.dart';
import 'package:otp_text_field/otp_field.dart';
import 'package:otp_text_field/otp_field_style.dart';
import 'package:otp_text_field/style.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/modules/profile/cubit/edit_profile_cubit.dart';
import '../../../../data/models/getinterest_model.dart';
import '../../../../data/models/languagemodel.dart';
import '../../../../language/localization/app_localization.dart';
import '../../../widgets/main_button.dart';

class EditProfileProvider extends ChangeNotifier {
  final bio = TextEditingController();
  final personalBio = TextEditingController();
  final helpWith = TextEditingController(); // "People usually ask me for help with"
  final name = TextEditingController();
  final email = TextEditingController();
  final mobileNumber = TextEditingController();
  final password = TextEditingController();
  final hobieSearchContoller = TextEditingController();
  final languageSearchContoller = TextEditingController();
  final religionSearchContoller = TextEditingController();
  final heightcontrooler = TextEditingController();

  List<Interestlist>? interest;
  List<Languagelist>? language;
  List<Religionlist>? religion;
  List<Goallist>? relationShip;

  List searchForHobie = [];
  List searchForLanguage = [];
  List searchForReligion = [];
  List networkOldImage = [];
  List<XFile> newImage = [];

  int selectReligion = -1;
  int selectRelationShip = -1;

  List interestList = [];
  List languageList = [];

  DateTime? bdatePicker;

  updatebdate(DateTime date) {
    bdatePicker = date;
    notifyListeners();
  }

  int gender = -1;
  int searchPreference = -1;

  double radius = 10;
  updateRadius(double value) {
    radius = value;
    notifyListeners();
  }

  updateMaleFemale(int value) {
    gender = value;
    notifyListeners();
  }

  updateSearchPreference(int value) {
    searchPreference = value;
    notifyListeners();
  }

  updateVeriable(value2) {
    notifyListeners();
    return value2;
  }

  String ccode = "91";
  List manWoman = ["Man", "Woman", "Other"];
  List searchPref = ["Man", "Woman", "Both"];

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

  final ImagePicker picker = ImagePicker();

  valuInReligion(List<Religionlist> value) {
    religion = value;
    notifyListeners();
  }

  valuInIntrest(List<Interestlist> value) {
    interest = value;
    notifyListeners();
  }

  valuInrelationShip(List<Goallist> value) {
    relationShip = value;
    notifyListeners();
  }

  valuInLanguage(List<Languagelist> value) {
    language = value;
    notifyListeners();
  }

  searchLanguage(s) {
    searchForLanguage = [];
    for (int i = 0; i < language!.length; i++) {
      if (language![i].title.toString().toLowerCase().contains(s.toLowerCase())) {
        final ids = language!.map<String>((e) => e.id!).toSet();

        language!.retainWhere((x) {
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
    for (int i = 0; i < interest!.length; i++) {
      if (interest![i].title.toString().toLowerCase().contains(s.toLowerCase())) {
        final ids = interest!.map<String>((e) => e.id!).toSet();

        interest!.retainWhere((x) {
          return ids.remove(x.id);
        });

        searchForHobie.add(i);
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  bool obsText = true;
  updatebloginPass() {
    obsText = !obsText;
    notifyListeners();
  }

  String vericitionId = "";
  String otp = "";

  otpBottomSheet(context) {
    return showModalBottomSheet(
        context: context,
        isDismissible: false,
        isScrollControlled: true,
        builder: (BuildContext context) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20),
            child: Container(
              // height: 100,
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
                    Text(AppLocalizations.of(context)?.translate("Awesome") ?? "Awesome",
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 5),
                    Text(
                      "We have sent the OTP to +$ccode ${mobileNumber.text}",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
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
                          borderColor: Theme.of(context).indicatorColor,
                          errorBorderColor: Theme.of(context).indicatorColor,
                          focusBorderColor: LColors.teal,
                          enabledBorderColor: Theme.of(context).indicatorColor,
                          disabledBorderColor: Theme.of(context).indicatorColor,
                          backgroundColor: Theme.of(context).cardColor),
                      onChanged: (value) {
                        otp = value;
                        notifyListeners();
                      },
                    ),
                    const SizedBox(height: 20),
                    MainButton(
                      bgColor: LColors.teal,
                      title: AppLocalizations.of(context)?.translate("Continue") ?? "Continue",
                      onTap: () async {
                        try {
                          PhoneAuthCredential credential =
                              PhoneAuthProvider.credential(verificationId: vericitionId, smsCode: otp);

                          await FirebaseAuth.instance.signInWithCredential(credential).then((value) {
                            if (value.user != null) {
                              finalApiCall(context, true);
                            }
                          });
                        } catch (e) {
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

  searchReligion(s) {
    searchForReligion = [];
    for (int i = 0; i < religion!.length; i++) {
      if (religion![i].title.toString().toLowerCase().contains(s.toLowerCase())) {
        final ids = religion!.map<String>((e) => e.id!).toSet();

        religion!.retainWhere((x) {
          return ids.remove(x.id);
        });

        searchForReligion.add(i);

        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  updatereligion(int value) {
    selectReligion = value;
    notifyListeners();
  }

  updaterelationGoal(int value) {
    selectRelationShip = value;
    notifyListeners();
  }

  addInlanguage(value) {
    languageList.add(value);
    notifyListeners();
  }

  removeLanguage(value) {
    languageList.remove(value);
    notifyListeners();
  }

  addInHobi(value) {
    interestList.add(value);
    notifyListeners();
  }

  removeHobi(value) {
    interestList.remove(value);
    notifyListeners();
  }

  removeNetWorkImage(index) {
    networkOldImage.removeAt(index);
    notifyListeners();
  }

  removeNewImage(index) {
    newImage.removeAt(index);
    notifyListeners();
  }

  addNewImage(vale) {
    networkOldImage.clear();
    newImage.clear();
    newImage.add(vale);
    notifyListeners();
  }

  updateNameFiled({required TextEditingController controller, value}) {
    controller.text = value;
    notifyListeners();
  }

  updateCcode(String newCcode) {
    ccode = newCcode;
    notifyListeners();
  }

  Future dataTransfer(context) async {
    final userData = Provider.of<HomeProvider>(context, listen: false).userlocalData;
    final userLogin = userData.userLogin;
    if (userLogin == null) return;

    networkOldImage.clear();
    languageList.clear();
    interestList.clear();
    newImage.clear();
    
    name.text = userLogin.name ?? "";
    final profileBioStr = userLogin.bio ?? "";
    final parts = profileBioStr.split(" | ");
    bio.text = parts.isNotEmpty ? parts.first : "";
    helpWith.text = parts.length > 1 ? parts.sublist(1).join(" | ") : "";
    personalBio.text = userLogin.personalBio ?? "";
    email.text = userLogin.email ?? "";
    email.selection = TextSelection.fromPosition(TextPosition(offset: email.text.length));
    bdatePicker = userLogin.dob;
    
    if (userLogin.language != null) {
      languageList = List<String>.from(userLogin.language!);
    }
    
    if (userLogin.interest != null) {
      interestList = List<String>.from(userLogin.interest!);
    }
    
    selectReligion = int.tryParse(userLogin.religion ?? "") ?? -1;
    selectRelationShip = int.tryParse(userLogin.relationGoal ?? "") ?? -1;
    
    if (userLogin.profilePic != null && userLogin.profilePic!.isNotEmpty) {
      networkOldImage = userLogin.profilePic!.split("\$;");
    }
    
    gender = maleFemaleOtherIndex(userLogin.gender ?? "");
    searchPreference = maleFemaleBothIndex(userLogin.searchPreference ?? "");
    mobileNumber.text = userLogin.mobile ?? "";
    ccode = (userLogin.ccode ?? "").replaceAll("+", "");
    if (ccode.isEmpty) {
      ccode = "91";
    }
    password.text = userLogin.password ?? "";
    radius = double.tryParse(userLogin.radius ?? '10') ?? 10.0;
  }

  int maleFemaleBothIndex(String value) {
    switch (value) {
      case "MALE":
        return 0;
      case "FEMALE":
        return 1;
      case "BOTH":
        return 2;
      default:
        return 0;
    }
  }

  int maleFemaleOtherIndex(String value) {
    switch (value) {
      case "MALE":
        return 0;
      case "FEMALE":
        return 1;
      case "OTHER":
        return 2;
      default:
        return 0;
    }
  }

  Future finalApiCall(context, bool isOtp) async {
    BlocProvider.of<EditProfileCubit>(context).updateUserData(
        isOtp: isOtp,
        name: name.text,
        email: email.text,
        mobile: mobileNumber.text,
        ccode: ccode,
        password: password.text,
        bday: bdatePicker.toString().split(" ").first,
        searchPreference: maleFemaleBoth(searchPreference),
        rediusSearch: "$radius",
        gender: maleFemaleOther(gender),
        relationGoal: selectRelationShip.toString(),
        profileBio: bio.text + (helpWith.text.trim().isEmpty ? "" : " | ${helpWith.text.trim()}"),
        personalBio: personalBio.text.trim(),
        intrest: interestList.join(","),
        language: languageList.join(","),
        lat: Provider.of<HomeProvider>(context, listen: false).lat.toString(),
        long: Provider.of<HomeProvider>(context, listen: false).lng.toString(),
        religon: selectReligion.toString(),
        imlist: networkOldImage.isEmpty ? "0" : networkOldImage.join("\$;"),
        uid: Provider.of<HomeProvider>(context, listen: false).uid.toString(),
        images: newImage,
        height: heightcontrooler.text,
        context: context);
  }
}
