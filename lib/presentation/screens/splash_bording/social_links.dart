import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';

class SocialLinks extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;
  const SocialLinks({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  /// Returns true if [url] is empty or a valid http/https URL
  static bool _isValidUrlOrEmpty(String url) {
    if (url.trim().isEmpty) return true;
    final uri = Uri.tryParse(url.trim());
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
  }

  /// Validate all filled-in social links. Returns an error message or null.
  static String? validate(OnBordingProvider p) {
    if (!_isValidUrlOrEmpty(p.linkedinController.text)) {
      return "Please enter a valid LinkedIn URL (must start with https://)";
    }
    if (!_isValidUrlOrEmpty(p.instagramController.text)) {
      return "Please enter a valid Instagram URL (must start with https://)";
    }
    if (!_isValidUrlOrEmpty(p.facebookController.text)) {
      return "Please enter a valid Facebook URL (must start with https://)";
    }
    return null;
  }

  @override
  State<SocialLinks> createState() => _SocialLinksState();
}

class _SocialLinksState extends State<SocialLinks> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)
                      ?.translate("Add your social links 🔗") ??
                  "Add your social links 🔗",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizBoxH(size: 0.012),
            Text(
              AppLocalizations.of(context)?.translate(
                      "Optional — help others know you better across platforms.") ??
                  "Optional — help others know you better across platforms.",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizBoxH(size: 0.008),
            Text(
              "URLs must start with https://",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            const SizBoxH(size: 0.018),
            _UrlTextField(
              controller: widget.onBordingProvider.linkedinController,
              hintText: "https://linkedin.com/in/yourname",
              labelText: "LinkedIn",
            ),
            SizBoxH(size: 0.018),
            _UrlTextField(
              controller: widget.onBordingProvider.instagramController,
              hintText: "https://instagram.com/yourhandle",
              labelText: "Instagram",
            ),
            SizBoxH(size: 0.018),
            _UrlTextField(
              controller: widget.onBordingProvider.facebookController,
              hintText: "https://facebook.com/yourprofile",
              labelText: "Facebook",
            ),
          ],
        ),
      ),
    );
  }
}

/// A text field that shows an error when the URL is invalid
class _UrlTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String labelText;

  const _UrlTextField({
    required this.controller,
    required this.hintText,
    required this.labelText,
  });

  @override
  State<_UrlTextField> createState() => _UrlTextFieldState();
}

class _UrlTextFieldState extends State<_UrlTextField> {
  String? _error;

  void _validate(String value) {
    setState(() {
      if (value.isEmpty) {
        _error = null;
      } else {
        final uri = Uri.tryParse(value.trim());
        final valid = uri != null &&
            (uri.scheme == 'http' || uri.scheme == 'https') &&
            uri.host.isNotEmpty;
        _error = valid ? null : "Enter a valid URL (e.g. https://linkedin.com/in/you)";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextFieldPro(
      controller: widget.controller,
      hintText: widget.hintText,
      labelText: widget.labelText,
      inputType: TextInputType.url,
      textalingn: TextAlign.start,
      onChangee: _validate,
      errorText: _error,
    );
  }
}
