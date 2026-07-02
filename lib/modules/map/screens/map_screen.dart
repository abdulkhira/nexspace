import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/modules/map/cubit/map_cubit.dart';
import 'package:nexspace/modules/map/cubit/map_states_old.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/browse_users_model.dart';
import 'package:nexspace/data/models/homemodel.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/textfield.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:flutter_glide/flutter_glide.dart';
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_provider.dart';

import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/modules/spaces/provider/space_provider.dart';
import 'package:nexspace/data/models/space/space_model.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/modules/spaces/screens/space_detail_screen.dart';

class SearchZone {
  final LatLng center;
  final double radius;

  SearchZone(this.center, this.radius);
}

class CityHotspot {
  final String cityName;
  final LatLng center;
  final int count;
  final String activityLevel;

  CityHotspot({
    required this.cityName,
    required this.center,
    required this.count,
    required this.activityLevel,
  });
}

class GridCluster {
  final String id;
  final LatLng center;
  final int count;
  final List<BrowseUser> users;

  GridCluster({
    required this.id,
    required this.center,
    required this.count,
    required this.users,
  });
}

class MapScreen extends StatefulWidget {
  static const mapScreenRoute = "/mapScreen";

  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;

  Set<Marker> markers = {};
  List<BrowseUser> _rawUsers = [];

  bool _isVisible = true;
  String _selectedVisibilityOption = "Always ON";
  Timer? _visibilityTimer;
  late HomeProvider homeProvider;

  List<SearchZone> _historyZones = [];

  final searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  bool showSearchDropdown = false;
  List<BrowseUser> filteredUsers = [];

  // Redesign Map States
  double _lastZoomLevel = 14.0;
  String _selectedDiscoveryType = "spaces";
  bool filterShowSpaces = true;
  bool filterShowConnections = true;

  // Filter States
  String? selectedIndustry;
  bool premiumOnly = false;
  bool verifiedOnly = false;
  double minExperience = 0.0;

  List<String> selectedSkills = [];
  List<String> selectedLookingFor = [];
  List<int> selectedSpaceTypes = [];

  bool _hasCenteredOnUser = false;

  LatLng _getInitialPosition() {
    if (homeProvider.lat != null &&
        homeProvider.lat != 0 &&
        homeProvider.lng != null &&
        homeProvider.lng != 0) {
      return LatLng(
        double.tryParse(homeProvider.lat.toString()) ?? 19.0760,
        double.tryParse(homeProvider.lng.toString()) ?? 72.8777,
      );
    }
    final cachedLat = homeProvider.userlocalData.userLogin?.latitude;
    final cachedLng = homeProvider.userlocalData.userLogin?.longitude;
    if (cachedLat != null &&
        cachedLat != 0 &&
        cachedLng != null &&
        cachedLng != 0) {
      return LatLng(cachedLat, cachedLng);
    }
    return const LatLng(19.0760, 72.8777); // Mumbai default
  }

  void _onLocationUpdated() {
    if (!mounted) return;
    if (homeProvider.lat != null &&
        homeProvider.lat != 0 &&
        homeProvider.lng != null &&
        homeProvider.lng != 0) {
      if (!_hasCenteredOnUser) {
        _hasCenteredOnUser = true;

        final center = LatLng(
          double.tryParse(homeProvider.lat.toString()) ?? 19.0760,
          double.tryParse(homeProvider.lng.toString()) ?? 72.8777,
        );

        if (mapController != null) {
          mapController!.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: center,
                zoom: 14,
              ),
            ),
          );
        }

        _historyZones.clear();
        _historyZones.add(SearchZone(center, 10.0));

        context.read<MapCubit>().loadNearbyUsers(context);
        _fetchSpacesInArea(center, 10.0);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    homeProvider = Provider.of<HomeProvider>(context, listen: false);
    _isVisible = homeProvider.currentStatus != 0;
    _selectedVisibilityOption = _isVisible ? "Always ON" : "Turn OFF";
    AnalyticsService.logMapScreenViewed();

    if (homeProvider.lat != null &&
        homeProvider.lat != 0 &&
        homeProvider.lng != null &&
        homeProvider.lng != 0) {
      _hasCenteredOnUser = true;
    }
    homeProvider.addListener(_onLocationUpdated);

    final initialPos = _getInitialPosition();
    _historyZones.add(SearchZone(initialPos, 10.0));
    context.read<MapCubit>().loadNearbyUsers(context);

    // Fetch spaces nearby initially
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSpacesInArea(initialPos, 10.0);
    });
  }

  @override
  void dispose() {
    homeProvider.removeListener(_onLocationUpdated);
    _visibilityTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchSpacesInArea(LatLng center, double radius) async {
    try {
      final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
      await spaceProvider.fetchSpaces(
        uid: homeProvider.uid.toString(),
        lat: center.latitude,
        lng: center.longitude,
        distanceKm: radius,
      );
      _regenerateMarkers();
    } catch (e) {
      debugPrint("Error loading spaces: $e");
    }
  }

  bool _isAreaAlreadyCovered(LatLng currentCenter, double currentRadius) {
    for (var zone in _historyZones) {
      double distance = _calculateDistance(
        zone.center.latitude,
        zone.center.longitude,
        currentCenter.latitude,
        currentCenter.longitude,
      );
      if (distance + (currentRadius * 0.9) <= zone.radius) {
        return true;
      }
    }
    return false;
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295;
    var c = math.cos;
    var a = 0.5 -
        c((lat2 - lat1) * p) / 2 +
        c(lat1 * p) * c(lat2 * p) * (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * math.asin(math.sqrt(a));
  }

  void _updateUserList(List<BrowseUser> users) {
    _rawUsers = users;
    _regenerateMarkers();
  }

  // --- Snapchat Redesign Marker Renderers & Canvas Graphics ---

  Future<BitmapDescriptor> _getUserProfileBitmap(BrowseUser user,
      {required int size}) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final double radius = size / 2.0;

    final bool isPremium = user.isPremium == 1;
    final Paint borderPaint = Paint()
      ..color = isPremium ? LColors.gold : LColors.teal;
    canvas.drawCircle(Offset(radius, radius), radius, borderPaint);
    canvas.drawCircle(
        Offset(radius, radius), radius - 3.5, Paint()..color = Colors.white);

    final double innerRadius = radius - 7;
    final Path clipPath = Path()
      ..addOval(
          Rect.fromCircle(center: Offset(radius, radius), radius: innerRadius));
    canvas.save();
    canvas.clipPath(clipPath);

    try {
      final String imageUrl = user.profilePic ?? "";
      if (imageUrl.isNotEmpty && imageUrl.startsWith('http')) {
        final Completer<ui.Image> completer = Completer();
        final ImageStream stream = CachedNetworkImageProvider(imageUrl)
            .resolve(const ImageConfiguration());
        late final ImageStreamListener listener;
        listener = ImageStreamListener(
          (info, _) {
            if (!completer.isCompleted) {
              completer.complete(info.image);
            }
          },
          onError: (e, s) {
            if (!completer.isCompleted) {
              completer.completeError(e, s);
            }
          },
        );
        stream.addListener(listener);
        try {
          final ui.Image image = await completer.future;
          paintImage(
            canvas: canvas,
            rect: Rect.fromCircle(
                center: Offset(radius, radius), radius: innerRadius),
            image: image,
            fit: BoxFit.cover,
          );
        } finally {
          stream.removeListener(listener);
        }
      } else {
        throw Exception();
      }
    } catch (_) {
      canvas.drawRect(Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
          Paint()..color = Colors.grey.shade400);
      final String char =
          user.name?.isNotEmpty == true ? user.name![0].toUpperCase() : 'U';
      final TextPainter painter =
          TextPainter(textDirection: ui.TextDirection.ltr)
            ..text = TextSpan(
              text: char,
              style: TextStyle(
                  fontSize: radius,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            )
            ..layout();
      painter.paint(canvas,
          Offset(radius - painter.width / 2, radius - painter.height / 2));
    }
    canvas.restore();

    // Draw Online Status indicator (Green dot)
    final Paint onlinePaint = Paint()..color = Colors.green;
    canvas.drawCircle(
        Offset(size * 0.8, size * 0.2), 6.5, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(size * 0.8, size * 0.2), 5, onlinePaint);

    // Draw Verified Badge (Blue checkmark)
    final bool isVerified = user.nexspaces != null && user.nexspaces! > 5;
    if (isVerified) {
      final Paint badgePaint = Paint()..color = Colors.blue.shade600;
      canvas.drawCircle(
          Offset(size * 0.8, size * 0.8), 8.5, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(size * 0.8, size * 0.8), 7, badgePaint);

      final TextPainter checkPainter =
          TextPainter(textDirection: ui.TextDirection.ltr)
            ..text = const TextSpan(
              text: "✓",
              style: TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            )
            ..layout();
      checkPainter.paint(
          canvas,
          Offset(size * 0.8 - checkPainter.width / 2,
              size * 0.8 - checkPainter.height / 2 - 1.0));
    }

    final ui.Image markerImage =
        await pictureRecorder.endRecording().toImage(size, size);
    final ByteData? byteData =
        await markerImage.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  Future<BitmapDescriptor> _getSpaceMarkerBitmap(SpaceModel space,
      {required int size}) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final double radius = size / 2.0;

    final typeName = space.spaceType?.name?.toLowerCase() ?? '';
    Color typeColor = LColors.teal;
    IconData iconData = Icons.business_center;
    if (typeName.contains('event')) {
      typeColor = LColors.gold;
      iconData = Icons.event_note;
    } else if (typeName.contains('cafe')) {
      typeColor = Colors.brown;
      iconData = Icons.local_cafe;
    } else if (typeName.contains('coworking') ||
        typeName.contains('co-working')) {
      typeColor = LColors.teal;
      iconData = Icons.laptop_mac;
    }

    canvas.drawCircle(
        Offset(radius, radius), radius, Paint()..color = typeColor);
    canvas.drawCircle(
        Offset(radius, radius), radius - 3.5, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(radius, radius), radius - 7,
        Paint()..color = typeColor.withOpacity(0.12));

    final TextPainter iconPainter =
        TextPainter(textDirection: ui.TextDirection.ltr)
          ..text = TextSpan(
            text: String.fromCharCode(iconData.codePoint),
            style: TextStyle(
              fontSize: radius * 0.9,
              fontFamily: iconData.fontFamily,
              package: iconData.fontPackage,
              color: typeColor,
            ),
          )
          ..layout();
    iconPainter.paint(
        canvas,
        Offset(
            radius - iconPainter.width / 2, radius - iconPainter.height / 2));

    final int count = space.currentUsersCount ?? 0;
    if (count > 0) {
      final Paint badgePaint = Paint()..color = Colors.red.shade600;
      canvas.drawCircle(
          Offset(size * 0.8, size * 0.2), 9.5, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(size * 0.8, size * 0.2), 8.0, badgePaint);

      final TextPainter countPainter =
          TextPainter(textDirection: ui.TextDirection.ltr)
            ..text = TextSpan(
              text: count.toString(),
              style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            )
            ..layout();
      countPainter.paint(
          canvas,
          Offset(size * 0.8 - countPainter.width / 2,
              size * 0.2 - countPainter.height / 2));
    }

    final ui.Image markerImage =
        await pictureRecorder.endRecording().toImage(size, size);
    final ByteData? byteData =
        await markerImage.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  Future<BitmapDescriptor> _getClusterBitmap(int count,
      {required int size}) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final double radius = size / 2.0;

    final Color color = count >= 20 ? Colors.orange.shade700 : LColors.teal;

    final Paint pulsePaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(radius, radius), radius, pulsePaint);

    final Paint mainPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(radius, radius), radius - 6, mainPaint);
    canvas.drawCircle(
        Offset(radius, radius), radius - 9, Paint()..color = Colors.white);

    final TextPainter countPainter =
        TextPainter(textDirection: ui.TextDirection.ltr)
          ..text = TextSpan(
            text: "$count\nPro",
            style: TextStyle(
              fontSize: radius * 0.38,
              color: color,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          )
          ..textAlign = TextAlign.center
          ..layout();
    countPainter.paint(
        canvas,
        Offset(
            radius - countPainter.width / 2, radius - countPainter.height / 2));

    final ui.Image markerImage =
        await pictureRecorder.endRecording().toImage(size, size);
    final ByteData? byteData =
        await markerImage.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  Future<BitmapDescriptor> _getLocalityClusterBitmap(String areaName, int count,
      {required int width, required int height}) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);

    final Paint bgPaint = Paint()
      ..color = LColors.teal.withOpacity(0.9)
      ..style = PaintingStyle.fill;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Radius.circular(height / 2.0),
    );
    canvas.drawRRect(rrect, bgPaint);

    final Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(rrect, borderPaint);

    final TextPainter textPainter =
        TextPainter(textDirection: ui.TextDirection.ltr)
          ..text = TextSpan(
            children: [
              TextSpan(
                text: "$areaName\n",
                style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                    fontWeight: FontWeight.normal),
              ),
              TextSpan(
                text: "$count Professionals",
                style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ],
          )
          ..textAlign = TextAlign.center
          ..layout();

    textPainter.paint(
        canvas,
        Offset(width / 2 - textPainter.width / 2,
            height / 2 - textPainter.height / 2));

    final ui.Image markerImage =
        await pictureRecorder.endRecording().toImage(width, height);
    final ByteData? byteData =
        await markerImage.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  Future<BitmapDescriptor> _getCityHotspotBitmap(
      String cityName, String activityLevel, int count,
      {required int width, required int height}) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);

    Color color = LColors.teal;
    if (activityLevel == 'Very High') {
      color = Colors.red.shade600;
    } else if (activityLevel == 'High') {
      color = Colors.orange.shade700;
    } else if (activityLevel == 'Medium') {
      color = LColors.gold;
    }

    final Paint glowPaint = Paint()
      ..color = color.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset(width / 2, height / 2), height / 2.5, glowPaint);

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(width * 0.1, height * 0.2, width * 0.8, height * 0.6),
      Radius.circular(height * 0.3),
    );
    canvas.drawRRect(rrect, Paint()..color = color);
    canvas.drawRRect(
        rrect,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);

    final TextPainter textPainter =
        TextPainter(textDirection: ui.TextDirection.ltr)
          ..text = TextSpan(
            children: [
              TextSpan(
                text: "$cityName\n",
                style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
              TextSpan(
                text: "$activityLevel Activity",
                style: const TextStyle(
                    fontSize: 9,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600),
              ),
            ],
          )
          ..textAlign = TextAlign.center
          ..layout();

    textPainter.paint(
        canvas,
        Offset(width / 2 - textPainter.width / 2,
            height / 2 - textPainter.height / 2));

    final ui.Image markerImage =
        await pictureRecorder.endRecording().toImage(width, height);
    final ByteData? byteData =
        await markerImage.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  // --- Dynamic Map Grouping & Placement Logic ---

  Future<void> _regenerateMarkers() async {
    if (mapController == null) return;

    final double zoom = await mapController!.getZoomLevel();
    Set<Marker> newMarkers = {};

    // 1. Generate User markers based on zoom levels
    final List<BrowseUser> filteredList = _applyFilters(_rawUsers);
    if (filterShowConnections) {
      if (zoom < 7.0) {
        final groupedHotspots = _groupUsersForHotspots(filteredList);
        for (var hotspot in groupedHotspots) {
          final icon = await _getCityHotspotBitmap(
            hotspot.cityName,
            hotspot.activityLevel,
            hotspot.count,
            width: 140,
            height: 60,
          );
          newMarkers.add(
            Marker(
              markerId: MarkerId("hotspot_${hotspot.cityName}"),
              position: hotspot.center,
              icon: icon,
              onTap: () {
                mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(hotspot.center, 8.5));
              },
            ),
          );
        }
      } else if (zoom >= 7.0 && zoom < 10.0) {
        final groupedClusters = _groupUsersByGrid(filteredList, 0.15);
        for (var cluster in groupedClusters) {
          if (cluster.count > 1) {
            final icon = await _getClusterBitmap(cluster.count, size: 100);
            newMarkers.add(
              Marker(
                markerId: MarkerId("cluster_c_${cluster.id}"),
                position: cluster.center,
                icon: icon,
                onTap: () {
                  mapController?.animateCamera(
                      CameraUpdate.newLatLngZoom(cluster.center, 11.5));
                },
              ),
            );
          } else {
            final user = cluster.users.first;
            final icon = await _getClusterBitmap(1, size: 100);
            newMarkers.add(
              Marker(
                markerId: MarkerId("cluster_c_single_${user.profileId}"),
                position: cluster.center,
                icon: icon,
                onTap: () => showUserPreview(user),
              ),
            );
          }
        }
      } else if (zoom >= 10.0 && zoom < 13.0) {
        final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
        final List<SpaceModel> filteredSpaces = spaceProvider.spaces;
        final groupedClusters = _groupUsersByGrid(filteredList, 0.04);
        for (var cluster in groupedClusters) {
          final areaName = _determineAreaName(cluster.center, filteredSpaces);
          final icon = await _getLocalityClusterBitmap(areaName, cluster.count,
              width: 140, height: 45);
          newMarkers.add(
            Marker(
              markerId: MarkerId("cluster_a_${cluster.id}"),
              position: cluster.center,
              icon: icon,
              onTap: () {
                mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(cluster.center, 14.5));
              },
            ),
          );
        }
      } else {
        final sortedUsers = _sortUsersByPriority(filteredList);
        final List<LatLng> placedPositions = [];

        for (var user in sortedUsers) {
          final userLatLng = LatLng(user.latitude ?? 0, user.longitude ?? 0);

          bool tooClose = false;
          for (var pos in placedPositions) {
            final dist = _calculateDistance(userLatLng.latitude,
                userLatLng.longitude, pos.latitude, pos.longitude);
            if (dist < 0.035) {
              tooClose = true;
              break;
            }
          }

          if (!tooClose) {
            placedPositions.add(userLatLng);
            final icon = await _getUserProfileBitmap(user, size: 100);
            newMarkers.add(
              Marker(
                markerId: MarkerId("user_${user.profileId}"),
                position: userLatLng,
                icon: icon,
                onTap: () => showUserPreview(user),
              ),
            );
          }
        }
      }
    }

    // 2. Generate Space markers
    if (filterShowSpaces) {
      final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
      final List<SpaceModel> filteredSpaces = spaceProvider.spaces;

      for (var space in filteredSpaces) {
        if (space.lat != null && space.lng != null) {
          final icon = await _getSpaceMarkerBitmap(space, size: 100);
          newMarkers.add(
            Marker(
              markerId: MarkerId("space_${space.spaceId}"),
              position: LatLng(space.lat!, space.lng!),
              icon: icon,
              onTap: () => _showSpacePreview(space),
            ),
          );
        }
      }
    }

    if (mounted) {
      setState(() {
        markers = newMarkers;
        _lastZoomLevel = zoom;
      });
    }
  }

  List<CityHotspot> _groupUsersForHotspots(List<BrowseUser> users) {
    final cities = {
      "Mumbai": const LatLng(19.0760, 72.8777),
      "Bangalore": const LatLng(12.9716, 77.5946),
      "Ahmedabad": const LatLng(23.0225, 72.5714),
      "Delhi": const LatLng(28.6139, 77.2090),
      "Pune": const LatLng(18.5204, 73.8567),
    };

    Map<String, List<BrowseUser>> groups = {};
    List<BrowseUser> others = [];

    for (var user in users) {
      if (user.latitude == null || user.longitude == null) continue;

      String? matchedCity;
      for (var entry in cities.entries) {
        final dist = _calculateDistance(user.latitude!, user.longitude!,
            entry.value.latitude, entry.value.longitude);
        if (dist < 80.0) {
          matchedCity = entry.key;
          break;
        }
      }

      if (matchedCity != null) {
        groups.putIfAbsent(matchedCity, () => []).add(user);
      } else {
        others.add(user);
      }
    }

    List<CityHotspot> hotspots = [];

    groups.forEach((cityName, cityUsers) {
      double sumLat = 0;
      double sumLng = 0;
      for (var u in cityUsers) {
        sumLat += u.latitude!;
        sumLng += u.longitude!;
      }
      final center =
          LatLng(sumLat / cityUsers.length, sumLng / cityUsers.length);
      final count = cityUsers.length;

      String activity =
          count >= 50 ? "Very High" : (count >= 15 ? "High" : "Medium");
      hotspots.add(CityHotspot(
        cityName: cityName,
        center: center,
        count: count,
        activityLevel: activity,
      ));
    });

    Map<String, List<BrowseUser>> gridGroups = {};
    for (var user in others) {
      final latGrid = (user.latitude! * 2).round() / 2.0;
      final lngGrid = (user.longitude! * 2).round() / 2.0;
      final key = "$latGrid,$lngGrid";
      gridGroups.putIfAbsent(key, () => []).add(user);
    }

    gridGroups.forEach((key, gridUsers) {
      double sumLat = 0;
      double sumLng = 0;
      for (var u in gridUsers) {
        sumLat += u.latitude!;
        sumLng += u.longitude!;
      }
      final center =
          LatLng(sumLat / gridUsers.length, sumLng / gridUsers.length);
      final count = gridUsers.length;

      String activity = count >= 20 ? "High" : (count >= 5 ? "Medium" : "Low");
      hotspots.add(CityHotspot(
        cityName: "Region Hub",
        center: center,
        count: count,
        activityLevel: activity,
      ));
    });

    return hotspots;
  }

  List<GridCluster> _groupUsersByGrid(
      List<BrowseUser> users, double gridSpacing) {
    Map<String, List<BrowseUser>> grid = {};

    for (var user in users) {
      if (user.latitude == null || user.longitude == null) continue;
      final latKey = (user.latitude! / gridSpacing).round();
      final lngKey = (user.longitude! / gridSpacing).round();
      final key = "$latKey,$lngKey";

      grid.putIfAbsent(key, () => []).add(user);
    }

    List<GridCluster> clusters = [];
    grid.forEach((key, cellUsers) {
      double sumLat = 0;
      double sumLng = 0;
      for (var u in cellUsers) {
        sumLat += u.latitude!;
        sumLng += u.longitude!;
      }
      final center =
          LatLng(sumLat / cellUsers.length, sumLng / cellUsers.length);
      clusters.add(GridCluster(
        id: key,
        center: center,
        count: cellUsers.length,
        users: cellUsers,
      ));
    });

    return clusters;
  }

  String _determineAreaName(LatLng center, List<SpaceModel> spaces) {
    SpaceModel? closestSpace;
    double minDistance = double.infinity;

    for (var space in spaces) {
      if (space.lat == null || space.lng == null) continue;
      final dist = _calculateDistance(
          center.latitude, center.longitude, space.lat!, space.lng!);
      if (dist < minDistance) {
        minDistance = dist;
        closestSpace = space;
      }
    }

    if (closestSpace != null && minDistance < 3.0) {
      final type = closestSpace.spaceType?.name?.toLowerCase() ?? '';
      if (type.contains('coworking') || type.contains('co-working')) {
        return "${closestSpace.title} Area";
      } else if (type.contains('event')) {
        return "${closestSpace.title} Hub";
      } else {
        return "${closestSpace.title} Zone";
      }
    }

    return "Business District";
  }

  List<BrowseUser> _sortUsersByPriority(List<BrowseUser> users) {
    List<MapEntry<BrowseUser, double>> scoredUsers = [];

    for (var user in users) {
      double score = 0.0;

      // 1. Match score/ratio
      score += (user.responseRate ?? 0) / 10.0;

      // 2. Shared Industry
      final loggedInIndustry = preferences.getStringList('industry');
      if (loggedInIndustry.isNotEmpty && user.industry != null) {
        final shared =
            user.industry!.where((ind) => loggedInIndustry.contains(ind));
        if (shared.isNotEmpty) {
          score += 50.0;
        }
      }

      // 3. Premium Status
      if (user.isPremium == 1) score += 40.0;

      // 4. Verified Badge
      if (user.nexspaces != null && user.nexspaces! > 5) score += 30.0;

      // 5. Proximity
      if (user.distanceKm != null) {
        score += (10.0 - user.distanceKm!).clamp(0.0, 10.0);
      }

      scoredUsers.add(MapEntry(user, score));
    }

    scoredUsers.sort((a, b) => b.value.compareTo(a.value));
    return scoredUsers.map((e) => e.key).toList();
  }

  List<BrowseUser> _applyFilters(List<BrowseUser> users) {
    final query = searchController.text.toLowerCase().trim();
    return users.where((user) {
      if (premiumOnly && user.isPremium != 1) return false;
      if (verifiedOnly && (user.nexspaces == null || user.nexspaces! <= 5)) {
        return false;
      }
      if (user.experienceYears != null && user.experienceYears!.isNotEmpty) {
        final expDouble = double.tryParse(user.experienceYears!) ??
            double.tryParse(RegExp(r'(\d+(?:\.\d+)?)').firstMatch(user.experienceYears!)?.group(1) ?? '') ?? 0.0;
        if (expDouble < minExperience) {
          return false;
        }
      }
      if (query.isNotEmpty) {
        final nameMatch = user.name?.toLowerCase().contains(query) ?? false;
        final roleMatch = user.currentRole?.toLowerCase().contains(query) ?? false;
        final industryMatch = user.industry?.toString().toLowerCase().contains(query) ?? false;
        final bioMatch = user.profileBio?.toLowerCase().contains(query) ?? false;
        if (!nameMatch && !roleMatch && !industryMatch && !bioMatch) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void _showFiltersDrawer() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Map Filters",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : LColors.textPrimary,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            premiumOnly = false;
                            verifiedOnly = false;
                            minExperience = 0.0;
                          });
                        },
                        child: const Text("Clear All"),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: Text(
                      "Premium Professionals Only",
                      style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white : LColors.textPrimary),
                    ),
                    activeColor: LColors.teal,
                    value: premiumOnly,
                    onChanged: (val) {
                      setModalState(() => premiumOnly = val);
                    },
                  ),
                  SwitchListTile(
                    title: Text(
                      "Verified Professionals Only",
                      style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white : LColors.textPrimary),
                    ),
                    activeColor: LColors.teal,
                    value: verifiedOnly,
                    onChanged: (val) {
                      setModalState(() => verifiedOnly = val);
                    },
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      "Minimum Experience (Years)",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : LColors.textSecondary,
                      ),
                    ),
                  ),
                  Slider(
                    value: minExperience,
                    min: 0,
                    max: 15,
                    divisions: 15,
                    activeColor: LColors.teal,
                    label: "${minExperience.toInt()} yrs",
                    onChanged: (val) {
                      setModalState(() => minExperience = val);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: LPrimaryButton(
                      label: "Apply Filters",
                      onTap: () {
                        Navigator.pop(ctx);
                        _regenerateMarkers();
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Discovery Panel Sheet Builder ---

  Widget _buildDiscoveryBottomSheet(bool isDark) {
    final List<BrowseUser> filteredList = _applyFilters(_rawUsers);
    final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
    final List<SpaceModel> filteredSpaces = spaceProvider.spaces;

    return DraggableScrollableSheet(
      initialChildSize: 0.16,
      minChildSize: 0.08,
      maxChildSize: 0.45,
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: CustomScrollView(
            controller: scrollController,
            physics: const ClampingScrollPhysics(),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _BottomSheetHeaderDelegate(
                  isDark: isDark,
                  title: _getDiscoveryTitle(),
                  showSelector: _lastZoomLevel >= 7.0,
                  selectedType: _selectedDiscoveryType,
                  spacesCount: filteredSpaces.length,
                  peopleCount: filteredList.length,
                  onTypeChanged: (type) {
                    setState(() {
                      _selectedDiscoveryType = type;
                    });
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 24.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    _getDiscoveryListItems(isDark),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getDiscoveryTitle() {
    if (_lastZoomLevel < 7.0) {
      return "Top Active Cities";
    } else {
      return "Locality Discovery";
    }
  }

  List<Widget> _getDiscoveryListItems(bool isDark) {
    final List<BrowseUser> filteredList = _applyFilters(_rawUsers);
    final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
    final List<SpaceModel> filteredSpaces = spaceProvider.spaces;

    if (_lastZoomLevel < 7.0) {
      final groupedHotspots = _groupUsersForHotspots(filteredList);
      if (groupedHotspots.isEmpty) {
        return [
          const Center(child: Text("No networking activity detected globally."))
        ];
      }
      return groupedHotspots.map((hotspot) {
        return Card(
          color: isDark ? const Color(0xFF243444) : Colors.grey.shade50,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(
              hotspot.cityName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : LColors.textPrimary,
              ),
            ),
            subtitle: Text("Activity: ${hotspot.activityLevel}"),
            trailing: Chip(
              label: Text("${hotspot.count} Active"),
              backgroundColor: LColors.teal.withOpacity(0.12),
              labelStyle: const TextStyle(
                  color: LColors.teal, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              mapController?.animateCamera(
                  CameraUpdate.newLatLngZoom(hotspot.center, 8.5));
            },
          ),
        );
      }).toList();
    } else {
      if (_selectedDiscoveryType == "spaces") {
        if (filteredSpaces.isEmpty) {
          return [
            const Center(child: Text("No co-working or networking hubs nearby."))
          ];
        }
        return filteredSpaces.map((space) {
          final typeName = space.spaceType?.name ?? 'Space';
          return Card(
            color: isDark ? const Color(0xFF243444) : Colors.grey.shade50,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(
                typeName.toLowerCase().contains('cafe')
                    ? Icons.local_cafe
                    : Icons.business_center,
                color: LColors.teal,
              ),
              title: Text(
                space.title ?? "Unnamed Space",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : LColors.textPrimary,
                ),
              ),
              subtitle: Text(
                space.location ?? "",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Chip(
                label: Text("${space.currentUsersCount ?? 0} Inside"),
                backgroundColor: Colors.orange.withOpacity(0.12),
                labelStyle: const TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold),
              ),
              onTap: () {
                if (space.lat != null && space.lng != null) {
                  mapController?.animateCamera(CameraUpdate.newLatLngZoom(
                      LatLng(space.lat!, space.lng!), 14.5));
                }
              },
            ),
          );
        }).toList();
      } else {
        if (filteredList.isEmpty) {
          return [const Center(child: Text("No professionals found nearby."))];
        }
        return filteredList.map((user) {
          return Card(
            color: isDark ? const Color(0xFF243444) : Colors.grey.shade50,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundImage: user.profilePic != null
                    ? NetworkImage(user.profilePic!)
                    : null,
                child: user.profilePic == null
                    ? Text(user.name?.substring(0, 1).toUpperCase() ?? "U")
                    : null,
              ),
              title: Text(
                user.name ?? "User",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : LColors.textPrimary,
                ),
              ),
              subtitle: Text(user.currentRole ?? "Professional",
                  style: const TextStyle(fontSize: 12)),
              trailing: IconButton(
                icon: const Icon(Icons.arrow_circle_right_outlined,
                    color: LColors.teal),
                onPressed: () {
                  if (user.latitude != null && user.longitude != null) {
                    mapController?.animateCamera(CameraUpdate.newLatLngZoom(
                        LatLng(user.latitude!, user.longitude!), 16.0));
                    showUserPreview(user);
                  }
                },
              ),
            ),
          );
        }).toList();
      }
    }
  }

  void _showSpacePreview(SpaceModel space) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardBg = isDark ? const Color(0xFF1A2733) : Colors.white;

        return Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.08)
                  : const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 10, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.12)
                        : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF243040)
                          : const Color(0xFFE8F4F6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.12)
                            : const Color(0xFFBFE0E5),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(Icons.location_on_rounded,
                        color: LColors.teal, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          space.title ?? 'Space',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Satoshi-Bold',
                            color: isDark ? Colors.white : LColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF243040)
                                : const Color(0xFFE8F4F6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withOpacity(0.08)
                                  : const Color(0xFFBFE0E5),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            space.spaceType?.name ?? 'Space',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: LColors.teal,
                              fontFamily: 'Satoshi-Bold',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.place_outlined,
                    size: 16,
                    color: isDark ? Colors.white70 : LColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      space.location ?? "Location info",
                      style: TextStyle(
                        color: isDark ? Colors.white70 : LColors.textSecondary,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF243040)
                      : const Color(0xFFF3F7F9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSpaceBottomStat(
                        Icons.people_alt_rounded,
                        '${space.currentUsersCount ?? 0}',
                        'Inside',
                        isDark,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : const Color(0xFFCBD5E1),
                    ),
                    Expanded(
                      child: _buildSpaceBottomStat(
                        Icons.radio_button_checked,
                        '${space.radiusKm?.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '') ?? '0.1'} km',
                        'Radius',
                        isDark,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : const Color(0xFFCBD5E1),
                    ),
                    Expanded(
                      child: _buildSpaceBottomStat(
                        Icons.access_time_filled_rounded,
                        _formatSpaceTime(space),
                        'Time',
                        isDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: LPrimaryButton(
                  label: "View Space Details",
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SpaceDetailScreen(spaceId: space.spaceId!),
                      ),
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

  Widget _buildSpaceBottomStat(
      IconData icon, String value, String label, bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: LColors.teal),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: 'Satoshi-Bold',
            color: isDark ? Colors.white : LColors.textPrimary,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white70 : LColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _formatSpaceTime(SpaceModel space) {
    final start = space.startTime;
    final end = space.endTime;
    if (start == null && end == null) return 'Now';
    if (start != null) {
      final date = DateTime.tryParse(start);
      if (date != null) {
        return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      }
    }
    return '--:--';
  }

  // --- Map Visibility & Controller logic (preserved) ---
  void showUserPreview(BrowseUser user) {
    final currentUserId = homeProvider.userlocalData.userLogin?.id;
    if (currentUserId != null && user.profileId == currentUserId) {
      return;
    }
    if (homeProvider.uid.toString() == user.profileId?.toString()) {
      return;
    }
    AnalyticsService.logMapUserTapped(user.profileId?.toString() ?? '');
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return userCard(context, user);
      },
    );
  }

  Widget userCard(BuildContext context, BrowseUser data) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A2733) : Colors.white;
    final textPrimary = isDark ? Colors.white : LColors.textPrimary;
    final textSecondary =
        isDark ? const Color(0xFF9DB8C9) : LColors.textSecondary;
    final chipBg = isDark ? const Color(0xFF243040) : const Color(0xFFF3F7F9);
    final chipBorder =
        isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFE2E8F0);

    final occupation = data.currentRole ?? '';
    final company = data.companyName ?? '';
    final roleCompanyText = [
      if (occupation.isNotEmpty) occupation,
      if (company.isNotEmpty) company,
    ].join(' @ ');

    final industryText = (data.industry != null && data.industry!.isNotEmpty)
        ? data.industry!.join(', ')
        : '';

    final initials = (data.name?.isNotEmpty == true)
        ? (data.name!
            .trim()
            .split(RegExp(r'\s+'))
            .map((e) => e[0])
            .take(2)
            .join()
            .toUpperCase())
        : 'U';

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circle Avatar
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: LColors.teal.withOpacity(0.4),
                        width: 2.5,
                      ),
                    ),
                    child: ClipOval(
                      child: (data.profilePic?.isNotEmpty == true)
                          ? GlideImage(
                              data.profilePic!,
                              fit: BoxFit.cover,
                              placeholder: const SizedBox.shrink(),
                              shimmerBaseColor: const Color(0xFFB0CDE8),
                              shimmerHighlightColor: const Color(0xFFD6E9F5),
                              errorWidget: Container(
                                color: const Color(0xFFB0CDE8),
                                child: Center(
                                  child: Text(
                                    initials,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: LColors.teal,
                                      fontFamily: 'Satoshi-Bold',
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              color: const Color(0xFFB0CDE8),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: LColors.teal,
                                    fontFamily: 'Satoshi-Bold',
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            data.name ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                              fontFamily: 'Satoshi-Bold',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (data.isPremium == 1) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded,
                              size: 16, color: LColors.teal),
                        ],
                        const SizedBox(width: 8),
                        Consumer<WishlistProvider>(
                          builder: (context, wishlistProvider, _) {
                            final isWishlisted = wishlistProvider
                                .isInWishlist(data.profileId ?? 0);
                            return GestureDetector(
                              onTap: () => wishlistProvider
                                  .toggleWishlist(data.profileId ?? 0),
                              child: Icon(
                                isWishlisted
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 20,
                                color: isWishlisted
                                    ? Colors.red
                                    : (isDark
                                        ? Colors.white70
                                        : Colors.black54),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    if (roleCompanyText.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        roleCompanyText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: LColors.teal,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (industryText.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        industryText,
                        style: TextStyle(
                          fontSize: 11,
                          color: textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Insight Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: chipBorder, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 16, color: LColors.teal),
                      const SizedBox(height: 3),
                      Text(
                        data.distanceKm != null
                            ? "${data.distanceKm!.toStringAsFixed(1)} km"
                            : "Nearby",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                    width: 1,
                    height: 16,
                    color: isDark ? Colors.white12 : const Color(0xFFCBD5E1)),
                Expanded(
                  child: Column(
                    children: [
                      const Icon(Icons.people_alt_rounded,
                          size: 16, color: LColors.teal),
                      const SizedBox(height: 3),
                      Text(
                        data.mutualConnections != null &&
                                data.mutualConnections! > 0
                            ? "${data.mutualConnections} Connections"
                            : "0 Connections",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                    width: 1,
                    height: 16,
                    color: isDark ? Colors.white12 : const Color(0xFFCBD5E1)),
                Expanded(
                  child: Column(
                    children: [
                      const Icon(Icons.work_history_rounded,
                          size: 16, color: LColors.teal),
                      const SizedBox(height: 3),
                      Text(
                        (data.experienceYears != null && data.experienceYears!.trim().isNotEmpty)
                            ? (data.experienceYears!.toLowerCase().contains('yr')
                                ? data.experienceYears!
                                : "${data.experienceYears} Yrs Exp")
                            : "0 Yrs Exp",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if ((data.profileBio?.isNotEmpty == true) ||
              (data.personalBio?.isNotEmpty == true)) ...[
            const SizedBox(height: 14),
            // Bio Preview
            Text(
              data.profileBio?.isNotEmpty == true
                  ? data.profileBio!
                  : data.personalBio!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: textSecondary,
                height: 1.4,
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Pinned action buttons
          Row(
            children: [
              Expanded(
                child: MainButton(
                  radius: 100,
                  bgColor: isDark ? const Color(0xFF243040) : Colors.white,
                  iconpath: "assets/icons/ic_eye.svg",
                  iconSize: 14,
                  title: AppLocalizations.of(context)?.translate("Preview") ??
                      "Preview",
                  titleFontSize: 13,
                  titleColor: isDark ? Colors.white : LColors.tealDark,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      UserProfilePage.profilePageRoute,
                      arguments: {
                        "profileId": data.profileId,
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: data.connectionStatus == 'accepted'
                    ? MainButton(
                        radius: 100,
                        bgColor: LColors.teal,
                        title: AppLocalizations.of(context)
                                ?.translate("Message") ??
                            "Message",
                        titleFontSize: 13,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChattingPage(
                                proPic: data.profilePic ?? "",
                                otherUserId: data.profileId?.toString() ?? "",
                                resiverUseremail: data.name ?? "",
                                receiverName: data.name ?? 'Unknown User',
                              ),
                            ),
                          );
                        },
                      )
                    : data.connectionStatus == 'pending'
                        ? MainButton(
                            radius: 100,
                            bgColor: Colors.grey,
                            title: AppLocalizations.of(context)
                                    ?.translate("Pending") ??
                                "Pending",
                            titleFontSize: 13,
                            onTap: () {
                              SnackbarHelper.showInfo(
                                context,
                                AppLocalizations.of(context)?.translate(
                                        "Connection request is pending") ??
                                    "Connection request is pending",
                              );
                            },
                          )
                        : MainButton(
                            radius: 100,
                            bgColor: LColors.teal,
                            iconpath: "assets/icons/ic_add.svg",
                            title: AppLocalizations.of(context)
                                    ?.translate("Connect") ??
                                "Connect",
                            titleFontSize: 13,
                            iconSize: 14,
                            onTap: () {
                              showConnectBottomSheet(
                                context,
                                data.toUserProfileData(),
                              );
                            },
                          ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void showConnectBottomSheet(BuildContext context, UserProfileData user) {
    showConnectionRequestBottomSheet(
      context: context,
      userId: user.profileId.toString(),
      userName: user.profileName ?? '',
      userProfilePic: user.profileImages?.isNotEmpty == true
          ? user.profileImages!.first
          : null,
      userRole: user.currentRole,
      onResult: (success) {
        if (success && context.mounted) {
          Navigator.pop(
              context); // Close user preview sheet (since note sheet was popped by helper)
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final home = Provider.of<HomeProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (home.selectPageIndex != 2) {
      if (searchFocusNode.hasFocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (searchFocusNode.hasFocus) {
            searchFocusNode.unfocus();
          }
        });
      }
      if (showSearchDropdown) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && showSearchDropdown) {
            setState(() {
              showSearchDropdown = false;
              searchController.clear();
            });
          }
        });
      }
    }

    return Scaffold(
      appBar: LAppBar(
        title: AppLocalizations.of(context)?.translate('Explore') ?? 'Explore',
        showBack: false,
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)?.translate("Network") ?? "Network",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: LColors.textSecondary, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 10),
              NetworkSwitch(
                value: _isVisible,
                onChanged: (value) {
                  _showVisibilityOptions();
                },
              ),
            ],
          ),
        ],
      ),
      body: BlocConsumer<MapCubit, MapStates>(
        listener: (context, state) {
          if (state is MapCompleteState) {
            _updateUserList(state.users);
          }
        },
        builder: (context, state) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              if (showSearchDropdown) {
                setState(() {
                  showSearchDropdown = false;
                  searchController.clear();
                  searchFocusNode.unfocus();
                });
              }
            },
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _getInitialPosition(),
                    zoom: 14,
                  ),
                  markers: markers,
                  myLocationEnabled: _isVisible,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  tileOverlays: const {},
                  onMapCreated: (controller) {
                    mapController = controller;
                    _regenerateMarkers();
                  },
                  onCameraMove: (position) {
                    if ((position.zoom - _lastZoomLevel).abs() > 0.2) {
                      _lastZoomLevel = position.zoom;
                      _regenerateMarkers();
                    }
                  },
                  onCameraIdle: () async {
                    if (mapController == null) return;

                    final LatLngBounds bounds =
                        await mapController!.getVisibleRegion();
                    final LatLng center = LatLng(
                      (bounds.northeast.latitude + bounds.southwest.latitude) /
                          2,
                      (bounds.northeast.longitude +
                              bounds.southwest.longitude) /
                          2,
                    );

                    final double zoom = await mapController!.getZoomLevel();
                    final double radius = _calculateRadius(zoom);

                    if (!_isAreaAlreadyCovered(center, radius)) {
                      _historyZones.add(SearchZone(center, radius));

                      if (mounted) {
                        context.read<MapCubit>().loadUsersInArea(
                              lat: center.latitude,
                              lng: center.longitude,
                              radius: radius,
                              uid: homeProvider.uid.toString(),
                            );
                        _fetchSpacesInArea(center, radius);
                      }
                    } else {
                      debugPrint("Skipping API: Area already covered.");
                      _regenerateMarkers();
                    }
                  },
                ),

                if (showSearchDropdown)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() {
                          showSearchDropdown = false;
                          searchController.clear();
                          searchFocusNode.unfocus();
                        });
                      },
                      child: Container(
                        color: Colors.transparent,
                      ),
                    ),
                  ),

                // Search, Filter & Map Mode Panel
                Positioned(
                  top: 10,
                  left: 16,
                  right: 16,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFieldPro(
                              inputType: TextInputType.text,
                              controller: searchController,
                              focusNode: searchFocusNode,
                              hintText: "Search people nearby!",
                              suffixIconPath: "assets/icons/Search.svg",
                              textalingn: TextAlign.left,
                              ontapp: () {
                                setState(() {
                                  showSearchDropdown = true;
                                  filteredUsers = _applyFilters(_rawUsers);
                                });
                              },
                              onChangee: (val) {
                                final allFiltered = _applyFilters(_rawUsers);
                                final query = val.toLowerCase().trim();
                                setState(() {
                                  showSearchDropdown = true;
                                  if (query.isEmpty) {
                                    filteredUsers = allFiltered;
                                  } else {
                                    filteredUsers = allFiltered.where((user) {
                                      final nameMatch = user.name
                                              ?.toLowerCase()
                                              .contains(query) ??
                                          false;
                                      final roleMatch = user.currentRole
                                              ?.toLowerCase()
                                              .contains(query) ??
                                          false;
                                      final industryMatch = user.industry
                                              ?.toString()
                                              .toLowerCase()
                                              .contains(query) ??
                                          false;
                                      final bioMatch = user.profileBio
                                              ?.toLowerCase()
                                              .contains(query) ??
                                          false;
                                      return nameMatch ||
                                          roleMatch ||
                                          industryMatch ||
                                          bioMatch;
                                    }).toList();
                                  }
                                });
                                _regenerateMarkers();
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          _refreshMapButton(),
                          const SizedBox(width: 8),
                          _myLocationButton(),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _filterChip(
                            label: "Connections",
                            isSelected: filterShowConnections,
                            icon: Icons.people_alt_rounded,
                            onTap: () {
                              setState(() {
                                filterShowConnections = !filterShowConnections;
                                if (!filterShowConnections && !filterShowSpaces) {
                                  filterShowSpaces = true;
                                }
                              });
                              _regenerateMarkers();
                            },
                          ),
                          const SizedBox(width: 8),
                          _filterChip(
                            label: "Spaces",
                            isSelected: filterShowSpaces,
                            icon: Icons.business_rounded,
                            onTap: () {
                              setState(() {
                                filterShowSpaces = !filterShowSpaces;
                                if (!filterShowConnections && !filterShowSpaces) {
                                  filterShowConnections = true;
                                }
                              });
                              _regenerateMarkers();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (showSearchDropdown)
                  Positioned(
                    top: 80,
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 8),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Nearby Search",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : LColors.textPrimary,
                                  fontFamily: 'Satoshi-Bold',
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    showSearchDropdown = false;
                                    searchController.clear();
                                    searchFocusNode.unfocus();
                                  });
                                },
                                child: Text(
                                  "Close",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: LColors.teal,
                                    fontFamily: 'Satoshi-Bold',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: filteredUsers.isEmpty
                                ? Center(
                                    child: Text(
                                      "No matches found",
                                      style: TextStyle(
                                        color: LColors.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: filteredUsers.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final user = filteredUsers[index];
                                      return Card(
                                        color: isDark
                                            ? const Color(0xFF243444)
                                            : Colors.grey.shade50,
                                        margin: EdgeInsets.zero,
                                        child: ListTile(
                                          leading: CircleAvatar(
                                            backgroundImage: user.profilePic !=
                                                    null
                                                ? NetworkImage(user.profilePic!)
                                                : null,
                                            child: user.profilePic == null
                                                ? Text(user.name
                                                        ?.substring(0, 1)
                                                        .toUpperCase() ??
                                                    "U")
                                                : null,
                                          ),
                                          title: Text(
                                            user.name ?? "User",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? Colors.white
                                                  : LColors.textPrimary,
                                              fontFamily: 'Satoshi-Bold',
                                            ),
                                          ),
                                          subtitle: Text(
                                              user.currentRole ??
                                                  "Professional",
                                              style: const TextStyle(
                                                  fontSize: 12)),
                                          trailing: IconButton(
                                            icon: const Icon(
                                                Icons
                                                    .arrow_circle_right_outlined,
                                                color: LColors.teal),
                                            onPressed: () {
                                              if (user.latitude != null &&
                                                  user.longitude != null) {
                                                mapController?.animateCamera(
                                                    CameraUpdate.newLatLngZoom(
                                                        LatLng(user.latitude!,
                                                            user.longitude!),
                                                        16.0));
                                                showUserPreview(user);
                                              }
                                            },
                                          ),
                                          onTap: () {
                                            setState(() {
                                              showSearchDropdown = false;
                                              searchFocusNode.unfocus();
                                            });
                                            Navigator.pushNamed(
                                              context,
                                              UserProfilePage.profilePageRoute,
                                              arguments: {
                                                "profileId": user.profileId
                                              },
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (!showSearchDropdown) Positioned.fill(child: _buildDiscoveryBottomSheet(isDark)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _refreshMapButton() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () async {
        if (mapController == null) return;
        final LatLngBounds bounds = await mapController!.getVisibleRegion();
        final LatLng center = LatLng(
          (bounds.northeast.latitude + bounds.southwest.latitude) / 2,
          (bounds.northeast.longitude + bounds.southwest.longitude) / 2,
        );
        final double distance = _calculateDistance(
          bounds.northeast.latitude,
          bounds.northeast.longitude,
          bounds.southwest.latitude,
          bounds.southwest.longitude,
        );
        final double radius = distance / 2;

        SnackbarHelper.showInfo(context, "Refreshing area...");
        try {
          await context.read<MapCubit>().loadUsersInArea(
                lat: center.latitude,
                lng: center.longitude,
                radius: radius,
                uid: homeProvider.uid.toString(),
                forceRefresh: true,
              );
          await _fetchSpacesInArea(center, radius);
          SnackbarHelper.showSuccess(context, "Area refreshed successfully");
        } catch (e) {
          SnackbarHelper.showError(context, "Refresh failed: $e");
        }
      },
      borderRadius: BorderRadius.circular(50),
      child: Container(
        height: 50,
        width: 50,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
            ),
          ],
        ),
        child: const Icon(
          Icons.refresh_rounded,
          color: LColors.teal,
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool isSelected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? LColors.teal
              : (isDark ? const Color(0xFF1E2E3D) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? LColors.teal
                : (isDark ? Colors.white.withOpacity(0.08) : LColors.chipBorder),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isSelected ? 0.15 : 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : (isDark ? Colors.white70 : LColors.textSecondary),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : LColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _myLocationButton() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: _goToMyLocation,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        height: 50,
        width: 50,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
            ),
          ],
        ),
        child: Icon(
          Icons.my_location,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Future<void> _goToMyLocation() async {
    if (mapController == null) return;

    if (homeProvider.lat == null ||
        homeProvider.lat == 0 ||
        homeProvider.lng == null ||
        homeProvider.lng == 0) {
      _hasCenteredOnUser = false;
      await homeProvider.getCurrentLatAndLong(context);
      return;
    }

    final initialPos = _getInitialPosition();

    await mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: initialPos,
          zoom: 16,
        ),
      ),
    );
  }

  double _calculateRadius(double zoom) {
    if (zoom > 15) return 1.5;
    if (zoom > 13) return 3.0;
    if (zoom > 10) return 10.0;
    if (zoom > 7) return 50.0;
    return 100.0;
  }

  void _showVisibilityOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Visibility on Map",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              "Control how long you appear to others nearby",
              style: TextStyle(fontSize: 14, color: LColors.textSecondary),
            ),
            const SizedBox(height: 16),
            _visibilityOption("Turn OFF", Icons.visibility_off_rounded, null,
                Colors.red.shade400),
            _visibilityOption("30 minutes", Icons.timer_outlined,
                const Duration(minutes: 30), LColors.teal),
            _visibilityOption("1 hour", Icons.timer_outlined,
                const Duration(hours: 1), LColors.teal),
            _visibilityOption("3 hours", Icons.timer_outlined,
                const Duration(hours: 3), LColors.teal),
            _visibilityOption("Always ON", Icons.visibility_rounded,
                const Duration(days: 365), Colors.green),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _visibilityOption(
      String label, IconData icon, Duration? duration, Color color) {
    final bool isSelected = _selectedVisibilityOption == label;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.08) : Colors.transparent,
        border: Border.all(
          color: isSelected ? color.withOpacity(0.3) : Colors.transparent,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        leading: Icon(
          icon,
          color: isSelected ? color : color.withOpacity(0.7),
          size: 24,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? color : null,
          ),
        ),
        trailing: isSelected
            ? Icon(
                Icons.check_circle_rounded,
                color: color,
                size: 22,
              )
            : null,
        onTap: () async {
          Navigator.pop(context);
          await _setVisibility(duration != null, duration, label);
        },
      ),
    );
  }

  Future<void> _setVisibility(bool visible, Duration? autoOffAfter, [String? optionLabel]) async {
    _visibilityTimer?.cancel();
    setState(() {
      _isVisible = visible;
      _selectedVisibilityOption = optionLabel ?? (visible ? "Always ON" : "Turn OFF");
    });
    AnalyticsService.logVisibilityToggled(
      visible ? 'on' : 'off',
      durationMinutes: autoOffAfter != null && autoOffAfter.inDays < 365
          ? autoOffAfter.inMinutes
          : null,
    );

    try {
      await dioClient
          .post("${Config.baseUrlApi}${Config.toggleVisibility}", data: {
        "uid": preferences.uid,
        "visibility": visible ? 1 : 0,
      });
      homeProvider.updateStatus(visible ? 1 : 0);
    } catch (_) {}

    if (visible && autoOffAfter != null && autoOffAfter.inDays < 365) {
      _visibilityTimer = Timer(autoOffAfter, () => _setVisibility(false, null, "Turn OFF"));
    }

    if (visible) {
      context.read<MapCubit>().loadNearbyUsers(context);
    }
  }
}

class _BottomSheetHeaderDelegate extends SliverPersistentHeaderDelegate {
  final bool isDark;
  final String title;
  final bool showSelector;
  final String selectedType;
  final int spacesCount;
  final int peopleCount;
  final ValueChanged<String> onTypeChanged;

  _BottomSheetHeaderDelegate({
    required this.isDark,
    required this.title,
    required this.showSelector,
    required this.selectedType,
    required this.spacesCount,
    required this.peopleCount,
    required this.onTypeChanged,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 8, bottom: 8),
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Sheet Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : LColors.textPrimary,
                    fontFamily: 'Satoshi-Bold',
                  ),
                ),
                const Icon(
                  Icons.map_outlined,
                  color: LColors.teal,
                  size: 20,
                ),
              ],
            ),
          ),

          if (showSelector) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.black26 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onTypeChanged("spaces"),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: selectedType == "spaces"
                                ? (isDark ? const Color(0xFF243444) : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: selectedType == "spaces"
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              "Spaces ($spacesCount)",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: selectedType == "spaces"
                                    ? LColors.teal
                                    : (isDark ? Colors.white70 : LColors.textSecondary),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onTypeChanged("professionals"),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: selectedType == "professionals"
                                ? (isDark ? const Color(0xFF243444) : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: selectedType == "professionals"
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              "People ($peopleCount)",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: selectedType == "professionals"
                                    ? LColors.teal
                                    : (isDark ? Colors.white70 : LColors.textSecondary),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const Spacer(),
          const Divider(height: 1, thickness: 1),
        ],
      ),
    );
  }

  @override
  double get maxExtent => showSelector ? 112.0 : 64.0;

  @override
  double get minExtent => showSelector ? 112.0 : 64.0;

  @override
  bool shouldRebuild(covariant _BottomSheetHeaderDelegate oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.title != title ||
        oldDelegate.showSelector != showSelector ||
        oldDelegate.selectedType != selectedType ||
        oldDelegate.spacesCount != spacesCount ||
        oldDelegate.peopleCount != peopleCount;
  }
}

class NetworkSwitch extends StatelessWidget {
  const NetworkSwitch(
      {super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  static const double _width = 52;
  static const double _height = 28;
  static const double _thumbSize = 24;
  static const Color _trackColor = Color(0xff24BAA5);
  static const Color _trackColorOff = Color(0xffE2E8F0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: _width,
        height: _height,
        decoration: BoxDecoration(
          color: value ? _trackColor : _trackColorOff,
          borderRadius: BorderRadius.circular(_height / 2),
        ),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Container(
          width: _thumbSize,
          height: _thumbSize,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: value
              ? const Center(
                  child: Text(
                    "ON",
                    style: TextStyle(
                      color: _trackColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
