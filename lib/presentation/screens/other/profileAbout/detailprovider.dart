// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/detailsmodel.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import '../../../../core/config.dart';
import '../../../../data/models/profileblockapimodel.dart';
import '../../../../data/models/reportapimodel.dart';
import '../../../../language/localization/app_localization.dart';
import '../../BottomNavBar/bottombar.dart';
import '../../BottomNavBar/homeProvider/homeprovier.dart';

class DetailProvider extends ChangeNotifier {
  final DioClient _api = DioClient();
  bool isLoading = true;
  late DetailModel detailModel;
  late HomeProvider homeProvider;

  int slider = 0;
  updateSlider(int value) {
    slider = value;
    notifyListeners();
  }

  bool isMatch = false;
  String status = "0";
  updateIsMatch(bool value) {
    isMatch = value;
    notifyListeners();
  }

  Future detailApi(context, String proid) async {
    Map data = {
      "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      "profile_id": proid
    };
    try {
      var response =
          await _api.post("${Config.baseUrlApi}${Config.userInfo}", data: data);
      if (response.statusCode == 200) {
        var resData = response.data;
        if (resData is String) {
          resData = json.decode(resData);
        }
        detailModel = DetailModel.fromJson(resData);
        isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  // ProfileBlock api

  late Profileblockuser profileblockuser;

  Future profileblockApi(
      {required context, required String profileblock}) async {
    Map data = {
      "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      "profile_id": profileblock
    };

    try {
      var response = await _api
          .post("${Config.baseUrlApi}${Config.profileblock}", data: data);
      if (response.statusCode == 200) {
        var resData = response.data;
        if (resData is String) {
          resData = json.decode(resData);
        }
        if (resData["Result"] == true) {
          SnackbarHelper.showSuccess(context, resData["ResponseMsg"] ?? "User Blocked Successfully");
          notifyListeners();
        } else {
          SnackbarHelper.showError(context, resData["ResponseMsg"] ?? "Failed to block user");
        }
      } else {
        SnackbarHelper.showError(context, AppLocalizations.of(context)
                    ?.translate("Something went Wrong....!!!") ??
                "Something went Wrong....!!!");
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  // ProfileReport api

  late Reportapi reportapi;

  Future profilereportApi(
      {required context,
      required String reportid,
      required String comment}) async {
    Map data = {
      "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      "report_to": reportid,
      "reporter_id": reportid,
      "comment": comment,
    };

    try {
      var response =
          await _api.post("${Config.baseUrlApi}${Config.reportapi}", data: data);
      if (response.statusCode == 200) {
        var resData = response.data;
        if (resData is String) {
          resData = json.decode(resData);
        }
        if (resData["Result"] == true) {
          if (Navigator.of(context).mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const BottomBar()),
              (route) => false,
            );
          }
          SnackbarHelper.showSuccess(context, resData["ResponseMsg"] ?? "Report Submitted Successfully");
          notifyListeners();
        } else {
          SnackbarHelper.showError(context, resData["ResponseMsg"] ?? "Failed to submit report");
        }
      } else {
        SnackbarHelper.showError(context, AppLocalizations.of(context)
                    ?.translate("Something went Wrong....!!!") ??
                "Something went Wrong....!!!");
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }
}
