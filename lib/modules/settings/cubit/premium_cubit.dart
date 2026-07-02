import 'dart:async';
import 'package:nexspace/modules/settings/cubit/premium_state.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/paymentmodel.dart';
import 'package:nexspace/data/models/premiummodel.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/bottombar.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/presentation/screens/other/premium/premium_provider.dart';

var skkey;

class PremiumBloc extends Cubit<PremiumState> {
  PremiumBloc() : super(PremiumInit());

  final DioClient _api = DioClient();

  Future<PremiumModel> planDataApi(context) async {
    Map data = {"uid": Provider.of<HomeProvider>(context, listen: false).uid};
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.plan}", data: data);
      PremiumModel premiumModel = PremiumModel.fromJson(response.data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          return premiumModel;
        } else {
          emit(PremiumError(response.data["ResponseMsg"]));
          return premiumModel;
        }
      } else {
        emit(PremiumError(response.data["ResponseMsg"]));
        return premiumModel;
      }
    } catch (e) {
      emit(PremiumError(e.toString()));
      rethrow;
    }
  }

  Future<PaymentModel> paymentGateway(context) async {
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.paymentGateway}");
      PaymentModel premiumModel = PaymentModel.fromJson(response.data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          return premiumModel;
        } else {
          emit(PremiumError(response.data["ResponseMsg"]));
          return premiumModel;
        }
      } else {
        emit(PremiumError(response.data["ResponseMsg"]));
        return premiumModel;
      }
    } catch (e) {
      emit(PremiumError(e.toString()));
      rethrow;
    }
  }

  Future planPurchase({
    required String planId,
    required String tranID,
    required String pname,
    required String pMethodId,
    required context,
  }) async {
    Map data = {
      "plan_id": planId,
      "transaction_id": tranID,
      "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      "pname": pname,
      "p_method_id": pMethodId,
    };
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.planPurchase}", data: data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          double price = 0.0;
          try {
            price = Provider.of<PremiumProvider>(context, listen: false).selectedPlanPrice.toDouble();
          } catch (_) {}
          AnalyticsService.logSubscriptionPurchaseCompleted(planId, price: price);

          Provider.of<HomeProvider>(context, listen: false).setSelectPage(0);
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
          Navigator.pushNamedAndRemoveUntil(context, BottomBar.bottomBarRoute, (route) => true);
        } else {
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
          Navigator.pop(context);
        }
      }
    } catch (e) {
      emit(PremiumError(e.toString()));
    }
  }

  completeApi(List<PlanDatum> planData, List<Paymentdatum> paymet) {
    emit(PremiumComplete(planData, paymet));
  }

  Future<void> loadPremiumData(String uid) async {
    emit(PremiumLoading());
    try {
      final results = await Future.wait([
        _api.post("${Config.baseUrlApi}${Config.plan}", data: {"uid": uid}),
        _api.post("${Config.baseUrlApi}${Config.paymentGateway}"),
      ]).timeout(const Duration(seconds: 10));

      final planRes = results[0];
      final paymentRes = results[1];

      if (planRes.statusCode == 200 && paymentRes.statusCode == 200) {
        if (planRes.data["Result"] == true && paymentRes.data["Result"] == true) {
          final PremiumModel planModel = PremiumModel.fromJson(planRes.data);
          final PaymentModel paymentModel = PaymentModel.fromJson(paymentRes.data);

          emit(PremiumComplete(
            planModel.planData ?? [],
            paymentModel.paymentdata ?? [],
          ));
        } else {
          final String errorMsg = planRes.data["Result"] == false
              ? planRes.data["ResponseMsg"]?.toString() ?? "Failed to load plans"
              : paymentRes.data["ResponseMsg"]?.toString() ?? "Failed to load gateways";
          emit(PremiumError(errorMsg));
        }
      } else {
        emit(PremiumError("Server error loading subscription plans"));
      }
    } catch (e) {
      String errorMsg = e.toString();
      if (e is TimeoutException) {
        errorMsg = "Connection timeout. Please check your internet connection.";
      } else if (e.toString().contains("SocketException")) {
        errorMsg = "No internet connection. Please check your network.";
      }
      emit(PremiumError(errorMsg));
    }
  }
}
