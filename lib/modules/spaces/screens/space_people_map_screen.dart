import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/space/space_model.dart';
import 'package:nexspace/data/models/browse_users_model.dart';
import 'package:nexspace/data/models/homemodel.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:flutter_glide/flutter_glide.dart';
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_provider.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

// dart:ui types for custom marker drawing
typedef UIPictureRecorder = ui.PictureRecorder;
typedef UICanvas = ui.Canvas;
typedef UIPaint = ui.Paint;

class SpacePeopleMapScreen extends StatefulWidget {
  static const String route = "/spacePeopleMap";
  final SpaceModel space;
  final List<Map<String, dynamic>> users;

  const SpacePeopleMapScreen({
    super.key,
    required this.space,
    required this.users,
  });

  @override
  State<SpacePeopleMapScreen> createState() => _SpacePeopleMapScreenState();
}

class _SpacePeopleMapScreenState extends State<SpacePeopleMapScreen> {
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  bool _isLoadingMarkers = true;

  @override
  void initState() {
    super.initState();
    _loadMarkers();
  }

  Future<BitmapDescriptor> _createUserMarker(BrowseUser user,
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

  Future<BitmapDescriptor> _createSpaceMarker(SpaceModel space, int count,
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

  Future<void> _loadMarkers() async {
    final Set<Marker> newMarkers = {};

    // Add space marker
    final spaceMarker = await _createSpaceMarker(
      widget.space,
      widget.users.length,
      size: 100,
    );
    newMarkers.add(
      Marker(
        markerId: const MarkerId('space'),
        position: LatLng(
          widget.space.lat ?? 0,
          widget.space.lng ?? 0,
        ),
        icon: spaceMarker,
        infoWindow: InfoWindow(
          title: widget.space.title ?? 'Space',
          snippet: 'Center of ${widget.space.spaceType?.name ?? 'Space'}',
        ),
      ),
    );

    // Add user markers
    final browseUsers = widget.users.map((u) {
      final user = BrowseUser.fromJson(u);
      // Defensive fallback mapping for space users API keys
      if (user.profileId == null) {
        final rawId = u['id'] ?? u['profile_id'];
        if (rawId != null) {
          user.profileId = int.tryParse(rawId.toString());
        }
      }
      if (user.distanceKm == null || user.distanceKm == 0) {
        if (u['distance_meters'] != null) {
          user.distanceKm =
              double.tryParse(u['distance_meters'].toString())! / 1000.0;
        }
      }
      if (user.currentRole == null || user.currentRole!.isEmpty) {
        user.currentRole = u['designation']?.toString();
      }
      user.connectionStatus ??= u['connection_status']?.toString() ??
          u['connectionStatus']?.toString();
      user.profileBio ??=
          u['profile_bio']?.toString() ?? u['profileBio']?.toString();
      user.personalBio ??=
          u['personal_bio']?.toString() ?? u['personalBio']?.toString();
      return user;
    }).toList();
    for (var i = 0; i < browseUsers.length; i++) {
      final user = browseUsers[i];
      final userMarker = await _createUserMarker(
        user,
        size: 100,
      );

      newMarkers.add(
        Marker(
          markerId: MarkerId('user_${user.profileId ?? i}'),
          position: LatLng(
            user.latitude ?? widget.space.lat ?? 0,
            user.longitude ?? widget.space.lng ?? 0,
          ),
          icon: userMarker,
          onTap: () => _showUserBottomSheet(user),
        ),
      );
    }

    setState(() {
      markers = newMarkers;
      _isLoadingMarkers = false;
    });
  }

  void _showUserBottomSheet(BrowseUser user) {
    final currentUserId = Provider.of<HomeProvider>(context, listen: false)
        .userlocalData
        .userLogin
        ?.id;
    if (currentUserId != null && user.profileId == currentUserId) {
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardBg = isDark ? const Color(0xFF1A2733) : Colors.white;
        final textPrimary = isDark ? Colors.white : LColors.textPrimary;
        final textSecondary = isDark ? const Color(0xFF9DB8C9) : LColors.textSecondary;
        final chipBg = isDark ? const Color(0xFF243040) : const Color(0xFFF3F7F9);
        final chipBorder = isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFE2E8F0);

        final occupation = user.currentRole ?? '';
        final company = user.companyName ?? '';
        final roleCompanyText = [
          if (occupation.isNotEmpty) occupation,
          if (company.isNotEmpty) company,
        ].join(' @ ');

        final industryText = (user.industry != null && user.industry!.isNotEmpty)
            ? user.industry!.join(', ')
            : '';

        final initials = (user.name?.isNotEmpty == true)
            ? (user.name!.trim().split(RegExp(r'\s+')).map((e) => e[0]).take(2).join().toUpperCase())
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
                          child: (user.profilePic?.isNotEmpty == true)
                              ? GlideImage(
                                  user.profilePic!,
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
                                user.name ?? '',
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
                            if (user.isPremium == 1) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.verified_rounded,
                                  size: 16, color: LColors.teal),
                            ],
                            const SizedBox(width: 8),
                            Consumer<WishlistProvider>(
                              builder: (context, wishlistProvider, _) {
                                final isWishlisted = wishlistProvider
                                    .isInWishlist(user.profileId ?? 0);
                                return GestureDetector(
                                  onTap: () => wishlistProvider
                                      .toggleWishlist(user.profileId ?? 0),
                                  child: Icon(
                                    isWishlisted
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 20,
                                    color: isWishlisted
                                        ? Colors.red
                                        : (isDark ? Colors.white70 : Colors.black54),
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
                      const Icon(Icons.location_on_rounded, size: 16, color: LColors.teal),
                      const SizedBox(height: 3),
                      Text(
                        user.distanceKm != null
                            ? "${user.distanceKm!.toStringAsFixed(1)} km"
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
                Container(width: 1, height: 16, color: isDark ? Colors.white12 : const Color(0xFFCBD5E1)),
                Expanded(
                  child: Column(
                    children: [
                      const Icon(Icons.people_alt_rounded, size: 16, color: LColors.teal),
                      const SizedBox(height: 3),
                      Text(
                        user.mutualConnections != null && user.mutualConnections! > 0
                            ? "${user.mutualConnections} Connections"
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
                Container(width: 1, height: 16, color: isDark ? Colors.white12 : const Color(0xFFCBD5E1)),
                Expanded(
                  child: Column(
                    children: [
                      const Icon(Icons.work_history_rounded, size: 16, color: LColors.teal),
                      const SizedBox(height: 3),
                      Text(
                        (user.experienceYears != null && user.experienceYears!.trim().isNotEmpty)
                            ? (user.experienceYears!.toLowerCase().contains('yr')
                                ? user.experienceYears!
                                : "${user.experienceYears} Yrs Exp")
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

          if ((user.profileBio?.isNotEmpty == true) || (user.personalBio?.isNotEmpty == true)) ...[
            const SizedBox(height: 14),
            // Bio Preview
            Text(
              user.profileBio?.isNotEmpty == true
                  ? user.profileBio!
                  : user.personalBio!,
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
                  title: AppLocalizations.of(context)?.translate("Preview") ?? "Preview",
                  titleFontSize: 13,
                  titleColor: isDark ? Colors.white : LColors.tealDark,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      UserProfilePage.profilePageRoute,
                      arguments: {
                        "profileId": user.profileId?.toString(),
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: user.connectionStatus == 'accepted'
                    ? MainButton(
                        radius: 100,
                        bgColor: LColors.teal,
                        title: AppLocalizations.of(context)?.translate("Message") ?? "Message",
                        titleFontSize: 13,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChattingPage(
                                proPic: user.profilePic ?? "",
                                otherUserId: user.profileId?.toString() ?? "",
                                resiverUseremail: user.name ?? "",
                                receiverName: user.name ?? 'Unknown User',
                              ),
                            ),
                          );
                        },
                      )
                    : user.connectionStatus == 'pending'
                        ? MainButton(
                            radius: 100,
                            bgColor: Colors.grey,
                            title: AppLocalizations.of(context)?.translate("Pending") ?? "Pending",
                            titleFontSize: 13,
                            onTap: () {
                              SnackbarHelper.showInfo(
                                context,
                                AppLocalizations.of(context)
                                        ?.translate("Connection request is pending") ??
                                    "Connection request is pending",
                              );
                            },
                          )
                        : MainButton(
                            radius: 100,
                            bgColor: LColors.teal,
                            iconpath: "assets/icons/ic_add.svg",
                            title: AppLocalizations.of(context)?.translate("Connect") ?? "Connect",
                            titleFontSize: 13,
                            iconSize: 14,
                            onTap: () {
                              showConnectBottomSheet(
                                context,
                                user.toUserProfileData(),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void showConnectBottomSheet(BuildContext context, UserProfileData user) {
    showConnectionRequestBottomSheet(
      context: context,
      userId: user.profileId.toString(),
      userName: user.profileName ?? '',
      userProfilePic: user.profileImages?.isNotEmpty == true ? user.profileImages!.first : null,
      userRole: user.currentRole,
      onResult: (success) {
        if (success && context.mounted) {
          Navigator.pop(context); // Close user preview sheet (since note sheet was popped by helper)
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spaceLat = widget.space.lat ?? 0;
    final spaceLng = widget.space.lng ?? 0;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: LatLng(spaceLat, spaceLng),
              zoom: 18,
            ),
            markers: markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            onMapCreated: (controller) {
              mapController = controller;
              // Set custom map style for dark mode
              if (isDark) {
                controller.setMapStyle(_darkMapStyle);
              }
            },
          ),

          // Top bar with back button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1A2733) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        color: isDark ? Colors.white : LColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1A2733) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.location_on,
                              color: LColors.teal, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.space.title ?? 'Space',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color:
                                    isDark ? Colors.white : LColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: LColors.teal.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${widget.users.length} people',
                              style: TextStyle(
                                fontSize: 12,
                                color: LColors.teal,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Loading indicator
          if (_isLoadingMarkers)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(color: LColors.teal),
              ),
            ),

          // Bottom card with space info
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A2733) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFE2E8F0),
                  width: 1,
                ),
                boxShadow: LShadows.card,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF243040) : const Color(0xFFE8F4F6),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark ? Colors.white.withOpacity(0.12) : const Color(0xFFBFE0E5),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(Icons.location_on_rounded, color: LColors.teal, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.space.title ?? 'Space',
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
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF243040) : const Color(0xFFE8F4F6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFBFE0E5),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                widget.space.spaceType?.name ?? 'Space',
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
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF243040) : const Color(0xFFF3F7F9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildBottomStat(
                            Icons.people_alt_rounded,
                            '${widget.users.length}',
                            'Inside',
                            isDark,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFCBD5E1),
                        ),
                        Expanded(
                          child: _buildBottomStat(
                            Icons.radio_button_checked,
                            '${widget.space.radiusKm?.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '') ?? '0.1'} km',
                            'Radius',
                            isDark,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFCBD5E1),
                        ),
                        Expanded(
                          child: _buildBottomStat(
                            Icons.access_time_filled_rounded,
                            _formatTime(),
                            'Time',
                            isDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomStat(IconData icon, String value, String label, bool isDark) {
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

  String _formatTime() {
    final start = widget.space.startTime;
    final end = widget.space.endTime;
    if (start == null && end == null) return 'Now';
    if (start != null) {
      final date = DateTime.tryParse(start);
      if (date != null) {
        return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      }
    }
    return '--:--';
  }

  static const String _darkMapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#1d2c4d"
        }
      ]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#8ec3b9"
        }
      ]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [
        {
          "color": "#1a3646"
        }
      ]
    },
    {
      "featureType": "administrative.country",
      "elementType": "geometry.stroke",
      "stylers": [
        {
          "color": "#4b6878"
        }
      ]
    }
  ]
  ''';

  @override
  void dispose() {
    mapController?.dispose();
    super.dispose();
  }
}
