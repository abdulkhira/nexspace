// ignore_for_file: avoid_print

import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/cubit/home_states_old.dart';
import 'package:nexspace/modules/settings/cubit/premium_cubit.dart';
import 'package:nexspace/modules/settings/cubit/premium_state.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/screens/other/premium/premium_provider.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/skeleton_loader.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../Logic/paymentGateway/razorpayy.dart';
import '../../../../core/config.dart';
import '../../../../language/localization/app_localization.dart';
import '../../../../payment/common_webview.dart';

import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});
  static const String premiumScreenRoute = "/premiumScreen";

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'premium_hub_screen';

  @override
  void initState() {
    super.initState();
    _razorPayClass.initiateRazorPay(
        handlePaymentError: handlePaymentError,
        handleExternalWallet: handleExternalWallet,
        handlePaymentSuccess: handlePaymentSuccess);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final home = Provider.of<HomeProvider>(context, listen: false);
        BlocProvider.of<PremiumBloc>(context).loadPremiumData(home.uid);
      }
    });
  }

  late PremiumProvider premiumProvider;
  final RazorPayClass _razorPayClass = RazorPayClass();

  void handlePaymentSuccess(PaymentSuccessResponse response) {
    AnalyticsService.logSubscriptionPurchaseCompleted(
      premiumProvider.selectedPlan.toString(),
      price: premiumProvider.selectedPlanPrice.toDouble(),
    );
    BlocProvider.of<PremiumBloc>(context).planPurchase(
        planId: premiumProvider.selectedPlan.toString(),
        tranID: response.paymentId.toString(),
        pname: premiumProvider.selectedPaymentName,
        pMethodId: premiumProvider.selectedPayment.toString(),
        context: context);
  }

  void handlePaymentError(PaymentFailureResponse response) {
    SnackbarHelper.showError(context, "ERROR: ${response.code} - ${response.message!}");
  }

  void handleExternalWallet(ExternalWalletResponse response) {
    SnackbarHelper.showInfo(context, "External Wallet: ${response.walletName!}");
  }

  @override
  Widget build(BuildContext context) {
    premiumProvider = Provider.of<PremiumProvider>(context);
    return Scaffold(
      appBar: const LAppBar(title: 'Premium', showBack: true),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: BlocBuilder<PremiumBloc, PremiumState>(builder: (context, state) {
        if (state is PremiumComplete) {
          return BlocBuilder<HomePageCubit, HomePageStates>(builder: (context, state1) {
            if (state1 is HomeCompleteState) {
              return Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Expanded(
                        child: MainButton(
                      titleColor: state1.homeData.planId == premiumProvider.selectedPlan.toString()
                          ? LColors.tealDark
                          : Colors.white,
                      bgColor: state1.homeData.planId == premiumProvider.selectedPlan.toString()
                          ? LColors.tealBorder
                          : LColors.teal,
                      title:
                          "FROM ${Provider.of<HomeProvider>(context, listen: false).currency}${premiumProvider.selectedPlanPrice}",
                      onTap: state1.homeData.planId == premiumProvider.selectedPlan.toString()
                          ? null
                          : () {
                              if (premiumProvider.selectedPlan > 0) {
                                AnalyticsService.logSubscriptionPurchaseInitiated(
                                  premiumProvider.selectedPlan.toString(),
                                  price: premiumProvider.selectedPlanPrice.toDouble(),
                                );
                              }
                              if (premiumProvider.selectedPlanPrice > 0) {
                                if (premiumProvider.selectedPlan > 0) {
                                  state1.homeData.planId == premiumProvider.selectedPlan.toString()
                                      ? null
                                      : showModalBottomSheet(
                                          context: context,
                                          constraints:
                                              BoxConstraints(maxHeight: MediaQuery.of(context).size.height - 300),
                                          isScrollControlled: true,
                                          builder: (context) {
                                            return ClipRRect(
                                              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                              child: Scaffold(
                                                floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
                                                floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
                                                floatingActionButton: Padding(
                                                  padding: const EdgeInsets.all(12.0),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Expanded(
                                                          child: MainButton(
                                                        bgColor: LColors.teal,
                                                        title: AppLocalizations.of(context)?.translate("Continue") ??
                                                            "Continue",
                                                        onTap: () {
                                                          if (premiumProvider.selectedPayment == 1) {
                                                            _razorPayClass.openCheckout(
                                                              name: Provider.of<HomeProvider>(context, listen: false)
                                                                  .userlocalData
                                                                  .userLogin!
                                                                  .name
                                                                  .toString(),
                                                              number: Provider.of<HomeProvider>(context, listen: false)
                                                                  .userlocalData
                                                                  .userLogin!
                                                                  .mobile
                                                                  .toString(),
                                                              amount: premiumProvider.selectedPlanPrice.toString(),
                                                              key: premiumProvider.selectedPaymentattributes.toString(),
                                                            );
                                                          } else if (premiumProvider.selectedPayment == 6) {
                                                            // paystack
                                                            Future.value("").then((value) {
                                                                // Navigator.push(context, MaterialPageRoute(
                                                                //   builder: (context) =>
                                                                //       PayStack(
                                                                //         authorization_url: value,
                                                                //       ),)).then((otid) {
                                                                //   print("payment success");
                                                                //
                                                                //
                                                                //   if (isPayment == 1) {
                                                                //     BlocProvider.of<PremiumBloc>(context).planPurchase(planId: premiumProvider.selectedPlan.toString(), tranID: "$otid", pname: premiumProvider.selectedPaymentName, pMethodId: premiumProvider.selectedPayment.toString(), context: context);
                                                                //     SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate("Payment Successfully") ?? "Payment Successfully");
                                                                //   } else {
                                                                //     Navigator.pop(context);
                                                                //   }
                                                                //
                                                                // },);

                                                                Navigator.push(
                                                                    context,
                                                                    MaterialPageRoute(
                                                                      builder: (context) => PaymentWebVIew(
                                                                        initialUrl: "${value}",
                                                                        navigationDelegate: (request) async {
                                                                          final uri = Uri.parse(request.url);
                                                                          print("Navigating to URL: ${request.url}");
                                                                          print("Parsed URI: $uri");

                                                                          // Check the status parameter instead of Result
                                                                          final status = uri.queryParameters["status"];
                                                                          print("Hello Status:---- $status");

                                                                          if (status == null) {
                                                                            print("No status parameter found.");
                                                                          } else {
                                                                            print("Status parameter: $status");
                                                                            if (status == "success") {
                                                                              print("Purchase successful.");
                                                                              BlocProvider.of<PremiumBloc>(context)
                                                                                  .planPurchase(
                                                                                      planId: premiumProvider
                                                                                          .selectedPlan
                                                                                          .toString(),
                                                                                      tranID: "",
                                                                                      pname: premiumProvider
                                                                                          .selectedPaymentName,
                                                                                      pMethodId: premiumProvider
                                                                                          .selectedPayment
                                                                                          .toString(),
                                                                                      context: context);
                                                                              return NavigationDecision.prevent;
                                                                            } else {
                                                                              print(
                                                                                  "Purchase failed with status: $status.");
                                                                              Navigator.pop(context);
                                                                              SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                          ?.translate(status) ??
                                                                                      status);
                                                                              return NavigationDecision.prevent;
                                                                            }
                                                                          }
                                                                          return NavigationDecision.navigate;
                                                                        },
                                                                      ),
                                                                    ));
                                                              },
                                                            );
                                                          } else if (premiumProvider.selectedPayment == 7) {
                                                            // Navigator.push(context,
                                                            //     MaterialPageRoute(
                                                            //       builder: (context) =>
                                                            //           Flutterwave(
                                                            //             totalAmount: premiumProvider
                                                            //                 .selectedPlanPrice
                                                            //                 .toStringAsFixed(
                                                            //                 2),
                                                            //             email: Provider
                                                            //                 .of<
                                                            //                 HomeProvider>(
                                                            //                 context,
                                                            //                 listen: false)
                                                            //                 .userlocalData
                                                            //                 .userLogin!
                                                            //                 .email
                                                            //                 .toString(),
                                                            //           ),)).then((otid) {
                                                            //   if (otid != null) {
                                                            //     BlocProvider.of<PremiumBloc>(
                                                            //         context).planPurchase(
                                                            //         planId: premiumProvider
                                                            //             .selectedPlan
                                                            //             .toString(),
                                                            //         tranID: "$otid",
                                                            //         pname: premiumProvider
                                                            //             .selectedPaymentName,
                                                            //         pMethodId: premiumProvider
                                                            //             .selectedPayment
                                                            //             .toString(),
                                                            //         context: context);
                                                            //     SnackbarHelper.showError(context, AppLocalizations.of(
                                                            //             context)?.translate(
                                                            //             "Payment Successfully") ??
                                                            //             "Payment Successfully");
                                                            //   } else {
                                                            //     Navigator.pop(context);
                                                            //   }
                                                            // });

                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => PaymentWebVIew(
                                                                    initialUrl:
                                                                        "${Config.baseUrl}flutterwave/index.php?amt=${premiumProvider.selectedPlanPrice.toString()}&email=${Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.email}",
                                                                    navigationDelegate: (request) async {
                                                                      final uri = Uri.parse(request.url);
                                                                      print("Navigating to URL: ${request.url}");
                                                                      print("Parsed URI: $uri");

                                                                      // Check the status parameter instead of Result
                                                                      final status = uri.queryParameters["status"];
                                                                      final transactionn_id =
                                                                          uri.queryParameters["transaction_id"];
                                                                      print("Hello Status:---- $status");
                                                                      print("Hello Status:---- $transactionn_id");

                                                                      if (status == null) {
                                                                        print("No status parameter found.");
                                                                      } else {
                                                                        print("Status parameter: $status");
                                                                        if (status == "successful") {
                                                                          print("Purchase successful.");
                                                                          // await byCoinProvider.packagepurchaseApi(packageid: select, context: context, wall_amt: "0");
                                                                          // await byCoinProvider.coinreportApi(context);
                                                                          BlocProvider.of<PremiumBloc>(context)
                                                                              .planPurchase(
                                                                                  planId: premiumProvider.selectedPlan
                                                                                      .toString(),
                                                                                  tranID: "$transactionn_id",
                                                                                  pname: premiumProvider
                                                                                      .selectedPaymentName,
                                                                                  pMethodId: premiumProvider
                                                                                      .selectedPayment
                                                                                      .toString(),
                                                                                  context: context);
                                                                          return NavigationDecision.prevent;
                                                                        } else {
                                                                          print(
                                                                              "Purchase failed with status: $status.");
                                                                          Navigator.pop(context);
                                                                          SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                      ?.translate(status) ??
                                                                                  status);
                                                                          return NavigationDecision.prevent;
                                                                        }
                                                                      }
                                                                      return NavigationDecision.navigate;
                                                                    },
                                                                  ),
                                                                ));
                                                          } else if (premiumProvider.selectedPayment == 8) {
                                                            // Navigator.push(context,
                                                            //     MaterialPageRoute(
                                                            //       builder: (context) =>
                                                            //           PayTmPayment(
                                                            //               totalAmount: premiumProvider.selectedPlanPrice.toStringAsFixed(2),
                                                            //               uid: Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.email.toString()
                                                            //           ),)).then((otid) {
                                                            //   if (otid != null) {
                                                            //     BlocProvider.of<PremiumBloc>(
                                                            //         context).planPurchase(
                                                            //         planId: premiumProvider.selectedPlan.toString(),
                                                            //         tranID: "$otid",
                                                            //         pname: premiumProvider.selectedPaymentName,
                                                            //         pMethodId: premiumProvider.selectedPayment.toString(),
                                                            //         context: context);
                                                            //     SnackbarHelper.showError(context, AppLocalizations.of(
                                                            //             context)?.translate(
                                                            //             "Payment Successfully") ??
                                                            //             "Payment Successfully");
                                                            //   } else {
                                                            //     Navigator.pop(context);
                                                            //   }
                                                            // });

                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => PaymentWebVIew(
                                                                    initialUrl:
                                                                        "${Config.baseUrl}paytm/index.php?amt=${premiumProvider.selectedPlanPrice.toString()}&uid=${Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.email.toString()}",
                                                                    navigationDelegate: (request) async {
                                                                      final uri = Uri.parse(request.url);
                                                                      print("Navigating to URL: ${request.url}");
                                                                      print("Parsed URI: $uri");

                                                                      // Check the status parameter instead of Result
                                                                      final status = uri.queryParameters["status"];
                                                                      final transaction_idddd =
                                                                          uri.queryParameters["transaction_id"];
                                                                      print("Hello Status:---- $status");
                                                                      print("Hello Status:---- $transaction_idddd");

                                                                      if (status == null) {
                                                                        print("No status parameter found.");
                                                                      } else {
                                                                        print("Status parameter: $status");
                                                                        if (status == "successful") {
                                                                          print("Purchase successful.");
                                                                          BlocProvider.of<PremiumBloc>(context)
                                                                              .planPurchase(
                                                                                  planId: premiumProvider.selectedPlan
                                                                                      .toString(),
                                                                                  tranID: "$transaction_idddd",
                                                                                  pname: premiumProvider
                                                                                      .selectedPaymentName,
                                                                                  pMethodId: premiumProvider
                                                                                      .selectedPayment
                                                                                      .toString(),
                                                                                  context: context);
                                                                          return NavigationDecision.prevent;
                                                                        } else {
                                                                          print(
                                                                              "Purchase failed with status: $status.");
                                                                          Navigator.pop(context);
                                                                          SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                      ?.translate(status) ??
                                                                                  status);
                                                                          return NavigationDecision.prevent;
                                                                        }
                                                                      }
                                                                      return NavigationDecision.navigate;
                                                                    },
                                                                  ),
                                                                ));
                                                          } else if (premiumProvider.selectedPayment == 10) {
                                                            // Navigator.push(context,
                                                            //     MaterialPageRoute(
                                                            //       builder: (context) =>
                                                            //           SenangPay(
                                                            //               email: Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.email.toString(),
                                                            //               totalAmount: premiumProvider.selectedPlanPrice.toStringAsFixed(2),
                                                            //               name: Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.name.toString(),
                                                            //               phon: Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.mobile.toString()),)
                                                            // )
                                                            //     .then((otid) {
                                                            //   if (otid != null) {
                                                            //     BlocProvider.of<PremiumBloc>(
                                                            //         context).planPurchase(
                                                            //         planId: premiumProvider.selectedPlan.toString(),
                                                            //         tranID: "$otid",
                                                            //         pname: premiumProvider.selectedPaymentName,
                                                            //         pMethodId: premiumProvider.selectedPayment.toString(),
                                                            //         context: context);
                                                            //   } else {
                                                            //     Navigator.pop(context);
                                                            //   }
                                                            // });

                                                            final notificationId = UniqueKey().hashCode;

                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => PaymentWebVIew(
                                                                    initialUrl:
                                                                        "${Config.baseUrl}result.php?detail=Movers&amount=${premiumProvider.selectedPlanPrice.toString()}&order_id=$notificationId&name=${Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.name.toString()}&email=${Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.email.toString()}&phone=${Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.mobile.toString()}",
                                                                    navigationDelegate: (request) async {
                                                                      final uri = Uri.parse(request.url);
                                                                      print("Navigating to URL: ${request.url}");
                                                                      print("Parsed URI: $uri");

                                                                      // Check the status parameter instead of Result
                                                                      final status = uri.queryParameters["msg"];
                                                                      final transactionn_id =
                                                                          uri.queryParameters["transaction_id"];
                                                                      print("Hello Status:---- $status");
                                                                      print("Hello Status:---- $transactionn_id");

                                                                      if (status == null) {
                                                                        print("No status parameter found.");
                                                                      } else {
                                                                        print("Status parameter: $status");
                                                                        if (status == "Payment_was_successful") {
                                                                          print("Purchase successful.");
                                                                          BlocProvider.of<PremiumBloc>(context)
                                                                              .planPurchase(
                                                                                  planId: premiumProvider.selectedPlan
                                                                                      .toString(),
                                                                                  tranID: "$transactionn_id",
                                                                                  pname: premiumProvider
                                                                                      .selectedPaymentName,
                                                                                  pMethodId: premiumProvider
                                                                                      .selectedPayment
                                                                                      .toString(),
                                                                                  context: context);
                                                                          return NavigationDecision.prevent;
                                                                        } else {
                                                                          print(
                                                                              "Purchase failed with status: $status.");
                                                                          Navigator.pop(context);
                                                                          SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                      ?.translate(status) ??
                                                                                  status);
                                                                          return NavigationDecision.prevent;
                                                                        }
                                                                      }
                                                                      return NavigationDecision.navigate;
                                                                    },
                                                                  ),
                                                                ));
                                                          } else if (premiumProvider.selectedPayment == 12) {
                                                            // Navigator.push(context,
                                                            //     MaterialPageRoute(
                                                            //       builder: (context) => PayFast(
                                                            //         totalAmount: premiumProvider.selectedPlanPrice.toString(),
                                                            //       ),)).then((otid) {
                                                            //   if (otid != null) {
                                                            //   BlocProvider.of<PremiumBloc>(context).planPurchase(planId: premiumProvider.selectedPlan.toString(), tranID: "$otid", pname: premiumProvider.selectedPaymentName, pMethodId: premiumProvider.selectedPayment.toString(), context: context);
                                                            //   SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate("Payment Successfully") ?? "Payment Successfully");
                                                            //   } else {
                                                            //     Navigator.pop(context);
                                                            //   }
                                                            // });

                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => PaymentWebVIew(
                                                                    initialUrl:
                                                                        "${Config.baseUrl}Payfast/index.php?amt=${premiumProvider.selectedPlanPrice.toString()}",
                                                                    navigationDelegate: (request) async {
                                                                      final uri = Uri.parse(request.url);
                                                                      print("Navigating to URL: ${request.url}");
                                                                      print("Parsed URI: $uri");

                                                                      // Check the status parameter instead of Result
                                                                      final status = uri.queryParameters["status"];
                                                                      final payment_iddd =
                                                                          uri.queryParameters["payment_id"];
                                                                      print("Hello Status:---- $status");
                                                                      print("Hello Status:---- $payment_iddd");

                                                                      if (status == null) {
                                                                        print("No status parameter found.");
                                                                      } else {
                                                                        print("Status parameter: $status");
                                                                        if (status == "success") {
                                                                          print("Purchase successful.");
                                                                          BlocProvider.of<PremiumBloc>(context)
                                                                              .planPurchase(
                                                                                  planId: premiumProvider.selectedPlan
                                                                                      .toString(),
                                                                                  tranID: "$payment_iddd",
                                                                                  pname: premiumProvider
                                                                                      .selectedPaymentName,
                                                                                  pMethodId: premiumProvider
                                                                                      .selectedPayment
                                                                                      .toString(),
                                                                                  context: context);
                                                                          return NavigationDecision.prevent;
                                                                        } else {
                                                                          print(
                                                                              "Purchase failed with status: $status.");
                                                                          Navigator.pop(context);
                                                                          SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                      ?.translate(status) ??
                                                                                  status);
                                                                          return NavigationDecision.prevent;
                                                                        }
                                                                      }
                                                                      return NavigationDecision.navigate;
                                                                    },
                                                                  ),
                                                                ));
                                                          } else if (premiumProvider.selectedPayment == 13) {
                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => PaymentWebVIew(
                                                                    initialUrl:
                                                                        "${Config.baseUrl}Midtrans/index.php?name=${Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.name.toString()}&email=${Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.email.toString()}&phone=${Provider.of<HomeProvider>(context, listen: false).userlocalData.userLogin!.mobile.toString()}&amt=${premiumProvider.selectedPlanPrice.toString()}",
                                                                    navigationDelegate: (request) async {
                                                                      final uri = Uri.parse(request.url);
                                                                      print("Navigating to URL: ${request.url}");
                                                                      print("Parsed URI: $uri");

                                                                      // Check the status parameter instead of Result
                                                                      final status = uri.queryParameters["status_code"];
                                                                      final order_iddd =
                                                                          uri.queryParameters["order_id"];
                                                                      print("Hello Status:---- $status");
                                                                      print("Hello Status:---- $order_iddd");

                                                                      if (status == null) {
                                                                        print("No status parameter found.");
                                                                      } else {
                                                                        print("Status parameter: $status");
                                                                        if (status == "200") {
                                                                          print("Purchase successful.");
                                                                          BlocProvider.of<PremiumBloc>(context)
                                                                              .planPurchase(
                                                                                  planId: premiumProvider.selectedPlan
                                                                                      .toString(),
                                                                                  tranID: "$order_iddd",
                                                                                  pname: premiumProvider
                                                                                      .selectedPaymentName,
                                                                                  pMethodId: premiumProvider
                                                                                      .selectedPayment
                                                                                      .toString(),
                                                                                  context: context);
                                                                          return NavigationDecision.prevent;
                                                                        } else {
                                                                          print(
                                                                              "Purchase failed with status: $status.");
                                                                          Navigator.pop(context);
                                                                          SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                      ?.translate(status) ??
                                                                                  status);
                                                                          return NavigationDecision.prevent;
                                                                        }
                                                                      }
                                                                      return NavigationDecision.navigate;
                                                                    },
                                                                  ),
                                                                ));
                                                          } else if (premiumProvider.selectedPayment == 14) {
                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => PaymentWebVIew(
                                                                    initialUrl:
                                                                        "${Config.baseUrl}2checkout/index.php?amt=${premiumProvider.selectedPlanPrice.toString()}",
                                                                    navigationDelegate: (request) async {
                                                                      final uri = Uri.parse(request.url);
                                                                      print("Navigating to URL: ${request.url}");
                                                                      print("Parsed URI: $uri");

                                                                      // Check the status parameter instead of Result
                                                                      final status = uri.queryParameters["Result"];
                                                                      print("Hello Status:---- $status");

                                                                      if (status == null) {
                                                                        print("No status parameter found.");
                                                                      } else {
                                                                        print("Status parameter: $status");
                                                                        if (status == "success") {
                                                                          print("Purchase successful.");
                                                                          BlocProvider.of<PremiumBloc>(context)
                                                                              .planPurchase(
                                                                                  planId: premiumProvider.selectedPlan
                                                                                      .toString(),
                                                                                  tranID: "",
                                                                                  pname: premiumProvider
                                                                                      .selectedPaymentName,
                                                                                  pMethodId: premiumProvider
                                                                                      .selectedPayment
                                                                                      .toString(),
                                                                                  context: context);
                                                                          return NavigationDecision.prevent;
                                                                        } else {
                                                                          print(
                                                                              "Purchase failed with status: $status.");
                                                                          Navigator.pop(context);
                                                                          SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                      ?.translate(status) ??
                                                                                  status);
                                                                          return NavigationDecision.prevent;
                                                                        }
                                                                      }
                                                                      return NavigationDecision.navigate;
                                                                    },
                                                                  ),
                                                                ));
                                                          } else if (premiumProvider.selectedPayment == 15) {
                                                            // Navigator.push(context, MaterialPageRoute(
                                                            //   builder: (context) => PaymentWebVIew(
                                                            //     initialUrl: "${Config.baseUrl}Khalti/index.php?amt=${premiumProvider.selectedPlanPrice.toString()}",
                                                            //     navigationDelegate: (request) async {
                                                            //       final uri = Uri.parse(request.url);
                                                            //       print("Navigating to URL: ${request.url}");
                                                            //       print("Parsed URI: $uri");
                                                            //
                                                            //       // Check the status parameter instead of Result
                                                            //       final status = uri.queryParameters["Result"];
                                                            //       print("Hello Status:---- $status");
                                                            //
                                                            //       if (status == null) {
                                                            //         print("No status parameter found.");
                                                            //       } else {
                                                            //         print("Status parameter: $status");
                                                            //         if (status == "success") {
                                                            //           print("Purchase successful.");
                                                            //           BlocProvider.of<PremiumBloc>(context).planPurchase(planId: premiumProvider.selectedPlan.toString(), tranID: "", pname: premiumProvider.selectedPaymentName, pMethodId: premiumProvider.selectedPayment.toString(), context: context);
                                                            //           return NavigationDecision.prevent;
                                                            //         } else {
                                                            //           print("Purchase failed with status: $status.");
                                                            //           Navigator.pop(context);
                                                            //           SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate(status) ?? status);
                                                            //           return NavigationDecision.prevent;
                                                            //         }
                                                            //       }
                                                            //       return NavigationDecision.navigate;
                                                            //     },
                                                            //   ),
                                                            // ));

                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => PaymentWebVIew(
                                                                    initialUrl:
                                                                        "${Config.baseUrl}Khalti/index.php?amt=${premiumProvider.selectedPlanPrice.toString()}",
                                                                    navigationDelegate: (request) async {
                                                                      final uri = Uri.parse(request.url);
                                                                      print("Navigating to URL: ${request.url}");
                                                                      print("Parsed URI: $uri");

                                                                      // Check the status parameter instead of Result
                                                                      final status = uri.queryParameters["status"];
                                                                      final transactionn_id =
                                                                          uri.queryParameters["transaction_id"];
                                                                      print("Hello Status:---- $status");
                                                                      print("Hello Status:---- $transactionn_id");
                                                                      // https://gomeet.cscodetech.cloud/Khalti/return.php?pidx=CWKP6ifRqssmzjKVdY9iX8&transaction_id=DGobCnm38qS4z5oPMDdawW&tidx=DGobCnm38qS4z5oPMDdawW&amount=50000&total_amount=50000&mobile=98XXXXX005&status=Completed&purchase_order_id=Order01&purchase_order_name=test

                                                                      if (status == null) {
                                                                        print("No status parameter found.");
                                                                      } else {
                                                                        print("Status parameter: $status");
                                                                        if (status == "Completed") {
                                                                          print("Purchase successful.");
                                                                          BlocProvider.of<PremiumBloc>(context)
                                                                              .planPurchase(
                                                                                  planId: premiumProvider.selectedPlan
                                                                                      .toString(),
                                                                                  tranID: "$transactionn_id",
                                                                                  pname: premiumProvider
                                                                                      .selectedPaymentName,
                                                                                  pMethodId: premiumProvider
                                                                                      .selectedPayment
                                                                                      .toString(),
                                                                                  context: context);
                                                                          return NavigationDecision.prevent;
                                                                        } else {
                                                                          print(
                                                                              "Purchase failed with status: $status.");
                                                                          Navigator.pop(context);
                                                                          SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                      ?.translate(status) ??
                                                                                  status);
                                                                          return NavigationDecision.prevent;
                                                                        }
                                                                      }
                                                                      return NavigationDecision.navigate;
                                                                    },
                                                                  ),
                                                                ));
                                                          } else if (premiumProvider.selectedPayment == 16) {
                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => PaymentWebVIew(
                                                                    initialUrl:
                                                                        "${Config.baseUrl}merpago/index.php?amt=${premiumProvider.selectedPlanPrice.toString()}",
                                                                    navigationDelegate: (request) async {
                                                                      final uri = Uri.parse(request.url);
                                                                      print("Navigating to URL: ${request.url}");
                                                                      print("Parsed URI: $uri");

                                                                      // Check the status parameter instead of Result
                                                                      final status = uri.queryParameters["Result"];
                                                                      print("Hello Status:---- $status");

                                                                      if (status == null) {
                                                                        print("No status parameter found.");
                                                                      } else {
                                                                        print("Status parameter: $status");
                                                                        if (status == "success") {
                                                                          print("Purchase successful.");
                                                                          BlocProvider.of<PremiumBloc>(context)
                                                                              .planPurchase(
                                                                                  planId: premiumProvider.selectedPlan
                                                                                      .toString(),
                                                                                  tranID: "",
                                                                                  pname: premiumProvider
                                                                                      .selectedPaymentName,
                                                                                  pMethodId: premiumProvider
                                                                                      .selectedPayment
                                                                                      .toString(),
                                                                                  context: context);
                                                                          return NavigationDecision.prevent;
                                                                        } else {
                                                                          print(
                                                                              "Purchase failed with status: $status.");
                                                                          Navigator.pop(context);
                                                                          SnackbarHelper.showError(context, AppLocalizations.of(context)
                                                                                      ?.translate(status) ??
                                                                                  status);
                                                                          return NavigationDecision.prevent;
                                                                        }
                                                                      }
                                                                      return NavigationDecision.navigate;
                                                                    },
                                                                  ),
                                                                ));
                                                          } else {
                                                            Navigator.pop(context);
                                                            SnackbarHelper.showError(
                                                              context,
                                                              AppLocalizations.of(context)
                                                                      ?.translate("Not Valid") ??
                                                                  "Not Valid",
                                                            );
                                                          }
                                                        },
                                                      )),
                                                    ],
                                                  ),
                                                ),
                                                body: Consumer<PremiumProvider>(
                                                  builder: (BuildContext context, value, Widget? child) {
                                                    return ListView.separated(
                                                        clipBehavior: Clip.none,
                                                        padding: const EdgeInsets.only(
                                                            top: 10.0, bottom: 50, right: 10, left: 10),
                                                        shrinkWrap: true,
                                                        itemBuilder: (context, index) {
                                                          return InkWell(
                                                            onTap: () {
                                                              value.updateSelectPayment(
                                                                  int.parse(state.payment[index].id.toString()));
                                                              value.updateAttributes(
                                                                  state.payment[index].attributes.toString());
                                                              value.updatePaymentName(
                                                                  state.payment[index].title.toString());
                                                            },
                                                            child: Container(
                                                              padding: const EdgeInsets.all(12),
                                                              decoration: BoxDecoration(
                                                                  borderRadius: BorderRadius.circular(12),
                                                                  border: Border.all(
                                                                      color: value.selectedPayment ==
                                                                              int.parse(
                                                                                  state.payment[index].id.toString())
                                                                          ? LColors.teal
                                                                          : Theme.of(context).dividerTheme.color!)),
                                                              child: Row(
                                                                children: [
                                                                  Container(
                                                                      height: 60,
                                                                      width: 60,
                                                                      decoration: BoxDecoration(
                                                                          borderRadius: BorderRadius.circular(12),
                                                                          border: Border.all(
                                                                              color: Theme.of(context)
                                                                                  .dividerTheme
                                                                                  .color!)),
                                                                      child: CustomImageView(
                                                                          "${Config.baseUrl}${state.payment[index].img}")),
                                                                  const SizedBox(
                                                                    width: 10,
                                                                  ),
                                                                  Expanded(
                                                                    flex: 10,
                                                                    child: Column(
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        Text(state.payment[index].title.toString(),
                                                                            style: Theme.of(context)
                                                                                .textTheme
                                                                                .bodyMedium!),
                                                                        const SizedBox(
                                                                          height: 2,
                                                                        ),
                                                                        Text(state.payment[index].subtitle.toString(),
                                                                            style:
                                                                                Theme.of(context).textTheme.bodySmall!),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  const Spacer(flex: 1),
                                                                  Radio(
                                                                    activeColor: LColors.teal,
                                                                    value: value.selectedPayment ==
                                                                            int.parse(
                                                                                state.payment[index].id.toString())
                                                                        ? true
                                                                        : false,
                                                                    groupValue: true,
                                                                    onChanged: (value1) {
                                                                      value.updateSelectPayment(int.parse(
                                                                          state.payment[index].id.toString()));
                                                                      value.updateAttributes(
                                                                          state.payment[index].attributes.toString());
                                                                      value.updatePaymentName(
                                                                          state.payment[index].title.toString());
                                                                    },
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        separatorBuilder: (context, index) {
                                                          return const SizedBox(
                                                            height: 10,
                                                          );
                                                        },
                                                        itemCount: state.payment.length);
                                                  },
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                } else {
                                  SnackbarHelper.showError(context, AppLocalizations.of(context)?.translate("Select Plan") ?? "Select Plan");
                                }
                              } else {
                                print("planId:-${premiumProvider.selectedPlan.toString()}");
                                print("tranID:-0");
                                print("pname:-Free");
                                print("pMethodId:-11");
                                print("${premiumProvider.selectedPayment.toString()}");
                                print("${Provider.of<HomeProvider>(context, listen: false).uid}");

                                BlocProvider.of<PremiumBloc>(context).planPurchase(
                                    planId: premiumProvider.selectedPlan.toString(),
                                    tranID: "0",
                                    pname: "Free",
                                    pMethodId: "11",
                                    context: context);
                              }
                            },
                    )),
                  ],
                ),
              );
            } else {
              return const SizedBox();
            }
          });
        } else {
          return const SizedBox();
        }
      }),
      body: BlocConsumer<PremiumBloc, PremiumState>(listener: (context, state) {
        if (state is PremiumError) {
          SnackbarHelper.showError(context, state.error);
        }
      }, builder: (context, state) {
        if (state is PremiumLoading || state is PremiumInit) {
          return const PremiumPlanSkeleton();
        }
        if (state is PremiumError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    state.error,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final home = Provider.of<HomeProvider>(context, listen: false);
                    BlocProvider.of<PremiumBloc>(context).loadPremiumData(home.uid);
                  },
                  child: const Text("Retry"),
                ),
              ],
            ),
          );
        }
        if (state is PremiumComplete) {
          if (state.planData.isEmpty) {
            return Center(
              child: Text(
                "Plans coming soon",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            );
          }
          return BlocBuilder<HomePageCubit, HomePageStates>(
            builder: (context, state1) {
              if (state1 is HomeCompleteState) {
                return SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(
                        height: 10,
                      ),
                      ListView.separated(
                          physics: const NeverScrollableScrollPhysics(),
                          clipBehavior: Clip.none,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return state.planData[index].status == "1"
                                ? Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.topCenter,
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          if (int.parse(state1.homeData.planId.toString()) <=
                                              int.parse(state.planData[index].id.toString())) {
                                            premiumProvider.updateSelectPlan(int.parse(state.planData[index].id!));
                                            premiumProvider
                                                .updateSelectPlanPrice(int.parse(state.planData[index].amt!));
                                            AnalyticsService.logSubscriptionPlanSelected(
                                              state.planData[index].id!,
                                              price: double.tryParse(state.planData[index].amt!) ?? 0.0,
                                            );
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(20),
                                          margin: const EdgeInsets.symmetric(horizontal: 20),
                                          decoration: BoxDecoration(
                                              color: Theme.of(context).cardColor,
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(
                                                  color: premiumProvider.selectedPlan ==
                                                          int.parse(state.planData[index].id!)
                                                      ? LColors.teal
                                                      : Theme.of(context).dividerTheme.color!,
                                                  width: premiumProvider.selectedPlan ==
                                                          int.parse(state.planData[index].id!)
                                                      ? 3
                                                      : 2)),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              // Text(state.planData[index].description.toString(),style: Theme.of(context).textTheme.bodyMedium),
                                              Flexible(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: () {
                                                    final desc = state.planData[index].description.toString();
                                                    final features = desc
                                                        .split(RegExp(r'[\n,]+'))
                                                        .map((f) => f.trim())
                                                        .where((f) => f.isNotEmpty)
                                                        .toList();
                                                    
                                                    return features.map((feature) {
                                                      return Padding(
                                                        padding: const EdgeInsets.symmetric(vertical: 4),
                                                        child: Row(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            const Icon(
                                                              Icons.check_circle_outline_rounded,
                                                              color: LColors.teal,
                                                              size: 18,
                                                            ),
                                                            const SizedBox(width: 8),
                                                            Expanded(
                                                              child: Text(
                                                                feature,
                                                                style: Theme.of(context).textTheme.bodyMedium,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }).toList();
                                                  }(),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: -10,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: LColors.teal,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            "${state.planData[index].title} - ${state.planData[index].dayLimit} Days",
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(color: Colors.white),
                                          ),
                                        ),
                                      ),
                                      state1.homeData.planId == state.planData[index].id
                                          ? Positioned(
                                              top: -10,
                                              right: 40,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                decoration: BoxDecoration(
                                                    color: LColors.teal, borderRadius: BorderRadius.circular(20)),
                                                child: Text(
                                                  AppLocalizations.of(context)?.translate("Active") ?? "Active",
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall!
                                                      .copyWith(color: Colors.white, fontSize: 12),
                                                ),
                                              ),
                                            )
                                          : const SizedBox(),
                                    ],
                                  )
                                : const SizedBox();
                          },
                          separatorBuilder: (context, index) {
                            return const SizedBox(
                              height: 20,
                            );
                          },
                          itemCount: state.planData.length),
                    ],
                  ),
                );
              } else {
                return const SizedBox();
              }
            },
          );
        } else {
          return Center(child: CircularProgressIndicator(color: LColors.teal));
        }
      }),
    );
  }
}
