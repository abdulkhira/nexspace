// ignore_for_file: unused_local_variable, avoid_print, unnecessary_brace_in_string_interps, use_build_context_synchronously, non_constant_identifier_names

import 'package:camera/camera.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/modules/profile/cubit/edit_profile_cubit.dart';
import 'package:nexspace/modules/settings/cubit/language_cubit.dart';
import 'package:nexspace/modules/settings/cubit/theme_cubit.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/presentation/screens/other/editProfile/editprofile.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/profile_provider.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/update_profile_model.dart';
import 'package:nexspace/modules/profile/widgets/looking_for.dart';
import 'package:nexspace/modules/profile/widgets/personal_details.dart';
import 'package:nexspace/modules/profile/widgets/professional_profile.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/widget/profile_activity.dart';
import 'package:nexspace/modules/profile/widgets/skill_and_experience.dart';
import 'package:nexspace/modules/profile/widgets/social_links.dart';
import 'package:nexspace/modules/profile/widgets/profile_components.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nexspace/modules/home/cubit/home_states_old.dart';
import '../../../../language/localization/app_localization.dart';

List<CameraDescription> cameras = [];

CameraController? imagecontroller;
late Future<void> initializeControllerFuture;

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  static const profilePageRoute = "/profilePage";

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late ProfileProvider profileProvider;
  late OnBordingProvider onBordingProvider;

  late HomePageCubit homePageCubit;
  late HomeCompleteState homeCompleteState;
  late OnbordingCubit onbordingCubit;

  late Future<void> _initializeControllerFuture;
  int _selectedTab = 0; // 0 = Professional, 1 = Personal

  @override
  void initState() {
    super.initState();
    profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadUserData();
    });
    getTheme().then((value) {
      setState(() {
        if (value == "dark") {
          profileProvider.isDartMode = true;
        } else {
          profileProvider.isDartMode = false;
        }
      });
    });
    getdata();
    fun();

    // ------------ DYNAMIC (commented for static/dummy mode) ------------
    // loadAd();
    // BlocProvider.of<HomePageCubit>(context).initforHome(context);
    // BlocProvider.of<OnbordingCubit>(context).smstypeapi(context);
    profileProvider.faqApi(context);
    profileProvider.pageListApi(context);
    // profileProvider.getPackage();
  }

  void loadUserData() {
    profileProvider.loadUserProfile(context);
    userLogin = profileProvider.userlocalData.userLogin ?? UserDataModel();
    setState(() {});
  }

  bool _hasRealBio(String? bio) {
    if (bio == null || bio.trim().isEmpty) return false;
    final cleanBio = bio.trim().replaceAll('\n', ' ').replaceAll('\r', '').replaceAll('  ', ' ');
    final template = 'Business professional based in Dar es Salaam, Tanzania. Passionate about networking and growth.';
    if (cleanBio.toLowerCase() == template.toLowerCase()) return false;
    return true;
  }

  @override
  void dispose() {
    if (imagecontroller != null) {
      imagecontroller!.dispose();
    }
    super.dispose();
  }

  String networkImage = "";
  XFile? selectImageprofile;
  XFile? selectImageprofilevaridfy;
  ImagePicker picker = ImagePicker();
  ImagePicker pickervaridfy = ImagePicker();
  String? base64String;
  String? base64Stringverfy;

  bool _isFrontCamera = false;

  void _toggleCamera() async {
    CameraDescription newCameraDescription;
    if (_isFrontCamera) {
      newCameraDescription = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back);
    } else {
      newCameraDescription = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front);
    }

    imagecontroller = CameraController(
        newCameraDescription, ResolutionPreset.medium,
        enableAudio: false);

    setState(() {
      _isFrontCamera = !_isFrontCamera;
      initializeControllerFuture = imagecontroller!.initialize();
    });
  }

  int value = 0;

  List languageimage = [
    'assets/icons/L-English.png',
    'assets/icons/L-Spanish.png',
    'assets/icons/L-Arabic.png',
    'assets/icons/L-Hindi-Gujarati.png',
    'assets/icons/L-Hindi-Gujarati.png',
    'assets/icons/L-Afrikaans.png',
    'assets/icons/L-Bengali.png',
    'assets/icons/L-Indonesion.png',
  ];

  List languagetext = [
    'English',
    'Spanish',
    'Arabic',
    'Hindi',
    'Gujarati',
    'Afrikaans',
    'Bengali',
    'Indonesian',
  ];

  fun() async {
    for (int a = 0; a < languagetext.length; a++) {
      if (languagetext[a].toString().compareTo(Get.locale.toString()) == 0) {
        setState(() {
          value = a;
        });
      } else {}
    }
  }

  getdata() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    value = preferences.getInt("valuelangauge") ?? 0;
  }

  bool profileloader = false;

  UserDataModel userLogin = UserDataModel();
  @override
  Widget build(BuildContext context) {
    profileProvider = Provider.of<ProfileProvider>(context);
    onBordingProvider = Provider.of<OnBordingProvider>(context);
    onbordingCubit = Provider.of<OnbordingCubit>(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(
        title: AppLocalizations.of(context)?.translate('Profile') ?? 'Profile',
        showBack: true,
        actions: [
          InkWell(
            onTap: () async {
              await Navigator.pushNamed(context, EditProfile.editProfileRoute);
              loadUserData();
              setState(() {});
            },
            child: SvgPicture.asset(
              "assets/icons/edit.svg",
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            loadUserData();
          },
          color: LColors.teal,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Consumer<ProfileProvider>(
                  builder: (BuildContext context, value, Widget? child) {
                userLogin =
                    profileProvider.userlocalData.userLogin ?? UserDataModel();
                return Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        PremiumProfileHero(user: userLogin, isOwnProfile: true),
                        const SizedBox(height: 12),
                        PremiumStatChips(user: userLogin),
                        const SizedBox(height: 16),
                        PremiumAnimatedTabs(
                          selectedTab: _selectedTab,
                          onTabChanged: (val) {
                            setState(() {
                              _selectedTab = val;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: _selectedTab == 0
                              ? _buildProfessionalTab(context)
                              : _buildPersonalTab(context),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                    if (profileloader)
                      const Positioned.fill(
                        child: Center(
                          child: CircularProgressIndicator(color: LColors.teal),
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfessionalTab(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Professional Bio Quote card
        if (_hasRealBio(userLogin.bio)) ...[
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2F3D) : LColors.tealBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? Colors.white10 : LColors.tealBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Professional Bio",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : LColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  userLogin.bio!,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Professional Details Edit Card
        ProfessionalProfileWidget(
          userLogin: userLogin,
          onTapEdit: () async {
            await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) {
                return EditProfessionalProfileSheet(
                  role: userLogin.currentRole,
                  industries: userLogin.industry ?? [],
                  experience: userLogin.experienceYears,
                  companyType: userLogin.companyType,
                  companyName: userLogin.companyName,
                );
              },
            );
            loadUserData();
            setState(() {});
          },
        ),

        // Skills & Experience Edit Card
        SkillAndExperience(
          userLogin: userLogin,
          onTapEdit: () async {
            final result = await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => EditSkillsExpertiseSheet(
                selectedSkills: userLogin.skills ?? [],
                helpTopic: userLogin.helpTopics ?? "",
              ),
            );

            if (result != null) {
              await context.read<EditProfileCubit>().updateUserProfile(
                profile: UpdateProfileModel(
                  skills: result["skills"].join(","),
                  helpTopics: result["help_topics"],
                ),
                context: context,
                isOtp: false,
              );
              loadUserData();
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 14),
        ProfileActivity(userLogin: userLogin),
      ],
    );
  }

  Widget _buildPersonalTab(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Personal Bio Quote card
        if (_hasRealBio(userLogin.personalBio)) ...[
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2F3D) : LColors.tealBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? Colors.white10 : LColors.tealBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Personal Bio",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : LColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  userLogin.personalBio!,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Looking For Card
        LookingForWidget(
          userLogin: userLogin,
          onTapEdit: () async {
            final result = await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => EditLookingForSheet(
                selectedLookingFor: userLogin.lookingFor ?? [],
              ),
            );

            if (result != null) {
              await context.read<EditProfileCubit>().updateUserProfile(
                profile: UpdateProfileModel(
                  lookingFor: result.join(","),
                ),
                context: context,
                isOtp: false,
              );
              loadUserData();
            }
          },
        ),

        // Social Links Card (with branded color buttons and edit button)
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A2733) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white10 : LColors.chipBorder),
            boxShadow: LShadows.subtle,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Social Links",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : LColors.textPrimary,
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      final result = await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => EditSocialLinksSheet(
                          linkedin: userLogin.linkedinUrl,
                          instagram: userLogin.instagramUrl,
                          facebook: userLogin.facebookUrl,
                        ),
                      );

                      if (result != null) {
                        await context.read<EditProfileCubit>().updateUserProfile(
                          profile: UpdateProfileModel(
                            linkedinUrl: result["linkedin"],
                            instagramUrl: result["instagram"],
                            facebookUrl: result["facebook"],
                          ),
                          context: context,
                          isOtp: false,
                        );
                        loadUserData();
                      }
                    },
                    child: SvgPicture.asset("assets/icons/edit.svg"),
                  )
                ],
              ),
              const SizedBox(height: 12),
              PremiumSocialButtons(user: userLogin),
            ],
          ),
        ),

        // Personal Details
        PersonalDetails(
          userLogin: userLogin,
        ),
      ],
    );
  }

  setThemeData(String value) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();

    preferences.setString("ThemeData", value);
  }

  Widget CheckboxListTile(int index) {
    return SizedBox(
      height: 24,
      width: 24,
      child: ElevatedButton(
        onPressed: () async {
          value = index;
          SharedPreferences preferences = await SharedPreferences.getInstance();
          setState(() {
            value = index;
            preferences.setInt("valuelangauge", value);

            switch (index) {
              case 0:
                BlocProvider.of<LanguageCubit>(context).toEnglish();
                Navigator.pop(context);
                break;
              case 1:
                BlocProvider.of<LanguageCubit>(context).toSpanish();
                Navigator.pop(context);
                break;
              case 2:
                BlocProvider.of<LanguageCubit>(context).toArabic();
                Navigator.pop(context);
                break;
              case 3:
                BlocProvider.of<LanguageCubit>(context).toHindi();
                Navigator.pop(context);
                break;
              case 4:
                BlocProvider.of<LanguageCubit>(context).toGujarati();
                Navigator.pop(context);
                break;
              case 5:
                BlocProvider.of<LanguageCubit>(context).toAfrikaans();
                Navigator.pop(context);
                break;
              case 6:
                BlocProvider.of<LanguageCubit>(context).toBengali();
                Navigator.pop(context);
                break;
              case 7:
                BlocProvider.of<LanguageCubit>(context).toIndonesian();
                Navigator.pop(context);
            }
          });
        },
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: const Color(0xffEEEEEE),
          side: BorderSide(
            color: (value == index) ? Colors.transparent : Colors.transparent,
            width: (value == index) ? 2 : 2,
          ),
          padding: const EdgeInsets.all(0),
        ),
        child: Center(
            child: Icon(
          Icons.check,
          color: value == index ? Colors.black : Colors.transparent,
          size: 18,
        )),
      ),
    );
  }
}
