import 'dart:io';
import 'package:nexspace/modules/profile/cubit/edit_profile_cubit.dart';
import 'package:nexspace/modules/profile/cubit/edit_profile_state_old.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/presentation/screens/other/editProfile/editprofile_provider.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/update_profile_model.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/language/localization/app_localization.dart';

class EditProfile extends StatefulWidget {
  static const String editProfileRoute = "/editProfile";
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<EditProfileCubit>(context).loadingState();
    initeStatee();
  }

  initeStatee() async {
    editProvider = Provider.of<EditProfileProvider>(context, listen: false);
    editProvider.dataTransfer(context);

    // Run all dropdown-list API calls in parallel — much faster than chaining
    await Future.wait([
      // BlocProvider.of<OnbordingCubit>(context).religionApi().then((value) {
      //   editProvider.valuInReligion(value.religionlist!);
      // }),
      // BlocProvider.of<OnbordingCubit>(context)
      //     .relationGoalListApi()
      //     .then((value) {
      //   editProvider.valuInrelationShip(value.goallist!);
      // }),
      BlocProvider.of<OnbordingCubit>(context).languagelistApi().then((value) {
        editProvider.valuInLanguage(value.languagelist!);
      }),
      BlocProvider.of<OnbordingCubit>(context).getInterestApi().then((value) {
        editProvider.valuInIntrest(value.interestlist!);
      }),
    ]);

    BlocProvider.of<EditProfileCubit>(context).compeltDataTransfer();

    print("++++:--  ${editProvider.ccode}");
  }

  late OnbordingCubit onbordingCubit;
  int? otpvarable;

  late EditProfileProvider editProvider;
  @override
  Widget build(BuildContext context) {
    editProvider = Provider.of<EditProfileProvider>(context);
    onbordingCubit = Provider.of<OnbordingCubit>(context);
    return Scaffold(
      appBar: const LAppBar(title: 'Edit Profile'),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: MainButton(
            bgColor: LColors.teal,
            titleColor: Colors.white,
            title:
                AppLocalizations.of(context)?.translate("Update") ?? "Update",
            onTap: () async {
              final mobileStr = editProvider.mobileNumber.text.trim();
              if (mobileStr.isEmpty) {
                SnackbarHelper.showError(context, "Please enter your mobile number");
                return;
              }
              if (!RegExp(r'^\d+$').hasMatch(mobileStr)) {
                SnackbarHelper.showError(context, "Please enter a valid mobile number containing only digits");
                return;
              }
              if (mobileStr.length < 7 || mobileStr.length > 15) {
                SnackbarHelper.showError(context, "Mobile number must be between 7 and 15 digits");
                return;
              }

              await context.read<EditProfileCubit>().updateUserProfile(
                profile: UpdateProfileModel(
                  name: editProvider.name.text.trim(),
                  email: editProvider.email.text.trim(),
                  mobile: mobileStr,
                  ccode: "+${editProvider.ccode}",
                  profileBio: editProvider.bio.text.trim(),
                  personalBio: editProvider.personalBio.text.trim(),
                  images: editProvider.newImage.isEmpty
                      ? null
                      : editProvider.newImage.map((e) => e.path).toList(),
                ),
                context: context,
                isOtp: false,
                oldImages: editProvider.networkOldImage,
              );
              Navigator.pop(context);
            },
          ),
        ),
      ),
      body: BlocConsumer<EditProfileCubit, EditProfileState>(
        listener: (context, state) {
          if (state is EditErrorState) {
            SnackbarHelper.showError(context, state.error);
          }
        },
        builder: (context, state) {
          if (state is EditLoadingState) {
            return Center(
              child: CircularProgressIndicator(color: LColors.teal),
            );
          } else {
            return Stack(
              alignment: Alignment.center,
              children: [
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 12.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Header with Photo
                        Center(
                          child: Column(
                            children: [
                              const SizedBox(height: 8),
                              // Main Profile Photo
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Container(
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: LColors.teal.withOpacity(0.3),
                                        width: 3,
                                      ),
                                      image: _getProfileImage(),
                                    ),
                                  ),
                                  // Edit button on photo
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: InkWell(
                                      onTap: () async {
                                        final XFile? image = await editProvider
                                            .picker
                                            .pickImage(
                                              source: ImageSource.gallery,
                                            );
                                        if (image != null) {
                                          editProvider.addNewImage(image);
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: LColors.teal,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // User Name Display
                              Text(
                                editProvider.name.text.isNotEmpty
                                    ? editProvider.name.text
                                    : "Your Name",
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: LColors.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Tap camera to change",
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: LColors.textSecondary),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),

                        // Personal Information Section
                        // _buildSectionTitle(context, "Personal Information"),
                        // const SizedBox(height: 12),

                        // Name Field
                        _buildTextField(
                          context: context,
                          label:
                              AppLocalizations.of(
                                context,
                              )?.translate("Full Name") ??
                              "Full Name",
                          controller: editProvider.name,
                          hint: "Enter your name",
                          icon: Icons.person_outline,
                          enabled: false,
                        ),
                        const SizedBox(height: 16),

                        // Email Field
                        _buildTextField(
                          context: context,
                          label:
                              AppLocalizations.of(
                                context,
                              )?.translate("Email Address") ??
                              "Email Address",
                          controller: editProvider.email,
                          hint: "Enter your email",
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),

                        // Mobile Number Field
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(
                                    context,
                                  )?.translate("Mobile Number") ??
                                  "Mobile Number",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: LColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                // Country Code Selector
                                InkWell(
                                  onTap: () => _showCountryCodePicker(context),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: LColors.outline.withOpacity(0.5),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          "+${editProvider.ccode}",
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.arrow_drop_down,
                                          size: 20,
                                          color: LColors.textSecondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Mobile Input
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: LColors.outline.withOpacity(0.5),
                                      ),
                                    ),
                                    child: TextField(
                                      controller: editProvider.mobileNumber,
                                      keyboardType: TextInputType.phone,
                                      decoration: InputDecoration(
                                        hintText: "Enter mobile number",
                                        hintStyle: TextStyle(
                                          color: LColors.textSecondary
                                              .withOpacity(0.5),
                                        ),
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 16,
                                            ),
                                      ),
                                      onChanged: (value) {
                                        editProvider.updateNameFiled(
                                          controller: editProvider.mobileNumber,
                                          value: value,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        _buildTextField(
                          context: context,
                          label:
                              AppLocalizations.of(
                                context,
                              )?.translate("Professional Bio") ??
                              "Professional Bio",
                          controller: editProvider.bio,
                          hint:
                              "Describe your professional background, career goals, or expertise",
                          icon: Icons.work_outline,
                          maxLines: 4,
                          keyboardType: TextInputType.multiline,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          context: context,
                          label:
                              AppLocalizations.of(
                                context,
                              )?.translate("Personal Bio") ??
                              "Personal Bio",
                          controller: editProvider.personalBio,
                          hint:
                              "Share your hobbies, interests, personality, passions, lifestyle...",
                          icon: Icons.sentiment_satisfied_alt_outlined,
                          maxLines: 4,
                          keyboardType: TextInputType.multiline,
                        ),
                        const SizedBox(height: 32),
                        const SizBoxH(size: 0.02),
                        // Row(
                        //   children: [
                        //     Text(
                        //       AppLocalizations.of(context)
                        //               ?.translate("Height") ??
                        //           "Height",
                        //       style: Theme.of(context).textTheme.bodyLarge!,
                        //     ),
                        //     const SizedBox(
                        //       width: 10,
                        //     ),
                        //     Container(
                        //       height: 25,
                        //       width: 50,
                        //       decoration: BoxDecoration(
                        //           color: LColors.teal,
                        //           borderRadius: BorderRadius.circular(10)),
                        //       child: Center(
                        //           child: Text(
                        //         AppLocalizations.of(context)
                        //                 ?.translate("New") ??
                        //             "New",
                        //         style: TextStyle(
                        //             color: Colors.white, fontSize: 13),
                        //       )),
                        //     )
                        //   ],
                        // ),
                        // ListTile(
                        //     onTap: () {
                        //       showModalBottomSheet(
                        //           isScrollControlled: true,
                        //           backgroundColor: Theme.of(context)
                        //               .scaffoldBackgroundColor,
                        //           context: context,
                        //           builder: (c) {
                        //             editProvider =
                        //                 Provider.of<EditProfileProvider>(
                        //                     context,
                        //                     listen: false);
                        //             return Consumer<EditProfileProvider>(
                        //               builder:
                        //                   (context, bottomSheet, child) {
                        //                 return Padding(
                        //                   padding: EdgeInsets.only(
                        //                       bottom: MediaQuery.of(context)
                        //                           .viewInsets
                        //                           .bottom),
                        //                   child: Container(
                        //                     height: 250,
                        //                     padding:
                        //                         const EdgeInsets.all(15),
                        //                     decoration: BoxDecoration(
                        //                       color: Theme.of(context)
                        //                           .scaffoldBackgroundColor,
                        //                       borderRadius:
                        //                           BorderRadius.circular(16),
                        //                     ),
                        //                     child: SafeArea(
                        //                       child: Scaffold(
                        //                         bottomNavigationBar:
                        //                             MainButton(
                        //                           bgColor:
                        //                               LColors.teal,
                        //                           title: AppLocalizations
                        //                                       .of(context)
                        //                                   ?.translate(
                        //                                       "Submit") ??
                        //                               "Submit",
                        //                           onTap: () {
                        //                             Navigator.pop(context);
                        //                             setState(() {});
                        //                           },
                        //                         ),
                        //                         resizeToAvoidBottomInset:
                        //                             false,
                        //                         body: Column(
                        //                           crossAxisAlignment:
                        //                               CrossAxisAlignment
                        //                                   .start,
                        //                           children: [
                        //                             Text(
                        //                                 AppLocalizations.of(
                        //                                             context)
                        //                                         ?.translate(
                        //                                             "Height") ??
                        //                                     "Height",
                        //                                 style: Theme.of(
                        //                                         context)
                        //                                     .textTheme
                        //                                     .bodyLarge!
                        //                                     .copyWith(
                        //                                         fontSize:
                        //                                             25,
                        //                                         fontWeight:
                        //                                             FontWeight
                        //                                                 .bold)),
                        //                             Text(
                        //                                 AppLocalizations.of(
                        //                                             context)
                        //                                         ?.translate(
                        //                                             "Here is a chance to add height to your profile") ??
                        //                                     "Here is a chance to add height to your profile",
                        //                                 style: Theme.of(
                        //                                         context)
                        //                                     .textTheme
                        //                                     .bodyLarge!
                        //                                     .copyWith(
                        //                                         fontSize:
                        //                                             14,
                        //                                         color: Colors
                        //                                             .grey)),
                        //                             const SizedBox(
                        //                               height: 10,
                        //                             ),
                        //                             Row(
                        //                               mainAxisAlignment:
                        //                                   MainAxisAlignment
                        //                                       .center,
                        //                               children: [
                        //                                 Container(
                        //                                   height: 50,
                        //                                   width: 70,
                        //                                   alignment:
                        //                                       Alignment
                        //                                           .center,
                        //                                   decoration:
                        //                                       BoxDecoration(
                        //                                     borderRadius:
                        //                                         BorderRadius
                        //                                             .circular(
                        //                                                 10),
                        //                                   ),
                        //                                   child: TextField(
                        //                                     textAlign:
                        //                                         TextAlign
                        //                                             .center,
                        //                                     keyboardType:
                        //                                         TextInputType
                        //                                             .number,
                        //                                     controller:
                        //                                         editProvider
                        //                                             .heightcontrooler,
                        //                                     decoration:
                        //                                         InputDecoration(
                        //                                       border: const OutlineInputBorder(
                        //                                           borderRadius:
                        //                                               BorderRadius.all(
                        //                                                   Radius.circular(10))),
                        //                                       focusedBorder: OutlineInputBorder(
                        //                                           borderRadius: const BorderRadius
                        //                                               .all(
                        //                                               Radius.circular(
                        //                                                   10)),
                        //                                           borderSide:
                        //                                               BorderSide(
                        //                                                   color: LColors.teal)),
                        //                                       enabledBorder: const OutlineInputBorder(
                        //                                           borderRadius:
                        //                                               BorderRadius.all(Radius.circular(
                        //                                                   10)),
                        //                                           borderSide:
                        //                                               BorderSide(
                        //                                                   color: Colors.grey)),
                        //                                       hintText: '',
                        //                                     ),
                        //                                   ),
                        //                                 ),
                        //                                 const SizedBox(
                        //                                   width: 5,
                        //                                 ),
                        //                                 Text(
                        //                                     AppLocalizations.of(
                        //                                                 context)
                        //                                             ?.translate(
                        //                                                 "cm") ??
                        //                                         "cm",
                        //                                     style: Theme.of(
                        //                                             context)
                        //                                         .textTheme
                        //                                         .bodyLarge!
                        //                                         .copyWith(
                        //                                             fontSize:
                        //                                                 16))
                        //                               ],
                        //                             )
                        //                           ],
                        //                         ),
                        //                       ),
                        //                     ),
                        //                   ),
                        //                 );
                        //               },
                        //             );
                        //           });
                        //     },
                        //     contentPadding: EdgeInsets.zero,
                        //     leading: SvgPicture.asset(
                        //       "assets/icons/relere2.svg",
                        //       colorFilter: ColorFilter.mode(
                        //           Theme.of(context).indicatorColor,
                        //           BlendMode.srcIn),
                        //     ),
                        //     title: editProvider
                        //             .heightcontrooler.text.isEmpty
                        //         ? const Text("Not Updated")
                        //         : Text(
                        //             "${editProvider.heightcontrooler.text} cm"),
                        //     trailing: SvgPicture.asset(
                        //       "assets/icons/Arrow - Right 2.svg",
                        //       colorFilter: ColorFilter.mode(
                        //           Theme.of(context).indicatorColor,
                        //           BlendMode.srcIn),
                        //     ))
                        // Bottom padding to prevent overlap with Update button
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
                BlocBuilder<EditProfileCubit, EditProfileState>(
                  builder: (context, state) {
                    if (state is EditInnerLoadingState) {
                      return CircularProgressIndicator(color: LColors.teal);
                    }
                    return const SizedBox();
                  },
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget commenTile({
    required String titile,
    required Widget widget,
    required bool traing,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Text(titile, style: Theme.of(context).textTheme.bodyLarge!),
            const Spacer(),
            traing
                ? const SizedBox()
                : SvgPicture.asset(
                    "assets/icons/Arrow - Right 2.svg",
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).indicatorColor,
                      BlendMode.srcIn,
                    ),
                  ),
          ],
        ),
        const SizBoxH(size: 0.005),
        widget,
        const SizBoxH(size: 0.01),
      ],
    );
  }

  // Helper method to get profile image decoration
  DecorationImage? _getProfileImage() {
    if (editProvider.networkOldImage.isNotEmpty) {
      return DecorationImage(
        image: NetworkImage(editProvider.networkOldImage[0]),
        fit: BoxFit.cover,
      );
    } else if (editProvider.newImage.isNotEmpty) {
      return DecorationImage(
        image: FileImage(File(editProvider.newImage[0].path)),
        fit: BoxFit.cover,
      );
    }
    return null;
  }

  // Section title builder
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: LColors.teal,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: LColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // Text field builder
  Widget _buildTextField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: LColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: enabled ? Colors.white : LColors.tealBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: enabled
                  ? LColors.outline.withOpacity(0.5)
                  : Colors.transparent,
            ),
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: LColors.textSecondary.withOpacity(0.5),
              ),
              prefixIcon: Icon(icon, color: LColors.textSecondary, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
            onChanged: (value) {
              editProvider.updateNameFiled(
                controller: controller,
                value: value,
              );
            },
          ),
        ),
      ],
    );
  }

  void _showCountryCodePicker(BuildContext context) {
    // Common country codes for selection
    final List<Map<String, String>> countryCodes = [
      {'code': '91', 'country': 'India'},
      {'code': '1', 'country': 'USA'},
      {'code': '44', 'country': 'UK'},
      {'code': '61', 'country': 'Australia'},
      {'code': '86', 'country': 'China'},
      {'code': '49', 'country': 'Germany'},
      {'code': '33', 'country': 'France'},
      {'code': '81', 'country': 'Japan'},
      {'code': '7', 'country': 'Russia'},
      {'code': '65', 'country': 'Singapore'},
      {'code': '971', 'country': 'UAE'},
      {'code': '92', 'country': 'Pakistan'},
      {'code': '880', 'country': 'Bangladesh'},
      {'code': '94', 'country': 'Sri Lanka'},
      {'code': '977', 'country': 'Nepal'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                    const Spacer(),
                    Text(
                      'Select Country Code',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const Divider(),
              // List
              Expanded(
                child: ListView.builder(
                  itemCount: countryCodes.length,
                  itemBuilder: (context, index) {
                    final item = countryCodes[index];
                    final isSelected = editProvider.ccode == item['code'];
                    return ListTile(
                      onTap: () {
                        editProvider.updateCcode(item['code']!);
                        Navigator.pop(context);
                      },
                      leading: Container(
                        width: 50,
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? LColors.teal.withOpacity(0.1)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+${item['code']}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? LColors.teal : Colors.black,
                          ),
                        ),
                      ),
                      title: Text(item['country']!),
                      trailing: isSelected
                          ? Icon(Icons.check_circle, color: LColors.teal)
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
