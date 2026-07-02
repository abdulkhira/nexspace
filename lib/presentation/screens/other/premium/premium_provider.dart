import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/planmodel.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

class PremiumProvider extends ChangeNotifier {
  int selectedPlan = -1;
  int selectedPlanPrice = 0;
  int selectedPayment = -1;
  String selectedPaymentName = "";

  var selectedPaymentattributes;

  updatePaymentName(String value) {
    selectedPaymentName = value;
    notifyListeners();
  }

  updateAttributes(value) {
    selectedPaymentattributes = value;
    notifyListeners();
  }

  updateSelectPlan(int value) {
    selectedPlan = value;
    notifyListeners();
  }

  updateSelectPlanPrice(int value) {
    selectedPlanPrice = value;
    notifyListeners();
  }

  updateSelectPayment(int value) {
    selectedPayment = value;
    notifyListeners();
  }

  final DioClient _api = DioClient();
  late Planmodel planmodel;
  bool isLoding = true;

  planDataApi(context, uid) async {
    Map data = {"uid": uid};
    try {
      Response response =
          await _api.post("${Config.baseUrlApi}${Config.userInfo}", data: data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          planmodel = Planmodel.fromJson(response.data);
          isLoding = false;
          notifyListeners();
        }
      }
    } catch (e) {
      print(e);
    }
  }
}
