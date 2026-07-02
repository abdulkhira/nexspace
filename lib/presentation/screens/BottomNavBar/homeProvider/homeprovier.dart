// ignore_for_file: avoid_print, unnecessary_brace_in_string_interps, prefer_typing_uninitialized_variables

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'dart:ui';
import 'package:carousel_slider/carousel_controller.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/localdatabase.dart';
import 'package:nexspace/data/models/homemodel.dart';
import 'package:nexspace/data/models/mapmodel.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:nexspace/presentation/firebase/chatting_provider.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/match_scree.dart';
import 'package:nexspace/presentation/screens/other/editProfile/editprofile_provider.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import '../../../../data/models/getinterest_model.dart';
import '../../../../data/models/languagemodel.dart';
import '../../../../data/models/relationGoalModel.dart';
import '../../../../data/models/religionmodel.dart';
import '../../../../language/localization/app_localization.dart';
import '../../../widgets/main_button.dart';
import '../../../widgets/sizeboxx.dart';

class HomeProvider extends ChangeNotifier {
  List flotingIcons = [
    "assets/icons/times.svg",
    "assets/icons/Heart-fill1.svg",
    "assets/icons/star.svg",
    "assets/icons/gifticon.svg",
  ];

  List flotingIconscondition = [
    "assets/icons/times.svg",
    "assets/icons/Heart-fill1.svg",
    "assets/icons/star.svg",
  ];

  var lat;
  var lng;
  var uid = preferences.uid;
  var currency;

  int selectPageIndex = 0;

  setSelectPage(int value) {
    selectPageIndex = value;
    notifyListeners();
  }

  bool isShowDialog = false;
  UserModel userlocalData = UserModel();
  late AnimationController controller;
  late Animation<Offset> animation;

  updateIsShow(bool value) {
    isShowDialog = value;
    notifyListeners();
  }

  updateMapController(value) {
    mapController = value;
    notifyListeners();
  }

  localData(context) {
    Preferences.fetchUserDetails().then((value) {
      userlocalData = userModelFromJson(value);
      final onboardingLat = Provider.of<OnBordingProvider>(
        context,
        listen: false,
      ).lat;
      final onboardingLng = Provider.of<OnBordingProvider>(
        context,
        listen: false,
      ).long;
      lat = (onboardingLat != null && onboardingLat != 0)
          ? onboardingLat
          : userlocalData.userLogin?.latitude;
      lng = (onboardingLng != null && onboardingLng != 0)
          ? onboardingLng
          : userlocalData.userLogin?.longitude;
      uid = userlocalData.userLogin?.id.toString() ?? "0";
      // Set Firebase Analytics user identity so all events are attributed
      if (uid != '0' && uid.isNotEmpty) {
        AnalyticsService.setUser(uid);
      }
      // Connect to Stream Chat
      try {
        Provider.of<ChattingProvider>(
          context,
          listen: false,
        ).connectStreamUser(context);
      } catch (e) {
        debugPrint(
          "Error triggering Stream Chat connection from localData: $e",
        );
      }
      notifyListeners();
    });
  }

  getCurrentLatAndLong(context) async {
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      showLocationPermissionDialog(context);
      return;
    }
    try {
      var currentLocation = await locateUser();
      lat = currentLocation.latitude;
      lng = currentLocation.longitude;
      notifyListeners();
    } catch (e) {
      showLocationPermissionDialog(context);
    }
  }

  Future<void> showLocationPermissionDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(
                context,
              )?.translate("Location Permission Required") ??
              "Location Permission Required",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          AppLocalizations.of(context)?.translate(
                "This app requires location permission to show you professionals nearby. Please enable it in system settings.",
              ) ??
              "This app requires location permission to show you professionals nearby. Please enable it in system settings.",
        ),
        actions: [
          // TextButton(
          //   onPressed: () => Navigator.of(dialogContext).pop(),
          //   child: Text(
          //     AppLocalizations.of(context)?.translate("Cancel") ?? "Cancel",
          //     style: const TextStyle(color: Colors.grey),
          //   ),
          // ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await Geolocator.openAppSettings();
            },
            child: Text(
              AppLocalizations.of(context)?.translate("Open Settings") ??
                  "Open Settings",
              style: TextStyle(
                color: LColors.teal,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<Position> locateUser() async {
    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  final DioClient _api = DioClient();
  late MapModel mapModel;

  Timer? _locationTimer;
  double? _lastLat;
  double? _lastLong;
  static const double _locationThreshold = 0.001; // ~100 meters
  int _currentStatus = 1; // Default to interactive (1)

  void startLocationUpdates() {
    _locationTimer?.cancel();
    _performLocationUpdate();
    _locationTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
      _performLocationUpdate();
    });
  }

  Future<void> _performLocationUpdate() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      final newLat = position.latitude;
      final newLong = position.longitude;

      // Only update if location changed significantly
      if (_hasLocationChanged(newLat, newLong)) {
        lat = newLat;
        lng = newLong;
        _lastLat = newLat;
        _lastLong = newLong;

        String? cityName;
        try {
          List<Placemark> placemarks = await placemarkFromCoordinates(
            newLat,
            newLong,
          );
          if (placemarks.isNotEmpty) {
            final place = placemarks.first;
            cityName =
                place.locality ??
                place.subAdministrativeArea ??
                place.administrativeArea ??
                "";
          }
        } catch (e) {
          debugPrint("Error reverse geocoding in startLocationUpdates: $e");
        }

        notifyListeners();

        final Map<String, dynamic> requestData = {
          "uid": preferences.uid,
          "latitude": lat,
          "longitude": lng,
          "visibility": _currentStatus == 0 ? 0 : 1,
          "status_type": _currentStatus == 2 ? "events" : "interactive",
        };

        if (cityName != null && cityName.isNotEmpty) {
          requestData["city"] = cityName;
        }

        await _api.post(
          "${Config.baseUrlApi}${Config.toggleVisibility}",
          data: requestData,
        );
      }
    } catch (_) {}
  }

  bool _hasLocationChanged(double newLat, double newLong) {
    // If this is the first location, always update
    if (_lastLat == null || _lastLong == null) {
      return true;
    }

    // Check if location changed beyond threshold
    final latDiff = (newLat - _lastLat!).abs();
    final longDiff = (newLong - _lastLong!).abs();

    return latDiff > _locationThreshold || longDiff > _locationThreshold;
  }

  void stopLocationUpdates() {
    _locationTimer?.cancel();
    _locationTimer = null;
  }

  // Update user status (0 = invisible, 1 = interactive, 2 = events)
  void updateStatus(int newStatus) {
    _currentStatus = newStatus;
    notifyListeners();
  }

  int get currentStatus => _currentStatus;

  bool isedit = true;

  updateisEdit() {
    isedit = !isedit;
    notifyListeners();
  }

  double radius = 0;

  updateRadius(double value) {
    radius = value;

    notifyListeners();
  }

  double? reduise;

  bool fire = false;

  mapData(
    context, {
    required String uid,
    required String lat,
    required String long,
    required String radius,
  }) async {
    try {
      Map data = {
        "uid": uid,
        "lats": lat,
        "longs": long,
        "radius_search": radius,
      };

      var response = await _api.post(
        "${Config.baseUrlApi}${Config.mapInfo}",
        data: data,
      );

      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          mapModel = MapModel.fromJson(response.data);

          fire = true;

          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setDouble("rediuse", double.parse(radius));

          reduise = prefs.getDouble("rediuse");

          isLoading = false;
          notifyListeners();
          Future.delayed(const Duration(seconds: 1), () {
            mapMarkers();
            notifyListeners();
          });
        } else {
          mapModel = MapModel.fromJson(response.data);
          notifyListeners();
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
        }
      } else {
        SnackbarHelper.showError(context, response.data["ResponseMsg"]);
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  bool isLoading = true;
  String location = "";

  late CameraPosition kGooglePlex;
  late GoogleMapController mapController;

  updatePosition(String eventLatitude, String eventLongtitude) {
    mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(
            double.parse(eventLatitude),
            double.parse(eventLongtitude),
          ),
          zoom: 12,
        ),
      ),
    );
  }

  Future loadDataFrorMap(context) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(lat!, lng!);
    location = "${placemarks[0].name!},${placemarks[0].locality}";

    kGooglePlex = CameraPosition(target: LatLng(lat, lng), zoom: 14.4746);

    SharedPreferences prefs = await SharedPreferences.getInstance();

    double? redises = prefs.getDouble("rediuse");
    print("******${redises}");
    if (redises == 0) {
      radius = double.parse(userlocalData?.userLogin?.radius.toString() ?? "0");
    } else {
      radius = redises!;
    }
    print("++++++${radius}");

    mapDataList.clear();
    markers.clear();
    mapMarkers();
    notifyListeners();

    mapData(
      context,
      uid: userlocalData?.userLogin?.id.toString() ?? "0",
      lat: lat.toString(),
      long: lng.toString(),
      radius: radius.toString(),
    );

    notifyListeners();
  }

  List<Map> mapDataList = [];
  List<Marker> markers = [];

  mapMarkers() async {
    await Future.wait(
      mapDataList.mapIndexed((e, i) async {
        await getmarkers(e, i).then((value) {
          markers.add(value);
          notifyListeners();
        });
      }),
    );
  }

  PageController pageController = PageController();

  Future getmarkers(Map data, index) async {
    RenderRepaintBoundary boundary = data["gkey"].currentContext
        .findRenderObject();
    ui.Image image = await boundary.toImage();
    ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    Uint8List pngBytes = byteData!.buffer.asUint8List();
    return Marker(
      onTap: () {
        pageController.jumpToPage(index - 1);
        notifyListeners();
      },
      markerId: MarkerId(data["id"]),
      position: data["position"],
      icon: BitmapDescriptor.fromBytes(pngBytes.buffer.asUint8List()),
    );
  }

  // CarouselController carouselController = CarouselController();
  final CarouselSliderController carouselController =
      CarouselSliderController();

  upDateinnerindex(int value) {
    interIndex = value;
    notifyListeners();
  }

  upDateinnerindex1(int value) {
    interIndex1 = value;
    notifyListeners();
  }

  Color slidecolor = LColors.teal;

  Future cancleButton(String userProfileId, context) async {
    try {
      carouselController.jumpToPage(0);
    } catch (_) {}
    interIndex = 0;
    animation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.80, 0.1),
    ).animate(controller);
    BlocProvider.of<HomePageCubit>(context).profileLikeDislikeApi(
      context,
      uid: uid,
      proId: userProfileId,
      action: "UNLIKE",
      lat: lat,
      long: lng,
    );
    notifyListeners();
  }

  Future likeButton(UserProfileData profile, context) async {
    try {
      carouselController.jumpToPage(0);
    } catch (_) {}
    interIndex = 0;
    notifyListeners();
    animation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0.80, 0.1),
    ).animate(controller);

    notifyListeners();
    BlocProvider.of<HomePageCubit>(context)
        .profileLikeDislikeApi(
          context,
          uid: uid,
          proId: profile.profileId.toString(),
          action: "LIKE",
          lat: lat,
          long: lng,
        )
        .then((isMatch) {
          if (isMatch) {
            userMatched(context, profile);
          }
        });
  }

  void userMatched(BuildContext context, UserProfileData profile) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => MatchScreen(profile: profile),
          ),
        )
        .then((startChat) {
          if (startChat == true && context.mounted) {
            final proPic =
                profile.profileImages != null &&
                    profile.profileImages!.isNotEmpty
                ? (profile.profileImages!.first.startsWith('assets/')
                      ? profile.profileImages!.first
                      : profile.profileImages!.first)
                : '';
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ChattingPage(
                  otherUserId: profile.profileId.toString(),
                  resiverUseremail: "",
                  proPic: proPic,
                  receiverName: profile.profileName ?? 'Unknown User',
                ),
              ),
            );
          }
        });
  }

  Future<bool> connectWithUser(
    BuildContext context,
    String profileId, {
    String note = "",
  }) async {
    final success = await BlocProvider.of<HomePageCubit>(context)
        .sendConnectRequestApi(
          context,
          uid: preferences.uid,
          receiverId: profileId,
          note: note,
        );
    // Do NOT call Navigator.pop here — the caller is responsible for closing its sheet
    return success;
  }

  // int currentIndex = 0;
  int interIndex = 0;
  int interIndex1 = 0;

  Future alertMessage(context) {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 12),
          backgroundColor: Theme.of(context).cardColor,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15.0,
                vertical: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset("assets/Image/seemore.svg"),
                  Text(
                    AppLocalizations.of(
                          context,
                        )?.translate("You’ve seen everyone in your filters") ??
                        "You’ve seen everyone in your filters",
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppLocalizations.of(context)?.translate(
                          "To give you another chance, we’re showing you everyone again.",
                        ) ??
                        "To give you another chance, we’re showing you everyone again.",
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium!.copyWith(height: 1.2),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppLocalizations.of(context)?.translate(
                          "We’ll always show you new and unseen profiles first.",
                        ) ??
                        "We’ll always show you new and unseen profiles first.",
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: LColors.teal,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  MainButton(
                    bgColor: LColors.teal,
                    title:
                        AppLocalizations.of(context)?.translate("Continue") ??
                        "Continue",
                    onTap: () {
                      BlocProvider.of<HomePageCubit>(
                        context,
                        listen: false,
                      ).delUnlikeApi(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  commonDivider(context) {
    return Divider(color: Theme.of(context).dividerTheme.color!, height: 25);
  }

  double filterRadius = 0;
  RangeValues ageRangeValues = const RangeValues(16, 40);
  int searchPreference = -1;
  int selectRelationShip = -1;
  int selectReligion = -1;
  List interestList = [];
  List languageList = [];

  List verifylist = ["Unverify", "Verify"];

  int selectverfy = -1;

  filterBottomSheet(context) {
    return showModalBottomSheet(
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height - 100,
      ),
      context: context,
      builder: (context) {
        return Consumer<HomeProvider>(
          builder: (context, value, child) {
            return Consumer<EditProfileProvider>(
              builder: (context, editPro, child) {
                return ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: Scaffold(
                    bottomNavigationBar: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 15,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: MainButton(
                              title:
                                  AppLocalizations.of(
                                    context,
                                  )?.translate("Reset") ??
                                  "Reset",
                              bgColor: const Color(0xffF7ECFF),
                              titleColor: LColors.teal,
                              onTap: () {
                                BlocProvider.of<HomePageCubit>(context)
                                    .getHomeData(
                                      uid: uid,
                                      lat: lat.toString(),
                                      long: lng.toString(),
                                      context: context,
                                    )
                                    .then((value) {
                                      Navigator.pop(context);
                                      filterRadius = 0;
                                      ageRangeValues = const RangeValues(
                                        16,
                                        40,
                                      );
                                      searchPreference = -1;
                                      selectRelationShip = -1;
                                      selectReligion = -1;
                                      interestList = [];
                                      languageList = [];
                                      notifyListeners();
                                    });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MainButton(
                              bgColor: LColors.teal,
                              title:
                                  AppLocalizations.of(
                                    context,
                                  )?.translate("Apply") ??
                                  "Apply",
                              onTap: () {
                                BlocProvider.of<HomePageCubit>(
                                      context,
                                      listen: false,
                                    )
                                    .filterHome(
                                      context,
                                      relationGoal: selectRelationShip
                                          .toString(),
                                      religion: selectReligion.toString(),
                                      interest: interestList.join(","),
                                      language: languageList.join(","),
                                      lat: lat.toString(),
                                      long: lng.toString(),
                                      maxage: ageRangeValues.end
                                          .round()
                                          .toString(),
                                      minage: ageRangeValues.start
                                          .round()
                                          .toString(),
                                      radiusSearch: filterRadius.toString(),
                                      searchPreference: editPro.maleFemaleBoth(
                                        searchPreference,
                                      ),
                                      uid: uid,
                                      isverify: selectverfy.toString(),
                                    )
                                    .then((value) {
                                      Navigator.pop(context);
                                    });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    body: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: SvgPicture.asset(
                                "assets/icons/times.svg",
                                colorFilter: ColorFilter.mode(
                                  LColors.tealDark,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  AppLocalizations.of(
                                        context,
                                      )?.translate("Filter & Show") ??
                                      "Filter & Show",
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall!,
                                ),
                              ],
                            ),
                            commonDivider(context),
                            Row(
                              children: [
                                Text(
                                  AppLocalizations.of(
                                        context,
                                      )?.translate("Distance Range") ??
                                      "Distance Range",
                                  style: Theme.of(context).textTheme.bodyLarge!,
                                ),
                                const Spacer(),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: filterRadius.toStringAsFixed(2),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                      TextSpan(
                                        text:
                                            AppLocalizations.of(
                                              context,
                                            )?.translate(" KM") ??
                                            " KM",
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizBoxH(size: 0.008),
                            SliderTheme(
                              data: SliderThemeData(
                                overlayShape: SliderComponentShape.noOverlay,
                              ),
                              child: Slider(
                                value: filterRadius,
                                max: 500,
                                min: 0,
                                activeColor: LColors.teal,
                                inactiveColor: Theme.of(
                                  context,
                                ).dividerTheme.color!,
                                label: filterRadius.abs().toString(),
                                onChanged: (double value) {
                                  filterRadius = value;
                                  notifyListeners();
                                },
                              ),
                            ),
                            commonDivider(context),
                            Row(
                              children: [
                                Text(
                                  AppLocalizations.of(
                                        context,
                                      )?.translate("Age Range") ??
                                      "Age Range",
                                  style: Theme.of(context).textTheme.bodyLarge!,
                                ),
                                const Spacer(),
                                Text(
                                  "${ageRangeValues.start.round()} - ${ageRangeValues.end.round()}",
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizBoxH(size: 0.008),
                            SliderTheme(
                              data: SliderThemeData(
                                overlayShape: SliderComponentShape.noOverlay,
                              ),
                              child: RangeSlider(
                                values: ageRangeValues,
                                max: 100,
                                activeColor: LColors.teal,
                                inactiveColor: Theme.of(
                                  context,
                                ).dividerTheme.color!,
                                onChanged: (RangeValues values) {
                                  ageRangeValues = values;
                                  notifyListeners();
                                },
                              ),
                            ),
                            commonDivider(context),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      // "Search Preference".tr,
                                      AppLocalizations.of(
                                            context,
                                          )?.translate("Search Preference") ??
                                          "Search Preference",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge!,
                                    ),
                                  ],
                                ),
                                const SizBoxH(size: 0.008),
                                Wrap(
                                  runSpacing: 13,
                                  children: [
                                    for (
                                      int a = 0;
                                      a < editPro.searchPref.length;
                                      a++
                                    )
                                      Builder(
                                        builder: (context) {
                                          return InkWell(
                                            onTap: () {
                                              searchPreference = a;
                                              notifyListeners();
                                            },
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                  ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: searchPreference == a
                                                    ? LColors.teal
                                                    : Theme.of(
                                                        context,
                                                      ).cardColor,
                                                borderRadius:
                                                    BorderRadius.circular(40),
                                                border: Border.all(
                                                  color: Theme.of(
                                                    context,
                                                  ).dividerTheme.color!,
                                                ),
                                              ),
                                              child: Text(
                                                editPro.searchPref[a]
                                                    .toString(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall!
                                                    .copyWith(
                                                      color:
                                                          searchPreference == a
                                                          ? Colors.white
                                                          : null,
                                                    ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            commonDivider(context),
                            InkWell(
                              onTap: () {},
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        "Interests",
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyLarge!,
                                      ),
                                    ],
                                  ),
                                  const SizBoxH(size: 0.008),
                                  Wrap(
                                    runSpacing: 13,
                                    children: [
                                      for (
                                        int a = 0;
                                        a < editPro.interest!.length;
                                        a++
                                      )
                                        Builder(
                                          builder: (context) {
                                            Interestlist data =
                                                editPro.interest![a];
                                            return InkWell(
                                              onTap: () {
                                                if (interestList.contains(
                                                      data.id,
                                                    ) ==
                                                    true) {
                                                  interestList.remove(data.id);
                                                  notifyListeners();
                                                } else {
                                                  if (interestList.length < 5) {
                                                    interestList.add(data.id);
                                                    notifyListeners();
                                                  }
                                                }
                                              },
                                              child: Container(
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 5,
                                                    ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 8,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      interestList.contains(
                                                        data.id,
                                                      )
                                                      ? LColors.teal
                                                      : Theme.of(
                                                          context,
                                                        ).cardColor,
                                                  borderRadius:
                                                      BorderRadius.circular(40),
                                                  border: Border.all(
                                                    color: Theme.of(
                                                      context,
                                                    ).dividerTheme.color!,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      data.title.toString(),
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall!
                                                          .copyWith(
                                                            color:
                                                                interestList
                                                                    .contains(
                                                                      data.id,
                                                                    )
                                                                ? Colors.white
                                                                : null,
                                                          ),
                                                    ),
                                                    const SizedBox(width: 5),
                                                    CustomImageView(
                                                      "${Config.baseUrl}${data.img}",
                                                      height: 24,
                                                      width: 24,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            commonDivider(context),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      AppLocalizations.of(
                                            context,
                                          )?.translate("Languages I Know") ??
                                          "Languages I Know",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge!,
                                    ),
                                  ],
                                ),
                                const SizBoxH(size: 0.008),
                                Wrap(
                                  runSpacing: 13,
                                  children: [
                                    for (
                                      int a = 0;
                                      a < editPro.language!.length;
                                      a++
                                    )
                                      Builder(
                                        builder: (context) {
                                          Languagelist data =
                                              editPro.language![a];
                                          return InkWell(
                                            onTap: () {
                                              if (languageList.contains(
                                                    data.id,
                                                  ) ==
                                                  true) {
                                                languageList.remove(data.id);
                                                notifyListeners();
                                              } else {
                                                if (languageList.length < 5) {
                                                  languageList.add(data.id);
                                                  notifyListeners();
                                                }
                                              }
                                            },
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                  ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    languageList.contains(
                                                      data.id,
                                                    )
                                                    ? LColors.teal
                                                    : Theme.of(
                                                        context,
                                                      ).cardColor,
                                                borderRadius:
                                                    BorderRadius.circular(40),
                                                border: Border.all(
                                                  color: Theme.of(
                                                    context,
                                                  ).dividerTheme.color!,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    data.title.toString(),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall!
                                                        .copyWith(
                                                          color:
                                                              languageList
                                                                  .contains(
                                                                    data.id,
                                                                  )
                                                              ? Colors.white
                                                              : null,
                                                        ),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  CustomImageView(
                                                    "${Config.baseUrl}${data.img}",
                                                    height: 24,
                                                    width: 24,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            commonDivider(context),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      AppLocalizations.of(
                                            context,
                                          )?.translate("Religion") ??
                                          "Religion",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge!,
                                    ),
                                  ],
                                ),
                                const SizBoxH(size: 0.008),
                                Wrap(
                                  runSpacing: 13,
                                  children: [
                                    for (
                                      int a = 0;
                                      a < editPro.religion!.length;
                                      a++
                                    )
                                      Builder(
                                        builder: (context) {
                                          Religionlist data =
                                              editPro.religion![a];
                                          return InkWell(
                                            onTap: () {
                                              selectReligion = int.parse(
                                                data.id.toString(),
                                              );
                                              notifyListeners();
                                            },
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                  ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    selectReligion ==
                                                        int.parse(
                                                          data.id.toString(),
                                                        )
                                                    ? LColors.teal
                                                    : Theme.of(
                                                        context,
                                                      ).cardColor,
                                                borderRadius:
                                                    BorderRadius.circular(40),
                                                border: Border.all(
                                                  color: Theme.of(
                                                    context,
                                                  ).dividerTheme.color!,
                                                ),
                                              ),
                                              child: Text(
                                                data.title.toString(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall!
                                                    .copyWith(
                                                      color:
                                                          selectReligion ==
                                                              int.parse(
                                                                data.id
                                                                    .toString(),
                                                              )
                                                          ? Colors.white
                                                          : null,
                                                    ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            commonDivider(context),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      AppLocalizations.of(
                                            context,
                                          )?.translate("Relationship Goals") ??
                                          "Relationship Goals",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge!,
                                    ),
                                  ],
                                ),
                                const SizBoxH(size: 0.008),
                                Wrap(
                                  runSpacing: 13,
                                  children: [
                                    for (
                                      int a = 0;
                                      a < editPro.relationShip!.length;
                                      a++
                                    )
                                      Builder(
                                        builder: (context) {
                                          Goallist data =
                                              editPro.relationShip![a];
                                          return InkWell(
                                            onTap: () {
                                              selectRelationShip = int.parse(
                                                data.id.toString(),
                                              );
                                              notifyListeners();
                                              print(
                                                " + + + + :-----  ${selectRelationShip}",
                                              );
                                            },
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                  ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    selectRelationShip ==
                                                        int.parse(
                                                          data.id.toString(),
                                                        )
                                                    ? LColors.teal
                                                    : Theme.of(
                                                        context,
                                                      ).cardColor,
                                                borderRadius:
                                                    BorderRadius.circular(40),
                                                border: Border.all(
                                                  color: Theme.of(
                                                    context,
                                                  ).dividerTheme.color!,
                                                ),
                                              ),
                                              child: Text(
                                                data.title.toString(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall!
                                                    .copyWith(
                                                      color:
                                                          selectRelationShip ==
                                                              int.parse(
                                                                data.id
                                                                    .toString(),
                                                              )
                                                          ? Colors.white
                                                          : null,
                                                    ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            commonDivider(context),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      // "Verify Profile".tr,
                                      AppLocalizations.of(
                                            context,
                                          )?.translate("Verify Profile") ??
                                          "Verify Profile",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge!,
                                    ),
                                  ],
                                ),
                                const SizBoxH(size: 0.008),
                                Wrap(
                                  runSpacing: 13,
                                  children: [
                                    Builder(
                                      builder: (context) {
                                        return SizedBox(
                                          height: 45,
                                          child: ListView.separated(
                                            scrollDirection: Axis.horizontal,
                                            shrinkWrap: true,
                                            itemCount: verifylist.length,
                                            separatorBuilder: (context, index) {
                                              return const SizedBox(width: 10);
                                            },
                                            itemBuilder: (context, index) {
                                              return GestureDetector(
                                                onTap: () {
                                                  selectverfy = index;
                                                  selectverfy = int.parse(
                                                    index == 0 ? "0" : "2",
                                                  );
                                                  print(
                                                    " + + + + :--- ${selectverfy}",
                                                  );
                                                  notifyListeners();
                                                },
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 5,
                                                        horizontal: 20,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        selectverfy ==
                                                            int.parse(
                                                              index == 0
                                                                  ? "0"
                                                                  : "2",
                                                            )
                                                        ? LColors.teal
                                                        : Theme.of(
                                                            context,
                                                          ).cardColor,
                                                    border: Border.all(
                                                      color: Theme.of(
                                                        context,
                                                      ).dividerTheme.color!,
                                                      width: 1,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          35,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    "${verifylist[index]}",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color:
                                                          selectverfy ==
                                                              int.parse(
                                                                index == 0
                                                                    ? "0"
                                                                    : "2",
                                                              )
                                                          ? Colors.white
                                                          : null,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

extension IndexedIterable<E> on Iterable<E> {
  Iterable<T> mapIndexed<T>(T Function(E e, int i) f) {
    var i = 0;
    return map((e) => f(e, i++));
  }
}
