import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../../language/localization/app_localization.dart';
import '../../../widgets/main_button.dart';
import '../../../widgets/textfield.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class PaymentMethodsScreen extends StatefulWidget {
  static const String paymentMethodsScreenRoute = "/paymentMethodsScreen";

  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'payment_methods_screen';

  static final List<Map<String, String>> _paymentMethods = [
    {"name": "Paypal", "mask": "Paypal", "icon": "paypal"},
    {"name": "JCB", "mask": "****8877", "icon": "jcb"},
    {"name": "Stripe", "mask": "****8877", "icon": "stripe"},
    {"name": "Mastercard", "mask": "****8877", "icon": "mastercard"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(title: AppLocalizations.of(context)?.translate('Payment Methods') ?? 'Payment Methods'),
      bottomNavigationBar: SafeArea(
        child: Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: 10),
          child: MainButton(
            bgColor: LColors.teal,
            radius: 100,
            title: AppLocalizations.of(context)?.translate("+ Add New") ?? "+ Add New",
            onTap: () => Navigator.pushNamed(context, AddNewPaymentScreen.addNewPaymentRoute),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            ..._paymentMethods.map((pm) => _paymentRow(context, pm)),
          ],
        ),
      ),
    );
  }

  Widget _paymentRow(BuildContext context, Map<String, String> pm) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LColors.tealBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: LColors.tealBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                pm["name"]!.substring(0, 1).toUpperCase(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: LColors.teal,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pm["name"]!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: LColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (pm["mask"] != null && pm["mask"] != pm["name"])
                  Text(
                    pm["mask"]!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: LColors.textSecondary,
                          fontSize: 13,
                        ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              AppLocalizations.of(context)?.translate("Delete") ?? "Delete",
              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// Import for navigation - define route in same file to avoid circular dependency
class AddNewPaymentScreen extends StatefulWidget {
  static const String addNewPaymentRoute = "/addNewPaymentScreen";

  const AddNewPaymentScreen({super.key});

  @override
  State<AddNewPaymentScreen> createState() => _AddNewPaymentScreenState();
}

class _AddNewPaymentScreenState extends State<AddNewPaymentScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'add_payment_method_screen';

  final _cardNumberController = TextEditingController();
  final _holderNameController = TextEditingController();
  final _expDateController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _cardNumberController.dispose();
    _holderNameController.dispose();
    _expDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(title: AppLocalizations.of(context)?.translate('Add New Payment') ?? 'Add New Payment'),
      bottomNavigationBar: SafeArea(
        child:  Container(
          margin: EdgeInsets.symmetric(horizontal: 10),
          width: double.infinity,
          child: MainButton(
            radius: 100,
            bgColor: LColors.teal,
            title: AppLocalizations.of(context)?.translate("Save") ?? "Save",
            onTap: () {
              AnalyticsService.setUserProperty('payment_method_status', 'added');
              Navigator.pop(context);
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            TextFieldPro(
              controller: _cardNumberController,
              hintText: AppLocalizations.of(context)?.translate("Card number") ?? "Card number",
              labelText: "Card Number",
              inputType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFieldPro(
              controller: _holderNameController,
              hintText: AppLocalizations.of(context)?.translate("Holder name") ?? "Holder name",
              labelText: "Holder Name",
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFieldPro(
                    controller: _expDateController,
                    hintText: "--/--",
                    labelText: "Exp date",
                    inputType: TextInputType.datetime,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFieldPro(
                    controller: _cvvController,
                    hintText: "---",
                    labelText: "CVV",
                    inputType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
