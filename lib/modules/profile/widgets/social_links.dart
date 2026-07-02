import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';
import 'package:url_launcher/url_launcher.dart';

class SocialLinkWidget extends StatelessWidget {
  final UserDataModel userLogin;
  final bool isCurrentUser;
  final VoidCallback? onTapEdit;

  const SocialLinkWidget({super.key, required this.userLogin, this.isCurrentUser = true, this.onTapEdit});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: LColors.tealBg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Social Links 🔗"),
              if (isCurrentUser) InkWell(onTap: onTapEdit, child: SvgPicture.asset("assets/icons/edit.svg"))
            ],
          ),
          SizBoxH(size: 0.012),
          if (isCurrentUser) ...[
            InkWell(
              onTap: () async {
                String url = userLogin.instagramUrl ?? "";
                if (!url.contains("http")) {
                  url = "https://$url";
                }
                if (url.isNotEmpty && await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url));
                }
              },
              child: Row(
                children: [
                  CustomImageView(
                    "assets/icons/instagram.svg",
                    height: 20,
                    width: 20,
                  ),
                  SizBoxW(size: 0.02),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: LColors.tealBorder),
                      ),
                      child: Text(
                        userLogin.instagramUrl ?? "Not Linked",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizBoxH(size: 0.012),
            InkWell(
              onTap: () async {
                String url = userLogin.facebookUrl ?? "";
                if (!url.contains("http")) {
                  url = "https://$url";
                }
                if (url.isNotEmpty && await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url));
                }
              },
              child: Row(
                children: [
                  CustomImageView(
                    "assets/icons/facebook.svg",
                    height: 20,
                    width: 20,
                  ),
                  SizBoxW(size: 0.02),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: LColors.tealBorder),
                      ),
                      child: Text(
                        userLogin.facebookUrl ?? "Not Linked",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizBoxH(size: 0.012),
            InkWell(
              onTap: () async {
                String url = userLogin.linkedinUrl ?? "";
                if (!url.contains("http")) {
                  url = "https://$url";
                }
                if (url.isNotEmpty && await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url));
                }
              },
              child: Row(
                children: [
                  CustomImageView(
                    "assets/icons/linkedin.svg",
                    height: 20,
                    width: 20,
                  ),
                  SizBoxW(size: 0.02),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: LColors.tealBorder),
                      ),
                      child: Text(
                        userLogin.linkedinUrl ?? "Not Linked",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Row(
              children: [
                CustomImageView(
                  "assets/icons/instagram.svg",
                  height: 20,
                  width: 20,
                ),
                SizBoxW(size: 0.02),
                CustomImageView(
                  "assets/icons/facebook.svg",
                  height: 20,
                  width: 20,
                ),
                SizBoxW(size: 0.02),
                CustomImageView(
                  "assets/icons/linkedin.svg",
                  height: 20,
                  width: 20,
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }
}

class EditSocialLinksSheet extends StatefulWidget {
  final String? linkedin;
  final String? instagram;
  final String? facebook;

  const EditSocialLinksSheet({
    super.key,
    this.linkedin,
    this.instagram,
    this.facebook,
  });

  @override
  State<EditSocialLinksSheet> createState() => _EditSocialLinksSheetState();
}

class _EditSocialLinksSheetState extends State<EditSocialLinksSheet> {
  late TextEditingController linkedinController;
  late TextEditingController instagramController;
  late TextEditingController facebookController;

  @override
  void initState() {
    linkedinController = TextEditingController(text: widget.linkedin ?? "");
    instagramController = TextEditingController(text: widget.instagram ?? "");
    facebookController = TextEditingController(text: widget.facebook ?? "");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.9,
      builder: (_, controller) {
        return Padding(
          padding: EdgeInsets.only(
            // This adds padding equal to the keyboard height
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              controller: controller,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// drag handle
                  Center(
                    child: Container(
                      height: 4,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),

                  const SizBoxH(size: 0.02),

                  Text(
                    "Edit Social Links 🔗",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizBoxH(size: 0.02),

                  TextFieldPro(
                    controller: linkedinController,
                    hintText: "https://linkedin.com/in/yourname",
                    labelText: "LinkedIn",
                  ),

                  const SizBoxH(size: 0.018),

                  TextFieldPro(
                    controller: instagramController,
                    hintText: "https://instagram.com/yourhandle",
                    labelText: "Instagram",
                  ),

                  const SizBoxH(size: 0.018),

                  TextFieldPro(
                    controller: facebookController,
                    hintText: "https://facebook.com/yourprofile",
                    labelText: "Facebook",
                  ),

                  const SizBoxH(size: 0.03),

                  MainButton(
                    onTap: () {
                      Navigator.pop(context, {
                        "linkedin": linkedinController.text,
                        "instagram": instagramController.text,
                        "facebook": facebookController.text,
                      });
                    },
                    title: 'Update',
                    bgColor: LColors.teal,
                    radius: 80,
                  ),
                  const SizBoxH(size: 0.02),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
