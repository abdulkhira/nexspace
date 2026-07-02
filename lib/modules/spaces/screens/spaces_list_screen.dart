import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/space/space_model.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/modules/spaces/provider/space_provider.dart';
import 'package:nexspace/modules/spaces/screens/space_detail_screen.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/presentation/screens/other/qr/qr_scanner_screen.dart';

class SpacesListScreen extends StatefulWidget {
  static const route = "/spacesList";

  const SpacesListScreen({super.key});

  @override
  State<SpacesListScreen> createState() => _SpacesListScreenState();
}

class _SpacesListScreenState extends State<SpacesListScreen> {
  late SpaceProvider _spaceProvider;
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  String _selectedTab = 'nearby'; // 'nearby', 'active', 'trending'
  String _searchQuery = '';

  // Space Filter Options
  final Set<String> _selectedSpaceTypes = {};
  bool _requireWiFi = false;
  bool _requirePower = false;
  bool _requireDayPass = false;
  bool _requireMeetingRooms = false;
  String _selectedNoiseLevel = 'Any';
  int _minCapacity = 0;

  @override
  void initState() {
    super.initState();
    _spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
    // Defer load to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSpaces();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSpaces() async {
    setState(() => _isLoading = true);

    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final lat = homeProvider.lat;
    final lng = homeProvider.lng;

    await _spaceProvider.fetchSpaces(
      uid: preferences.uid,
      lat: lat,
      lng: lng,
      distanceKm: 50,
      spaceTypes: _selectedSpaceTypes.toList(),
      minCapacity: _minCapacity,
      wifi: _requireWiFi,
      power: _requirePower,
      dayPass: _requireDayPass,
      meetingRooms: _requireMeetingRooms,
      noise: _selectedNoiseLevel,
    );

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final hasActiveFilters = _selectedSpaceTypes.isNotEmpty ||
        _requireWiFi ||
        _requirePower ||
        _requireDayPass ||
        _requireMeetingRooms ||
        _selectedNoiseLevel != 'Any' ||
        _minCapacity > 0;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      appBar: LAppBar(
        title: AppLocalizations.of(context)?.translate('Spaces') ?? 'Spaces',
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.qr_code_scanner_rounded,
              color: LColors.teal,
            ),
            onPressed: () {
              Navigator.pushNamed(
                context,
                QrScannerScreen.route,
                arguments: {'mode': 'join_space'},
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.filter_list_rounded,
              color: hasActiveFilters ? LColors.primary : LColors.teal,
            ),
            onPressed: () => _showSpacesFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)
                        ?.translate('Search spaces...') ??
                    'Search spaces...',
                prefixIcon: const Icon(Icons.search, color: LColors.teal),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: LColors.teal),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor:
                    isDark ? const Color(0xFF1A2733) : const Color(0xFFF2F5F8),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Tabs selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildTabButton('Nearby', 'nearby'),
                const SizedBox(width: 8),
                _buildTabButton('Active', 'active'),
                const SizedBox(width: 8),
                _buildTabButton('Trending', 'trending'),
              ],
            ),
          ),

          _buildActiveFiltersBar(),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadSpaces,
              color: LColors.teal,
              child: Consumer<SpaceProvider>(
                builder: (context, provider, _) {
                  if (_isLoading && provider.spaces.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: LColors.teal),
                    );
                  }

                  if (provider.error != null && provider.spaces.isEmpty) {
                    return _buildEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Something went wrong',
                      subtitle: provider.error!,
                      showRetry: true,
                      onRetry: _loadSpaces,
                    );
                  }

                  final filteredSpaces = _getFilteredSpaces(provider.spaces);

                  if (filteredSpaces.isEmpty) {
                    return _buildEmptyState(
                      icon: Icons.search_off_rounded,
                      title: AppLocalizations.of(context)
                              ?.translate('No spaces found') ??
                          'No spaces found',
                      subtitle: AppLocalizations.of(context)
                              ?.translate('Try using different search terms') ??
                          'Try using different search terms',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredSpaces.length,
                    itemBuilder: (context, index) {
                      final space = filteredSpaces[index];
                      return _buildSpaceCard(context, space);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, String tabValue) {
    final isSelected = _selectedTab == tabValue;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = tabValue;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? LColors.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? LColors.teal : LColors.teal.withOpacity(0.3),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : LColors.teal,
            ),
          ),
        ),
      ),
    );
  }

  List<SpaceModel> _getFilteredSpaces(List<SpaceModel> allSpaces) {
    List<SpaceModel> filtered = allSpaces;

    // Search query filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((space) {
        final title = space.title?.toLowerCase() ?? '';
        final desc = space.description?.toLowerCase() ?? '';
        final loc = space.location?.toLowerCase() ?? '';
        return title.contains(_searchQuery.toLowerCase()) ||
            desc.contains(_searchQuery.toLowerCase()) ||
            loc.contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Tab filters
    if (_selectedTab == 'active') {
      filtered = filtered
          .where((space) => (space.currentUsersCount ?? 0) > 0)
          .toList();
    } else if (_selectedTab == 'trending') {
      // Sort by active users descending
      final List<SpaceModel> sorted = List.from(filtered);
      sorted.sort((a, b) =>
          (b.currentUsersCount ?? 0).compareTo(a.currentUsersCount ?? 0));
      filtered = sorted;
    }

    return filtered;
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
                color:
                    isDark ? const Color(0xFF1A2733) : const Color(0xFFF2F5F8),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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

  Widget _buildSpaceCard(BuildContext context, SpaceModel space) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasBanner = space.banner != null && space.banner!.isNotEmpty;
    final distanceText = space.distanceKm != null
        ? '${space.distanceKm!.toStringAsFixed(1)} km away'
        : 'Distance unknown';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SpaceDetailScreen(spaceId: space.spaceId!),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: isDark ? LColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(LRadius.lg),
          boxShadow: LShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(LRadius.lg),
              ),
              child: hasBanner
                  ? CustomImageView(
                      space.banner!,
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: double.infinity,
                      height: 150,
                      color: LColors.teal.withOpacity(0.1),
                      child: Icon(
                        Icons.location_on,
                        size: 48,
                        color: LColors.teal.withOpacity(0.3),
                      ),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Space Type Badge
                  if (space.spaceType != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: LColors.teal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(LRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (space.spaceType!.icon != null)
                            Icon(
                              _getIconData(space.spaceType!.icon!),
                              size: 14,
                              color: LColors.teal,
                            ),
                          if (space.spaceType!.icon != null)
                            const SizedBox(width: 4),
                          Text(
                            space.spaceType!.name ?? 'Space',
                            style: TextStyle(
                              color: LColors.teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Title
                  Text(
                    space.title ?? 'Unnamed Space',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : LColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Description
                  if (space.description != null &&
                      space.description!.isNotEmpty)
                    Text(
                      space.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: LColors.textSecondary,
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Info Row
                  Row(
                    children: [
                      // Distance
                      Icon(
                        Icons.near_me,
                        size: 14,
                        color: LColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        distanceText,
                        style: TextStyle(
                          fontSize: 12,
                          color: LColors.textSecondary,
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Radius
                      Icon(
                        Icons.radio_button_checked,
                        size: 14,
                        color: LColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${space.radiusKm?.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '') ?? '0.1'} km radius',
                        style: TextStyle(
                          fontSize: 12,
                          color: LColors.textSecondary,
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Active Users
                      Icon(
                        Icons.people,
                        size: 14,
                        color: LColors.teal,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${space.currentUsersCount ?? 0}',
                        style: TextStyle(
                          fontSize: 12,
                          color: LColors.teal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Enter Space Button
                  SizedBox(
                    width: double.infinity,
                    child: LPrimaryButton(
                      label: space.isUserInside == true
                          ? (AppLocalizations.of(context)
                                  ?.translate('Inside') ??
                              'Inside')
                          : (AppLocalizations.of(context)
                                  ?.translate('Enter Space') ??
                              'Enter Space'),
                      icon: space.isUserInside == true
                          ? Icons.check_circle
                          : Icons.login,
                      onTap: () {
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
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'rocket-line':
        return Icons.rocket_launch;
      case 'money-dollar-circle-line':
        return Icons.attach_money;
      case 'team-line':
        return Icons.groups;
      case 'coffee-line':
        return Icons.coffee;
      case 'building-line':
        return Icons.business;
      case 'graduation-cap-line':
        return Icons.school;
      case 'presentation-line':
        return Icons.present_to_all;
      case 'code-box-line':
        return Icons.code;
      case 'palette-line':
        return Icons.palette;
      case 'restaurant-line':
        return Icons.restaurant;
      default:
        return Icons.location_on;
    }
  }

  Widget _buildActiveFiltersBar() {
    final activeFilters = <String>[];
    if (_selectedSpaceTypes.isNotEmpty) {
      activeFilters.addAll(_selectedSpaceTypes);
    }
    if (_minCapacity > 0) {
      activeFilters.add('Min Cap: $_minCapacity+');
    }
    if (_requireWiFi) activeFilters.add('WiFi 📶');
    if (_requirePower) activeFilters.add('Power 🔌');
    if (_requireDayPass) activeFilters.add('Day Pass 🎫');
    if (_requireMeetingRooms) activeFilters.add('Meeting Rooms 👥');
    if (_selectedNoiseLevel != 'Any')
      activeFilters.add('Noise: $_selectedNoiseLevel');

    if (activeFilters.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: activeFilters.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: LColors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: LColors.teal.withOpacity(0.2)),
                  ),
                  child: Center(
                    child: Text(
                      activeFilters[index],
                      style: const TextStyle(
                        color: LColors.teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedSpaceTypes.clear();
                _minCapacity = 0;
                _requireWiFi = false;
                _requirePower = false;
                _requireDayPass = false;
                _requireMeetingRooms = false;
                _selectedNoiseLevel = 'Any';
              });
              _loadSpaces();
            },
            child: const Text(
              'Clear All',
              style: TextStyle(
                color: Colors.orange,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSpacesFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final provider = Provider.of<SpaceProvider>(context, listen: false);
            final availableTypes = provider.allSpaceTypes;

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111E28) : Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          'Filter Spaces',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              _selectedSpaceTypes.clear();
                              _minCapacity = 0;
                              _requireWiFi = false;
                              _requirePower = false;
                              _requireDayPass = false;
                              _requireMeetingRooms = false;
                              _selectedNoiseLevel = 'Any';
                            });
                          },
                          child: const Text('Reset',
                              style: TextStyle(color: Colors.orange)),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Content
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        // Space Types Selection
                        const Text(
                          'Space Type',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: availableTypes.map((type) {
                            final isSelected =
                                _selectedSpaceTypes.contains(type);
                            return FilterChip(
                              label: Text(type),
                              selected: isSelected,
                              onSelected: (selected) {
                                setSheetState(() {
                                  if (selected) {
                                    _selectedSpaceTypes.add(type);
                                  } else {
                                    _selectedSpaceTypes.remove(type);
                                  }
                                });
                              },
                              selectedColor: LColors.teal.withOpacity(0.2),
                              checkmarkColor: LColors.teal,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? LColors.teal
                                    : (isDark
                                        ? Colors.white70
                                        : Colors.black87),
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),

                        // Capacity Slider
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Minimum Capacity',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              _minCapacity == 0
                                  ? 'Any'
                                  : '$_minCapacity+ seats',
                              style: const TextStyle(
                                  color: LColors.teal,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Slider(
                          value: _minCapacity.toDouble(),
                          min: 0,
                          max: 150,
                          divisions: 15,
                          activeColor: LColors.teal,
                          inactiveColor: LColors.teal.withOpacity(0.2),
                          onChanged: (val) {
                            setSheetState(() {
                              _minCapacity = val.round();
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // Amenities Switches
                        const Text(
                          'Amenities & Features',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _buildSwitchTile(
                          icon: Icons.wifi,
                          title: 'High-speed Internet (WiFi)',
                          value: _requireWiFi,
                          onChanged: (val) {
                            setSheetState(() => _requireWiFi = val);
                          },
                        ),
                        _buildSwitchTile(
                          icon: Icons.power,
                          title: 'Power Outlets (Charging)',
                          value: _requirePower,
                          onChanged: (val) {
                            setSheetState(() => _requirePower = val);
                          },
                        ),
                        _buildSwitchTile(
                          icon: Icons.card_membership,
                          title: 'Day Pass Available',
                          value: _requireDayPass,
                          onChanged: (val) {
                            setSheetState(() => _requireDayPass = val);
                          },
                        ),
                        _buildSwitchTile(
                          icon: Icons.meeting_room,
                          title: 'Meeting Rooms',
                          value: _requireMeetingRooms,
                          onChanged: (val) {
                            setSheetState(() => _requireMeetingRooms = val);
                          },
                        ),
                        const SizedBox(height: 24),

                        // Noise Level
                        const Text(
                          'Noise Level Preference',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children:
                              ['Any', 'Quiet', 'Moderate', 'Lively'].map((level) {
                            final isSelected = _selectedNoiseLevel == level;
                            return Expanded(
                              child: Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Text(level,
                                      style: const TextStyle(fontSize: 12)),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setSheetState(() {
                                        _selectedNoiseLevel = level;
                                      });
                                    }
                                  },
                                  selectedColor: LColors.teal.withOpacity(0.2),
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? LColors.teal
                                        : (isDark
                                            ? Colors.white70
                                            : Colors.black87),
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  // Apply Button
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      child: LPrimaryButton(
                        label: 'Apply Filters',
                        icon: Icons.filter_list,
                        onTap: () {
                          setState(() {});
                          _loadSpaces();
                          Navigator.pop(context);
                        },
                      ),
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

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: LColors.teal, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      value: value,
      onChanged: onChanged,
      activeColor: LColors.teal,
      contentPadding: EdgeInsets.zero,
    );
  }
}
