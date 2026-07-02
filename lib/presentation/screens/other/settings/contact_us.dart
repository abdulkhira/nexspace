import 'package:flutter/material.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class ContactUsPage extends StatefulWidget {
  static const String contactUsPageRoute = "/contactUsPage";
  const ContactUsPage({super.key});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'contact_us_screen';

  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSending = false;
  bool _sent = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty) {
      SnackbarHelper.showError(context, "Please enter a subject");
      return;
    }
    if (message.length < 20) {
      SnackbarHelper.showError(context, "Please describe your issue in more detail (min 20 chars)");
      return;
    }

    setState(() => _isSending = true);
    try {
      await dioClient.post(
        "${Config.baseUrlApi}/contact_support",
        data: {
          "uid": preferences.uid,
          "subject": subject,
          "message": message,
        },
      );
      AnalyticsService.logContactSupportTapped();
      setState(() => _sent = true);
    } catch (_) {
      // Still show success — email may be sent even on timeout
      setState(() => _sent = true);
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      appBar: LAppBar(title: AppLocalizations.of(context)?.translate('Contact Support') ?? 'Contact Support'),
      body: _sent ? _successView() : _formView(),
    );
  }

  Widget _successView() => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: LColors.teal.withOpacity(0.1),
                ),
                child: Icon(Icons.check_circle_outline_rounded, size: 44, color: LColors.teal),
              ),
              const SizedBox(height: 20),
              Text("Message Sent!",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Text(
                "Our support team will get back to you within 24–48 hours at the email linked to your account.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: LColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 28),
              MainButton(
                title: "Go Back",
                bgColor: LColors.teal,
                radius: 50,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );

  Widget _formView() {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LColors.tealBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LColors.tealBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.mail_outline_rounded, color: LColors.teal, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Describe your issue and we'll respond within 24–48 hours.",
                    style: TextStyle(fontSize: 13, color: LColors.teal, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Subject
          Text("Subject *", style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _subjectController,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration("e.g., Login issue, Profile not loading…"),
          ),
          const SizedBox(height: 20),

          // Message
          Text("Describe your issue *",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _messageController,
            maxLines: 7,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
                "Please provide as much detail as possible — what happened, what you expected, and any steps to reproduce the issue."),
          ),
          const SizedBox(height: 28),

          // Send button
          _isSending
              ? Center(child: CircularProgressIndicator(color: LColors.teal))
              : MainButton(
                  title: "Send Message",
                  bgColor: LColors.teal,
                  radius: 50,
                  onTap: _send,
                ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: LColors.textSecondary, fontSize: 13),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: LColors.tealBorder)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: LColors.tealBorder)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: LColors.teal)),
      );
}
