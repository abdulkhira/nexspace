import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';

/// Shows inline Home Filters modal bottom sheet with all options in the same sheet.
void showInlineHomeFiltersSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _InlineHomeFiltersSheet(),
  );
}

class _InlineHomeFiltersSheet extends StatefulWidget {
  const _InlineHomeFiltersSheet();

  @override
  State<_InlineHomeFiltersSheet> createState() => _InlineHomeFiltersSheetState();
}

class _InlineHomeFiltersSheetState extends State<_InlineHomeFiltersSheet> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _currentCategory = '';

  final List<String> _categories = [
    'Location',
    'Age', 
    'Gender',
    'Industry',
    'Seniority',
    'Skills',
    'Languages',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle Bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[600]
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          _buildHeader(context),
          
          // Content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildMainCategories(context),
                _buildLocationFilter(context),
                _buildAgeFilter(context),
                _buildGenderFilter(context),
                _buildIndustryFilter(context),
                _buildSeniorityFilter(context),
                _buildSkillsFilter(context),
                _buildLanguagesFilter(context),
              ],
            ),
          ),

          // Footer Actions
          _buildFooterActions(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    final hasActiveFilters = _hasActiveFilters(cubit);
    final isMainPage = _currentPage == 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        children: [
          if (!isMainPage)
            GestureDetector(
              onTap: _goBack,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.arrow_back_ios,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black87,
                  size: 18,
                ),
              ),
            ),
          if (!isMainPage) const SizedBox(width: 12),
          
          Expanded(
            child: Text(
              isMainPage ? 'Filters' : _currentCategory,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black87,
              ),
            ),
          ),
          
          if (isMainPage && hasActiveFilters)
            GestureDetector(
              onTap: _clearAllFilters,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: LColors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Clear All',
                  style: TextStyle(
                    color: LColors.teal,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMainCategories(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      children: [
        _buildFilterCategory(context, 'Location', Icons.location_on_outlined, 
          _getLocationSubtitle(context), 'location', LColors.teal),
        const SizedBox(height: 4),
        _buildFilterCategory(context, 'Age', Icons.cake_outlined, 
          _getAgeSubtitle(context), 'age', const Color(0xFFFF9800)),
        const SizedBox(height: 4),
        _buildFilterCategory(context, 'Gender', Icons.person_outline, 
          _getGenderSubtitle(context), 'gender', const Color(0xFF9C27B0)),
        const SizedBox(height: 4),
        _buildFilterCategory(context, 'Industry', Icons.business_center_outlined, 
          _getIndustrySubtitle(context), 'industry', const Color(0xFF2196F3)),
        const SizedBox(height: 4),
        _buildFilterCategory(context, 'Seniority', Icons.trending_up_outlined, 
          _getSenioritySubtitle(context), 'seniority', const Color(0xFF4CAF50)),
        const SizedBox(height: 4),
        _buildFilterCategory(context, 'Skills', Icons.build_outlined, 
          _getSkillsSubtitle(context), 'skills', const Color(0xFFF44336)),
        const SizedBox(height: 4),
        _buildFilterCategory(context, 'Languages', Icons.language_outlined, 
          _getLanguagesSubtitle(context), 'languages', const Color(0xFF3F51B5)),
      ],
    );
  }

  Widget _buildFilterCategory(
    BuildContext context,
    String title,
    IconData icon,
    String subtitle,
    String filterType,
    Color accentColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigateToCategory(filterType),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withOpacity(0.03)
                  : Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.grey[200]!,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Icon Container
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: accentColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Arrow Icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white.withOpacity(0.05)
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[400]
                        : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationFilter(BuildContext context) {
    return _LocationFilterContent(
      onBackPressed: _goBack,
      onApply: _applyFilters,
    );
  }

  Widget _buildAgeFilter(BuildContext context) {
    return _AgeFilterContent(
      onBackPressed: _goBack,
      onApply: _applyFilters,
    );
  }

  Widget _buildGenderFilter(BuildContext context) {
    return _GenderFilterContent(
      onBackPressed: _goBack,
      onApply: _applyFilters,
    );
  }

  Widget _buildIndustryFilter(BuildContext context) {
    return _IndustryFilterContent(
      onBackPressed: _goBack,
      onApply: _applyFilters,
    );
  }

  Widget _buildSeniorityFilter(BuildContext context) {
    return _SeniorityFilterContent(
      onBackPressed: _goBack,
      onApply: _applyFilters,
    );
  }

  Widget _buildSkillsFilter(BuildContext context) {
    return _SkillsFilterContent(
      onBackPressed: _goBack,
      onApply: _applyFilters,
    );
  }

  Widget _buildLanguagesFilter(BuildContext context) {
    return _LanguagesFilterContent(
      onBackPressed: _goBack,
      onApply: _applyFilters,
    );
  }

  Widget _buildFooterActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.08)
                : Colors.grey[200]!,
          ),
        ),
      ),
      child: Row(
        children: [
          // Cancel Button
          Expanded(
            child: Container(
              height: 52,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[100],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[300]
                        : Colors.grey[700],
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Apply Button
          Expanded(
            flex: 2,
            child: Container(
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.read<HomePageCubit>().initforHome(context, forceRefresh: true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: LColors.teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Apply Filters',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToCategory(String filterType) {
    final pageIndex = _categories.indexOf(filterType) + 1;
    setState(() {
      _currentPage = pageIndex;
      _currentCategory = filterType;
    });
    _pageController.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goBack() {
    setState(() {
      _currentPage = 0;
      _currentCategory = '';
    });
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _applyFilters() {
    // Filters are already applied to the cubit in individual components
    _goBack();
  }

  void _clearAllFilters() {
    final cubit = context.read<HomePageCubit>();
    cubit.locationScope = null;
    cubit.distanceKm = null;
    cubit.ageMin = null;
    cubit.ageMax = null;
    cubit.gender = null;
    cubit.industry.clear();
    cubit.seniority.clear();
    cubit.skills.clear();
    cubit.languages.clear();
  }

  String _getLocationSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.locationScope == null) return 'Anywhere';
    switch (cubit.locationScope!) {
      case LocationScope.nearby:
        return 'Within ${cubit.distanceKm?.round() ?? 50} km';
      case LocationScope.city:
        return 'City Wide';
      case LocationScope.country:
        return 'Country Wide';
    }
  }

  String _getAgeSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.ageMin == null && cubit.ageMax == null) return 'All ages';
    if (cubit.ageMin != null && cubit.ageMax != null) {
      return '${cubit.ageMin?.round()} - ${cubit.ageMax?.round()} years';
    }
    if (cubit.ageMin != null) return '${cubit.ageMin?.round()}+ years';
    return 'Up to ${cubit.ageMax?.round()} years';
  }

  String _getGenderSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    return cubit.gender ?? 'All genders';
  }

  String _getIndustrySubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.industry.isEmpty) return 'All industries';
    return cubit.industry.length == 1 ? cubit.industry.first : '${cubit.industry.length} industries';
  }

  String _getSenioritySubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.seniority.isEmpty) return 'All seniority levels';
    return cubit.seniority.length == 1 ? cubit.seniority.first : '${cubit.seniority.length} levels';
  }

  String _getSkillsSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.skills.isEmpty) return 'All skills';
    return cubit.skills.length == 1 ? cubit.skills.first : '${cubit.skills.length} skills';
  }

  String _getLanguagesSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.languages.isEmpty) return 'All languages';
    return cubit.languages.length == 1 ? cubit.languages.first : '${cubit.languages.length} languages';
  }

  bool _hasActiveFilters(HomePageCubit cubit) {
    return cubit.locationScope != null ||
        cubit.distanceKm != null ||
        cubit.ageMin != null ||
        cubit.ageMax != null ||
        (cubit.gender != null && cubit.gender != 'Any') ||
        cubit.industry.isNotEmpty ||
        cubit.seniority.isNotEmpty ||
        cubit.skills.isNotEmpty ||
        cubit.languages.isNotEmpty;
  }
}

// Location Filter Content Widget
class _LocationFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;
  final VoidCallback onApply;

  const _LocationFilterContent({
    required this.onBackPressed,
    required this.onApply,
  });

  @override
  State<_LocationFilterContent> createState() => _LocationFilterContentState();
}

class _LocationFilterContentState extends State<_LocationFilterContent> {
  LocationScope? _selectedScope;
  double _radiusKm = 50;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedScope = cubit.locationScope;
    _radiusKm = cubit.distanceKm ?? 50;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search Radius',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose how far you want to search for profiles',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[400]
                  : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),

          // Location Options
          ...LocationScope.values.map((scope) => _buildLocationOption(scope)),

          // Radius Slider (only for Nearby)
          if (_selectedScope == LocationScope.nearby) ...[
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: LColors.teal.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: LColors.teal.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Distance: ${_radiusKm.round()} km',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: LColors.teal,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: LColors.teal,
                      inactiveTrackColor: LColors.teal.withOpacity(0.2),
                      thumbColor: LColors.teal,
                      overlayColor: LColors.teal.withOpacity(0.2),
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                      trackHeight: 6,
                    ),
                    child: Slider(
                      value: _radiusKm,
                      min: 5,
                      max: 200,
                      divisions: 39,
                      onChanged: (value) {
                        setState(() {
                          _radiusKm = value;
                        });
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('5 km'),
                      Text('200 km'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationOption(LocationScope scope) {
    final isSelected = _selectedScope == scope;
    final accentColor = _getScopeColor(scope);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isSelected ? accentColor.withOpacity(0.05) : 
          Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withOpacity(0.03)
              : Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? accentColor.withOpacity(0.3) : 
            Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.08)
                : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedScope = scope;
            });
            _applyLocationFilter();
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: isSelected ? accentColor.withOpacity(0.1) : 
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey[200],
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _getScopeIcon(scope),
                    color: isSelected ? accentColor : 
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    size: 26,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getScopeTitle(scope),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isSelected ? accentColor : 
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _getScopeSubtitle(scope),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? accentColor : 
                        Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade600
                            : Colors.grey.shade400,
                      width: 2,
                    ),
                    color: isSelected ? accentColor : Colors.transparent,
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getScopeColor(LocationScope scope) {
    switch (scope) {
      case LocationScope.nearby:
        return LColors.teal;
      case LocationScope.city:
        return const Color(0xFF2196F3);
      case LocationScope.country:
        return const Color(0xFF9C27B0);
    }
  }

  IconData _getScopeIcon(LocationScope scope) {
    switch (scope) {
      case LocationScope.nearby:
        return Icons.near_me;
      case LocationScope.city:
        return Icons.location_city;
      case LocationScope.country:
        return Icons.public;
    }
  }

  String _getScopeTitle(LocationScope scope) {
    switch (scope) {
      case LocationScope.nearby:
        return 'Nearby';
      case LocationScope.city:
        return 'City Wide';
      case LocationScope.country:
        return 'Country Wide';
    }
  }

  String _getScopeSubtitle(LocationScope scope) {
    switch (scope) {
      case LocationScope.nearby:
        return 'Search within a specific radius';
      case LocationScope.city:
        return 'Search across your entire city';
      case LocationScope.country:
        return 'Search across the entire country';
    }
  }

  void _applyLocationFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.locationScope = _selectedScope;
    if (_selectedScope == LocationScope.nearby) {
      cubit.distanceKm = _radiusKm;
    } else {
      cubit.distanceKm = null;
    }
  }
}

// Age Filter Content Widget
class _AgeFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;
  final VoidCallback onApply;

  const _AgeFilterContent({
    required this.onBackPressed,
    required this.onApply,
  });

  @override
  State<_AgeFilterContent> createState() => _AgeFilterContentState();
}

class _AgeFilterContentState extends State<_AgeFilterContent> {
  double _minAge = 18;
  double _maxAge = 100;
  bool _useAgeRange = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _minAge = cubit.ageMin?.toDouble() ?? 18;
    _maxAge = cubit.ageMax?.toDouble() ?? 100;
    _useAgeRange = cubit.ageMin != null || cubit.ageMax != null;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toggle Switch
          Row(
            children: [
              Switch(
                value: _useAgeRange,
                onChanged: (value) {
                  setState(() {
                    _useAgeRange = value;
                  });
                  _applyAgeFilter();
                },
                activeColor: LColors.teal,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Enable age filter',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          if (_useAgeRange) ...[
            Text(
              'Age Range',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Age Range Display
            Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFF9800).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${_minAge.round()}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFFFF9800),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'to',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[400]
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                  Text(
                    '${_maxAge.round()}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFFFF9800),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      'years',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[400]
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Min Age Slider
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Minimum Age: ${_minAge.round()}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Slider(
                  value: _minAge,
                  min: 18,
                  max: 80,
                  divisions: 62,
                  activeColor: const Color(0xFFFF9800),
                  onChanged: (value) {
                    setState(() {
                      _minAge = value;
                      if (_minAge > _maxAge) {
                        _maxAge = _minAge;
                      }
                    });
                    _applyAgeFilter();
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Max Age Slider
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Maximum Age: ${_maxAge.round()}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Slider(
                  value: _maxAge,
                  min: 18,
                  max: 100,
                  divisions: 82,
                  activeColor: const Color(0xFFFF9800),
                  onChanged: (value) {
                    setState(() {
                      _maxAge = value;
                      if (_maxAge < _minAge) {
                        _minAge = _maxAge;
                      }
                    });
                    _applyAgeFilter();
                  },
                ),
              ],
            ),
          ] else ...[
            // Disabled state
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.cake_outlined,
                    size: 48,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[600]
                        : Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Age filter is disabled',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enable the toggle to set age preferences',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[500]
                          : Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _applyAgeFilter() {
    final cubit = context.read<HomePageCubit>();
    if (_useAgeRange) {
      cubit.ageMin = _minAge;
      cubit.ageMax = _maxAge;
    } else {
      cubit.ageMin = null;
      cubit.ageMax = null;
    }
  }
}

// Gender Filter Content Widget
class _GenderFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;
  final VoidCallback onApply;

  const _GenderFilterContent({
    required this.onBackPressed,
    required this.onApply,
  });

  @override
  State<_GenderFilterContent> createState() => _GenderFilterContentState();
}

class _GenderFilterContentState extends State<_GenderFilterContent> {
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedGender = cubit.gender;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Show me',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select the gender you want to see in your discovery',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[400]
                  : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),

          // Gender Options
          _buildGenderOption('Any', Icons.people_outline, 'Show all genders'),
          _buildGenderOption('Man', Icons.man_outlined, 'Show men only'),
          _buildGenderOption('Woman', Icons.woman_outlined, 'Show women only'),
          _buildGenderOption('Other', Icons.transgender_outlined, 'Show non-binary genders'),
        ],
      ),
    );
  }

  Widget _buildGenderOption(String gender, IconData icon, String description) {
    final isSelected = _selectedGender == gender || (_selectedGender == null && gender == 'Any');
    final accentColor = const Color(0xFF9C27B0);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? accentColor : Colors.transparent,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withOpacity(0.05)
            : Colors.grey[50],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedGender = gender == 'Any' ? null : gender;
            });
            _applyGenderFilter();
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected ? accentColor.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? accentColor : Theme.of(context).indicatorColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gender,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? accentColor : Theme.of(context).indicatorColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? accentColor : 
                        Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade600
                            : Colors.grey.shade400,
                      width: 2,
                    ),
                    color: isSelected ? accentColor : Colors.transparent,
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _applyGenderFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.gender = _selectedGender;
  }
}

// Industry Filter Content Widget
class _IndustryFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;
  final VoidCallback onApply;

  const _IndustryFilterContent({
    required this.onBackPressed,
    required this.onApply,
  });

  @override
  State<_IndustryFilterContent> createState() => _IndustryFilterContentState();
}

class _IndustryFilterContentState extends State<_IndustryFilterContent> {
  final Set<String> _selectedIndustries = {};
  final List<String> _industries = [
    'Tech / IT 🧑‍💻',
    'Marketing & Sales 📣',
    'Finance 📊',
    'Design / Creative 🎨',
    'Real Estate 🏘️',
    'Legal ⚖️',
    'Healthcare 🩺',
    'Hospitality 🏨',
    'Manufacturing 🏭',
    'Education 📚',
    'Consulting 💼',
    'Media & Entertainment 🎬',
  ];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedIndustries.addAll(cubit.industry);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Selected Count
        if (_selectedIndustries.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            color: const Color(0xFF2196F3).withOpacity(0.1),
            child: Text(
              '${_selectedIndustries.length} industry${_selectedIndustries.length == 1 ? '' : 'ies'} selected',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF2196F3),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: _industries.length,
            itemBuilder: (context, index) {
              final industry = _industries[index];
              final isSelected = _selectedIndustries.contains(industry);
              final industryParts = industry.split(' ');
              final cleanTitle = industryParts.length > 1
                  ? industryParts.sublist(0, industryParts.length - 1).join(' ')
                  : industry;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? const Color(0xFF2196F3) : Colors.transparent,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[50],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedIndustries.remove(industry);
                        } else {
                          _selectedIndustries.add(industry);
                        }
                      });
                      _applyIndustryFilter();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Text(
                            industry.split(' ').last,
                            style: TextStyle(
                              fontSize: 18,
                              color: isSelected ? const Color(0xFF2196F3) : Theme.of(context).indicatorColor,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              cleanTitle,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isSelected ? const Color(0xFF2196F3) : Theme.of(context).indicatorColor,
                              ),
                            ),
                          ),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? const Color(0xFF2196F3) : 
                                  Theme.of(context).brightness == Brightness.dark
                                      ? Colors.grey.shade600
                                      : Colors.grey.shade400,
                                width: 2,
                              ),
                              color: isSelected ? const Color(0xFF2196F3) : Colors.transparent,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _applyIndustryFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.industry.clear();
    cubit.industry.addAll(_selectedIndustries);
  }
}

// Seniority Filter Content Widget
class _SeniorityFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;
  final VoidCallback onApply;

  const _SeniorityFilterContent({
    required this.onBackPressed,
    required this.onApply,
  });

  @override
  State<_SeniorityFilterContent> createState() => _SeniorityFilterContentState();
}

class _SeniorityFilterContentState extends State<_SeniorityFilterContent> {
  final Set<String> _selectedSeniority = {};
  final List<String> _seniorityLevels = [
    '0-2 years',
    '3-5 years',
    '6-10 years',
    '11-15 years',
    '15+ years',
  ];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedSeniority.addAll(cubit.seniority);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header Info
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withOpacity(0.05)
              : const Color(0xFF4CAF50).withOpacity(0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Experience Level',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select the experience levels you\'re interested in',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[300]
                      : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),

        // Selected Count
        if (_selectedSeniority.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            color: const Color(0xFF4CAF50).withOpacity(0.1),
            child: Text(
              '${_selectedSeniority.length} level${_selectedSeniority.length == 1 ? '' : 's'} selected',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF4CAF50),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: _seniorityLevels.length,
            itemBuilder: (context, index) {
              final seniority = _seniorityLevels[index];
              final isSelected = _selectedSeniority.contains(seniority);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? const Color(0xFF4CAF50) : Colors.transparent,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[50],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedSeniority.remove(seniority);
                        } else {
                          _selectedSeniority.add(seniority);
                        }
                      });
                      _applySeniorityFilter();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _getSeniorityIcon(seniority),
                              color: isSelected ? const Color(0xFF4CAF50) : Theme.of(context).indicatorColor,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  seniority,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? const Color(0xFF4CAF50) : Theme.of(context).indicatorColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _getSeniorityDescription(seniority),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).brightness == Brightness.dark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? const Color(0xFF4CAF50) : 
                                  Theme.of(context).brightness == Brightness.dark
                                      ? Colors.grey.shade600
                                      : Colors.grey.shade400,
                                width: 2,
                              ),
                              color: isSelected ? const Color(0xFF4CAF50) : Colors.transparent,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _getSeniorityIcon(String seniority) {
    switch (seniority) {
      case '0-2 years':
        return Icons.flight_takeoff_outlined;
      case '3-5 years':
        return Icons.trending_up_outlined;
      case '6-10 years':
        return Icons.trending_up_outlined;
      case '11-15 years':
        return Icons.star_outline;
      case '15+ years':
        return Icons.military_tech_outlined;
      default:
        return Icons.work_outline;
    }
  }

  String _getSeniorityDescription(String seniority) {
    switch (seniority) {
      case '0-2 years':
        return 'Entry level positions';
      case '3-5 years':
        return 'Junior to mid-level';
      case '6-10 years':
        return 'Mid to senior level';
      case '11-15 years':
        return 'Senior to lead level';
      case '15+ years':
        return 'Executive and expert level';
      default:
        return '';
    }
  }

  void _applySeniorityFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.seniority.clear();
    cubit.seniority.addAll(_selectedSeniority);
  }
}

// Skills Filter Content Widget
class _SkillsFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;
  final VoidCallback onApply;

  const _SkillsFilterContent({
    required this.onBackPressed,
    required this.onApply,
  });

  @override
  State<_SkillsFilterContent> createState() => _SkillsFilterContentState();
}

class _SkillsFilterContentState extends State<_SkillsFilterContent> {
  final Set<String> _selectedSkills = {};
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredSkills = [];

  final List<String> _allSkills = [
    'Leadership 👔',
    'Communication 💬',
    'Problem Solving 🧩',
    'Project Management 📋',
    'Data Analysis 📊',
    'Design Thinking 🎨',
    'Strategic Planning 🎯',
    'Team Building 👥',
    'Negotiation 🤝',
    'Public Speaking 🎤',
    'Coding 💻',
    'Marketing 📢',
    'Sales 💰',
    'Writing ✍️',
    'Research 🔬',
  ];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedSkills.addAll(cubit.skills);
    _filteredSkills = List.from(_allSkills);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      final query = _searchController.text.toLowerCase();
      if (query.isEmpty) {
        _filteredSkills = List.from(_allSkills);
      } else {
        _filteredSkills = _allSkills
            .where((skill) => skill.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(24),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search skills...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[700]!
                      : Colors.grey[300]!,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFF44336)),
              ),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey[50],
            ),
          ),
        ),

        // Selected Count
        if (_selectedSkills.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            color: const Color(0xFFF44336).withOpacity(0.1),
            child: Text(
              '${_selectedSkills.length} skill${_selectedSkills.length == 1 ? '' : 's'} selected',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFF44336),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),

        Expanded(
          child: _filteredSkills.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[600]
                            : Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No skills found',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _filteredSkills.length,
                    itemBuilder: (context, index) {
                      final skill = _filteredSkills[index];
                      final isSelected = _selectedSkills.contains(skill);
                      final skillParts = skill.split(' ');
                      final cleanTitle = skillParts.length > 1
                          ? skillParts.sublist(0, skillParts.length - 1).join(' ')
                          : skill;
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected ? const Color(0xFFF44336) : Colors.transparent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.grey[50],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  _selectedSkills.remove(skill);
                                } else {
                                  _selectedSkills.add(skill);
                                }
                              });
                              _applySkillsFilter();
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Text(
                                    skill.split(' ').last,
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: isSelected ? const Color(0xFFF44336) : Theme.of(context).indicatorColor,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      cleanTitle,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: isSelected ? const Color(0xFFF44336) : Theme.of(context).indicatorColor,
                                      ),
                                    ),
                                  ),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? const Color(0xFFF44336) : 
                                        Theme.of(context).brightness == Brightness.dark
                                            ? Colors.grey.shade600
                                            : Colors.grey.shade400,
                                      width: 2,
                                    ),
                                    color: isSelected ? const Color(0xFFF44336) : Colors.transparent,
                                  ),
                                  child: isSelected
                                      ? Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _applySkillsFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.skills.clear();
    cubit.skills.addAll(_selectedSkills);
  }
}

// Languages Filter Content Widget
class _LanguagesFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;
  final VoidCallback onApply;

  const _LanguagesFilterContent({
    required this.onBackPressed,
    required this.onApply,
  });

  @override
  State<_LanguagesFilterContent> createState() => _LanguagesFilterContentState();
}

class _LanguagesFilterContentState extends State<_LanguagesFilterContent> {
  final Set<String> _selectedLanguages = {};
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredLanguages = [];

  final List<String> _allLanguages = [
    'English',
    'Spanish',
    'French',
    'German',
    'Mandarin',
    'Japanese',
    'Korean',
    'Portuguese',
    'Russian',
    'Arabic',
    'Hindi',
    'Italian',
    'Dutch',
    'Turkish',
    'Polish',
    'Thai',
    'Vietnamese',
    'Indonesian',
    'Malay',
    'Filipino',
  ];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedLanguages.addAll(cubit.languages);
    _filteredLanguages = List.from(_allLanguages);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      final query = _searchController.text.toLowerCase();
      if (query.isEmpty) {
        _filteredLanguages = List.from(_allLanguages);
      } else {
        _filteredLanguages = _allLanguages
            .where((language) => language.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(24),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search languages...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[700]!
                      : Colors.grey[300]!,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF3F51B5)),
              ),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey[50],
            ),
          ),
        ),

        // Selected Count Banner (remains for count description)
        if (_selectedLanguages.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            color: const Color(0xFF3F51B5).withOpacity(0.1),
            child: Text(
              '${_selectedLanguages.length} language${_selectedLanguages.length == 1 ? '' : 's'} selected',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF3F51B5),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),

        // Visual Indication: Selected Languages chips with Spacing
        if (_selectedLanguages.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
            child: Text(
              'Selected Languages',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).indicatorColor.withOpacity(0.7),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selectedLanguages.map((lang) {
                return Chip(
                  label: Text(
                    '${_getLanguageFlag(lang)} $lang',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  backgroundColor: const Color(0xFF3F51B5),
                  deleteIcon: const Icon(Icons.close, size: 16, color: Colors.white),
                  onDeleted: () {
                    setState(() {
                      _selectedLanguages.remove(lang);
                    });
                    _applyLanguagesFilter();
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Divider(),
          ),
          const SizedBox(height: 16),
        ],

        // Section Title: All Languages / Search Results
        Padding(
          padding: const EdgeInsets.only(left: 24, right: 24, bottom: 12),
          child: Text(
            _searchController.text.isEmpty ? 'All Languages' : 'Search Results',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).indicatorColor.withOpacity(0.7),
            ),
          ),
        ),

        Expanded(
          child: _filteredLanguages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[600]
                            : Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No languages found',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _filteredLanguages.length,
                  itemBuilder: (context, index) {
                    final language = _filteredLanguages[index];
                    final isSelected = _selectedLanguages.contains(language);
                    final flag = _getLanguageFlag(language);
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? const Color(0xFF3F51B5) : Colors.transparent,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey[50],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedLanguages.remove(language);
                              } else {
                                _selectedLanguages.add(language);
                              }
                            });
                            _applyLanguagesFilter();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Text(
                                  flag,
                                  style: const TextStyle(fontSize: 24),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    language,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? const Color(0xFF3F51B5) : Theme.of(context).indicatorColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? const Color(0xFF3F51B5) : 
                                        Theme.of(context).brightness == Brightness.dark
                                            ? Colors.grey.shade600
                                            : Colors.grey.shade400,
                                      width: 2,
                                    ),
                                    color: isSelected ? const Color(0xFF3F51B5) : Colors.transparent,
                                  ),
                                  child: isSelected
                                      ? Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _getLanguageFlag(String language) {
    switch (language) {
      case 'English': return '🇺🇸';
      case 'Spanish': return '🇪🇸';
      case 'French': return '🇫🇷';
      case 'German': return '🇩🇪';
      case 'Mandarin': return '🇨🇳';
      case 'Japanese': return '🇯🇵';
      case 'Korean': return '🇰🇷';
      case 'Portuguese': return '🇵🇹';
      case 'Russian': return '🇷🇺';
      case 'Arabic': return '🇸🇦';
      case 'Hindi': return '🇮🇳';
      case 'Italian': return '🇮🇹';
      case 'Dutch': return '🇳🇱';
      case 'Turkish': return '🇹🇷';
      case 'Polish': return '🇵🇱';
      case 'Thai': return '🇹🇭';
      case 'Vietnamese': return '🇻🇳';
      case 'Indonesian': return '🇮🇩';
      case 'Malay': return '🇲🇾';
      case 'Filipino': return '🇵🇭';
      default: return '🌐';
    }
  }

  void _applyLanguagesFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.languages.clear();
    cubit.languages.addAll(_selectedLanguages);
  }
}
