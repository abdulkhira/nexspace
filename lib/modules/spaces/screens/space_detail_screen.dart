import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/space/space_model.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/modules/spaces/provider/space_provider.dart';
import 'package:nexspace/modules/spaces/screens/space_people_map_screen.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/modules/spaces/screens/event_seating_screen.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:url_launcher/url_launcher.dart';

class SpaceDetailScreen extends StatefulWidget {
  final int spaceId;
  final String? qrSource;
  static const String route = "/spaceDetail";
  
  const SpaceDetailScreen({super.key, required this.spaceId, this.qrSource});

  @override
  State<SpaceDetailScreen> createState() => _SpaceDetailScreenState();
}

class _SpaceDetailScreenState extends State<SpaceDetailScreen> {
  late SpaceProvider _spaceProvider;
  bool _isEntering = false;
  late ScrollController _scrollController;
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_scrollListener);
    _spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
    // Defer load to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSpaceDetails();
    });
  }

  void _scrollListener() {
    if (!mounted) return;
    final topPadding = MediaQuery.of(context).padding.top;
    final threshold = 250 - kToolbarHeight - topPadding;
    if (_scrollController.hasClients && _scrollController.offset > threshold) {
      if (!_showTitle) {
        setState(() {
          _showTitle = true;
        });
      }
    } else {
      if (_showTitle) {
        setState(() {
          _showTitle = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSpaceDetails() async {
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final lat = homeProvider.lat;
    final lng = homeProvider.lng;
    
    await _spaceProvider.getSpaceDetails(
      uid: preferences.uid,
      spaceId: widget.spaceId,
      lat: lat,
      lng: lng,
    );
  }

  Future<void> _enterSpace() async {
    setState(() => _isEntering = true);
    
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final lat = homeProvider.lat;
    final lng = homeProvider.lng;
    
    // Check access first
    final accessResult = await _spaceProvider.checkSpaceAccess(
      uid: preferences.uid,
      spaceId: widget.spaceId,
      lat: lat,
      lng: lng,
    );
    
    if (!accessResult['canEnter']) {
      setState(() => _isEntering = false);
      _showDistanceError(accessResult['message']);
      return;
    }
    
    // Enter space
    final success = await _spaceProvider.enterSpace(
      uid: preferences.uid,
      spaceId: widget.spaceId,
      lat: lat,
      lng: lng,
    );
    
    setState(() => _isEntering = false);
    
    if (success) {
      if (widget.qrSource == 'in_app_qr_scan') {
        AnalyticsService.logSpaceEnteredFromQr(
          preferences.uid,
          widget.spaceId.toString(),
        );
      }
      _showWelcomeAnimation();
    } else {
      SnackbarHelper.showError(context, 'Failed to enter space. Please try again.');
    }
  }

  void _showDistanceError(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Too Far Away'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showWelcomeAnimation() {
    final space = _spaceProvider.selectedSpace;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.celebration,
              size: 64,
              color: LColors.teal,
            ),
            const SizedBox(height: 16),
            Text(
              'Welcome to ${space?.title ?? 'Space'}!',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'You can now discover and connect with people inside this space.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _goToPeopleInSpace();
            },
            child: const Text('See People'),
          ),
        ],
      ),
    );
  }

  Future<void> _goToPeopleInSpace() async {
    final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
    final space = spaceProvider.selectedSpace;
    
    if (space == null) return;
    
    // Fetch users in space
    final usersData = await spaceProvider.getUsersInSpace(
      uid: preferences.uid,
      spaceId: widget.spaceId,
    );
    
    final users = usersData?['Users'] as List<dynamic>? ?? [];
    
    if (!mounted) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SpacePeopleMapScreen(
          space: space,
          users: users.cast<Map<String, dynamic>>(),
        ),
      ),
    );
  }

  Future<void> _exitSpace() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exit Space?'),
        content: const Text('You will no longer be visible to people inside this space.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Exit', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      final success = await _spaceProvider.exitSpace(
        uid: preferences.uid,
        spaceId: widget.spaceId,
      );
      
      if (success) {
        SnackbarHelper.showSuccess(context, 'You have left the space.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      body: Consumer<SpaceProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: LColors.teal),
            );
          }
          
          final space = provider.selectedSpace;
          if (space == null) {
            final errorMsg = provider.error;
            return _buildEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Space not found',
              subtitle: errorMsg ?? 'The space you\'re looking for doesn\'t exist or has been removed.',
              showRetry: true,
              onRetry: _loadSpaceDetails,
            );
          }
          
          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              // App Bar with Banner
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: isDark ? const Color(0xFF111E28) : Colors.white,
                surfaceTintColor: Colors.transparent,
                elevation: _showTitle ? 1.0 : 0.0,
                centerTitle: false,
                leadingWidth: 70,
                leading: Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _showTitle
                            ? (isDark ? Colors.white.withOpacity(0.08) : LColors.chipBg)
                            : (isDark ? Colors.black.withOpacity(0.4) : Colors.white.withOpacity(0.7)),
                        borderRadius: BorderRadius.circular(LRadius.sm),
                        border: Border.all(
                          color: _showTitle
                              ? (isDark ? Colors.white.withOpacity(0.10) : LColors.chipBorder)
                              : Colors.transparent,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: _showTitle
                            ? (isDark ? Colors.white : LColors.textPrimary)
                            : (isDark ? Colors.white : LColors.teal),
                      ),
                    ),
                  ),
                ),
                title: AnimatedOpacity(
                  opacity: _showTitle ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    space.title ?? '',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : LColors.textPrimary,
                      fontFamily: 'Satoshi-Bold',
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: space.banner != null && space.banner!.isNotEmpty
                      ? CustomImageView(
                          space.banner!,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: LColors.teal.withOpacity(0.1),
                          child: Icon(
                            Icons.location_on,
                            size: 80,
                            color: LColors.teal.withOpacity(0.3),
                          ),
                        ),
                ),
              ),
              
              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Space Type Badge
                      if (space.spaceType != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: LColors.teal.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(LRadius.pill),
                          ),
                          child: Text(
                            space.spaceType!.name ?? 'Space',
                            style: TextStyle(
                              color: LColors.teal,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      
                      const SizedBox(height: 16),
                      
                      // Title
                      Text(
                        space.title ?? 'Unnamed Space',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : LColors.textPrimary,
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Stats Row - Flexible width
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: _buildStat(
                              Icons.people,
                              '${space.currentUsersCount ?? 0}',
                              'Inside',
                            ),
                          ),
                          Expanded(
                            child: _buildStat(
                              Icons.radio_button_checked,
                              '${space.radiusKm?.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '') ?? '0.1'} km',
                              'Radius',
                            ),
                          ),
                          if (space.distanceKm != null)
                            Expanded(
                              child: _buildStat(
                                Icons.near_me,
                                '${space.distanceKm!.toStringAsFixed(1)}km',
                                'Away',
                              ),
                            ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Description
                      if (space.description != null && space.description!.isNotEmpty) ...[
                        Text(
                          'About',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : LColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          space.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: LColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Dynamic Fields (Onboarding Specs)
                      _buildDynamicFieldsSection(space, isDark),

                      // Location
                      if (space.location != null && space.location!.isNotEmpty) ...[
                        Text(
                          'Location',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : LColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            final latitude = space.lat;
                            final longitude = space.lng;
                            final address = space.location;
                            Uri mapUri;
                            if (latitude != null && longitude != null) {
                              mapUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$latitude,$longitude");
                            } else if (address != null && address.isNotEmpty) {
                              mapUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}");
                            } else {
                              return;
                            }
                            try {
                              if (await canLaunchUrl(mapUri)) {
                                await launchUrl(mapUri, mode: LaunchMode.externalApplication);
                              } else {
                                if (context.mounted) {
                                  SnackbarHelper.showError(context, "Could not open map application.");
                                }
                              }
                            } catch (e) {
                              if (context.mounted) {
                                SnackbarHelper.showError(context, "Error opening map: $e");
                              }
                            }
                          },
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 18,
                                color: LColors.teal,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  space.location!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: LColors.textSecondary,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Time
                      if (space.startTime != null || space.endTime != null) ...[
                        Text(
                          'Time',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : LColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 18,
                              color: LColors.teal,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatTime(space.startTime, space.endTime),
                              style: TextStyle(
                                fontSize: 14,
                                color: LColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                      
                      // Book Seats Button (If Event Space)
                      if (space.spaceType?.name?.toLowerCase().contains('event') == true ||
                          [2, 3, 4, 8, 9, 10].contains(space.spaceType?.id)) ...[
                        MainButton(
                          title: 'Book Event Seats',
                          bgColor: const Color(0xFFFF9800),
                          titleColor: Colors.white,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EventSeatingScreen(
                                  spaceId: space.spaceId!,
                                  spaceTitle: space.title,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Enter / Exit Button
                      if (space.isUserInside == true) ...[
                        // User is inside - show Exit and View People buttons
                        MainButton(
                          title: 'View People Inside',
                          bgColor: LColors.teal,
                          titleColor: Colors.white,
                          onTap: _goToPeopleInSpace,
                        ),
                        const SizedBox(height: 12),
                        MainButton(
                          title: 'Exit Space',
                          bgColor: Colors.transparent,
                          titleColor: Colors.red,
                          onTap: _exitSpace,
                        ),
                      ] else ...[
                        // User is outside - show Enter button
                        MainButton(
                          title: _isEntering ? 'Entering...' : 'Enter Space',
                          bgColor: LColors.teal,
                          titleColor: Colors.white,
                          onTap: _isEntering ? null : _enterSpace,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You must be within ${space.radiusKm?.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '') ?? '0.1'} km to enter',
                          style: TextStyle(
                            fontSize: 12,
                            color: LColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 24, color: LColors.teal),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: LColors.textSecondary,
          ),
        ),
      ],
    );
  }

  String _formatTime(String? start, String? end) {
    if (start == null && end == null) return 'Ongoing';
    
    String formatDate(String? dateStr) {
      if (dateStr == null) return '';
      try {
        final date = DateTime.parse(dateStr);
        return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      } catch (e) {
        return dateStr;
      }
    }
    
    if (start != null && end == null) return formatDate(start);
    if (start == null && end != null) return formatDate(end);
    return '${formatDate(start)} - ${formatDate(end)}';
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showRetry = false,
    VoidCallback? onRetry,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A2733) : const Color(0xFFF2F5F8),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                icon,
                size: 48,
                color: LColors.teal.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0D1B26),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: LColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (showRetry && onRetry != null) ...[
              const SizedBox(height: 24),
              GestureDetector(
                onTap: onRetry,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: LColors.teal,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: LColors.teal.withOpacity(0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.refresh, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'Retry',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicFieldsSection(SpaceModel space, bool isDark) {
    final fields = space.dynamicFields;
    if (fields == null || fields.isEmpty) return const SizedBox.shrink();

    final typeName = space.spaceType?.name?.toLowerCase() ?? '';
    
    // Decide title and icon based on space type
    String sectionTitle = 'About the Space';
    IconData sectionIcon = Icons.info_outline;
    
    if (typeName.contains('cafe')) {
      sectionTitle = 'Café Details';
      sectionIcon = Icons.local_cafe_outlined;
    } else if (typeName.contains('coworking') || typeName.contains('co-working')) {
      sectionTitle = 'Workspace Amenities';
      sectionIcon = Icons.business_center_outlined;
    } else if (typeName.contains('event') || typeName.contains('meetup') || typeName.contains('conference')) {
      sectionTitle = 'Event & Meetup Details';
      sectionIcon = Icons.event_note_outlined;
    }

    // Build key-value item widgets
    List<Widget> items = [];
    
    fields.forEach((key, value) {
      if (value == null || value.toString().trim().isEmpty) return;
      
      // Format the key to readable title (e.g. 'wifi_available' -> 'WiFi Available')
      final title = key.split('_').map((word) {
        if (word.isEmpty) return '';
        if (word.toLowerCase() == 'wifi') return 'WiFi';
        return word[0].toUpperCase() + word.substring(1);
      }).join(' ');

      IconData itemIcon = Icons.check_circle_outline;
      String valueStr = value.toString();

      // Map specific keys to icons for a premium UI feel
      final keyLower = key.toLowerCase();
      if (keyLower.contains('wifi')) {
        itemIcon = Icons.wifi;
        valueStr = value == true || value.toString() == '1' ? 'Available' : 'Not Available';
      } else if (keyLower.contains('power') || keyLower.contains('outlet')) {
        itemIcon = Icons.power;
        valueStr = value == true || value.toString() == '1' ? 'Available' : 'Not Available';
      } else if (keyLower.contains('capacity') || keyLower.contains('seats')) {
        itemIcon = Icons.people_outline;
      } else if (keyLower.contains('noise')) {
        itemIcon = Icons.volume_up_outlined;
      } else if (keyLower.contains('spend')) {
        itemIcon = Icons.payments_outlined;
      } else if (keyLower.contains('speed')) {
        itemIcon = Icons.speed;
      } else if (keyLower.contains('cabin')) {
        itemIcon = Icons.meeting_room_outlined;
        valueStr = value == true || value.toString() == '1' ? 'Yes' : 'No';
      } else if (keyLower.contains('organizer')) {
        itemIcon = Icons.person_outline;
      } else if (keyLower.contains('sponsor')) {
        itemIcon = Icons.star_border;
      } else if (keyLower.contains('ticket')) {
        itemIcon = Icons.local_activity_outlined;
      } else if (keyLower.contains('networking') || keyLower.contains('collab')) {
        itemIcon = Icons.handshake_outlined;
        valueStr = value == true || value.toString() == '1' ? 'Yes' : 'No';
      } else if (keyLower.contains('room')) {
        itemIcon = Icons.meeting_room;
        valueStr = value == true || value.toString() == '1' ? 'Yes' : 'No';
      } else if (keyLower.contains('pass') || keyLower.contains('plan')) {
        itemIcon = Icons.card_membership_outlined;
        valueStr = value == true || value.toString() == '1' ? 'Yes' : 'No';
      } else if (keyLower.contains('date')) {
        itemIcon = Icons.calendar_today_outlined;
        try {
          final dt = DateTime.parse(value.toString());
          valueStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
        } catch (_) {}
      }

      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: LColors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(itemIcon, size: 18, color: LColors.teal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : LColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      valueStr,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : LColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });

    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2E3D) : const Color(0xFFF4F7F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.04),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(sectionIcon, color: LColors.teal, size: 20),
              const SizedBox(width: 8),
              Text(
                sectionTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : LColors.textPrimary,
                ),
              ),
            ],
          ),
          const Divider(height: 24, thickness: 1),
          ...items,
        ],
      ),
    );
  }
}
