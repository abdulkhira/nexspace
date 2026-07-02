import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/cubit/home_states_old.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/screens/other/premium/premium.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:nexspace/core/app_design_system.dart';
import '../../../../language/localization/app_localization.dart';

import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class PlanDetils extends StatefulWidget {
  static const String planRoutes = "/planDetils";
  const PlanDetils({Key? key}) : super(key: key);

  @override
  State<PlanDetils> createState() => _PlanDetilsState();
}

class _PlanDetilsState extends State<PlanDetils> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'plan_details_screen';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: MainButton(
                  title: AppLocalizations.of(context)?.translate("Upgrade") ?? "Upgrade",
                  onTap: () {
                    Navigator.pushNamed(context, PremiumScreen.premiumScreenRoute);
                  },
                ),
              ),
            ],
          ),
        ),
        body: BlocBuilder<HomePageCubit, HomePageStates>(builder: (context, state) {
          if (state is HomeCompleteState) {
            return SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                        BackButton(onPressed: () => Navigator.of(context).pop()),
                      ]),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                          AppLocalizations.of(context)?.translate("You're Activated Membership!") ??
                              "You're Activated Membership!",
                          style: Theme.of(context).textTheme.headlineMedium,
                          textAlign: TextAlign.center),
                      const SizedBox(
                        height: 15,
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: LColors.teal, width: 3)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(state.homeData.plandata!.first.planDescription.toString(),
                                    style: Theme.of(context).textTheme.bodyMedium),
                              ],
                            ),
                          ),
                          Positioned(
                            top: -10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration:
                                  BoxDecoration(color: LColors.teal, borderRadius: BorderRadius.circular(20)),
                              child: Text(
                                state.homeData.plandata!.first.planTitle.toString(),
                                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(children: [
                        Text(AppLocalizations.of(context)?.translate("Payment method") ?? "Payment method",
                            style: Theme.of(context).textTheme.bodySmall),
                        const Spacer(),
                        Text(state.homeData.plandata!.first.pName.toString(),
                            style: Theme.of(context).textTheme.bodyMedium),
                      ]),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(children: [
                        Text(AppLocalizations.of(context)?.translate("transaction id") ?? "transaction id",
                            style: Theme.of(context).textTheme.bodySmall),
                        const Spacer(),
                        Text(state.homeData.plandata!.first.transId.toString(),
                            style: Theme.of(context).textTheme.bodyMedium),
                      ]),
                      Divider(
                        height: 20,
                        color: Theme.of(context).dividerTheme.color!,
                      ),
                      Row(children: [
                        Text(AppLocalizations.of(context)?.translate("Date of Purchase") ?? "Date of Purchase",
                            style: Theme.of(context).textTheme.bodySmall),
                        const Spacer(),
                        Text(state.homeData.plandata!.first.planStartDate.toString().split(' ').first,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ]),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(children: [
                        Text(AppLocalizations.of(context)?.translate("Date of Expiry") ?? "Date of Expiry",
                            style: Theme.of(context).textTheme.bodySmall),
                        const Spacer(),
                        Text(state.homeData.plandata!.first.planEndDate.toString().split(' ').first,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ]),
                      Divider(
                        height: 20,
                        color: Theme.of(context).dividerTheme.color!,
                      ),
                      Row(children: [
                        Text(AppLocalizations.of(context)?.translate("Membership Amount") ?? "Membership Amount",
                            style: Theme.of(context).textTheme.bodySmall),
                        const Spacer(),
                        Text(
                            "${Provider.of<HomeProvider>(context, listen: false).currency}${state.homeData.plandata!.first.amount.toString()}",
                            style: Theme.of(context).textTheme.bodyMedium),
                      ]),
                    ],
                  ),
                ),
              ),
            );
          } else {
            return Center(child: CircularProgressIndicator(color: LColors.teal));
          }
        }));
  }
}
