import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';

/// Shows compact Home Filters modal bottom sheet with clean, minimal design.
void showCompactHomeFiltersSheet(BuildContext context) {
  print('showCompactHomeFiltersSheet called!');
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _CompactHomeFiltersSheet(),
  );
}

class _CompactHomeFiltersSheet extends StatefulWidget {
  const _CompactHomeFiltersSheet();

  @override
  State<_CompactHomeFiltersSheet> createState() => _CompactHomeFiltersSheetState();
}

class _CompactHomeFiltersSheetState extends State<_CompactHomeFiltersSheet> {
  String? _selectedCategory;
  int _currentPage = 0;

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 32,
            height: 3,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[600]
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Compact Header
          _buildCompactHeader(context),
          
          // Content
          Expanded(
            child: _buildCurrentContent(context),
          ),

          // Footer
          _buildCompactFooter(context),
        ],
      ),
    );
  }

  Widget _buildCompactHeader(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    final hasActiveFilters = _hasActiveFilters(cubit);
    final isMainPage = _currentPage == 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (!isMainPage)
            GestureDetector(
              onTap: _goBack,
              child: Icon(
                Icons.arrow_back,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black87,
                size: 20,
              ),
            ),
          if (!isMainPage) const SizedBox(width: 12),
          
          Expanded(
            child: Text(
              isMainPage ? 'Filters' : (_selectedCategory ?? ''),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black87,
              ),
            ),
          ),
          
          if (isMainPage && hasActiveFilters)
            GestureDetector(
              onTap: _clearAllFilters,
              child: Text(
                'Clear',
                style: TextStyle(
                  color: LColors.teal,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentContent(BuildContext context) {
    print('Building content for page: $_currentPage');
    switch (_currentPage) {
      case 0:
        print('Showing categories');
        return _buildCompactCategories(context);
      case 1:
        print('Showing location filter');
        return _buildCompactLocationFilter(context);
      case 2:
        print('Showing age filter');
        return _buildCompactAgeFilter(context);
      case 3:
        print('Showing gender filter');
        return _buildCompactGenderFilter(context);
      case 4:
        print('Showing industry filter');
        return _buildCompactIndustryFilter(context);
      case 5:
        print('Showing seniority filter');
        return _buildCompactSeniorityFilter(context);
      case 6:
        print('Showing skills filter');
        return _buildCompactSkillsFilter(context);
      case 7:
        print('Showing languages filter');
        return _buildCompactLanguagesFilter(context);
      default:
        print('Showing default categories');
        return _buildCompactCategories(context);
    }
  }

  Widget _buildCompactCategories(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        _buildCompactFilterOption(context, 'Location', Icons.location_on_outlined, 
          _getLocationSubtitle(context), 'location'),
        _buildCompactFilterOption(context, 'Age', Icons.cake_outlined, 
          _getAgeSubtitle(context), 'age'),
        _buildCompactFilterOption(context, 'Gender', Icons.person_outline, 
          _getGenderSubtitle(context), 'gender'),
        _buildCompactFilterOption(context, 'Industry', Icons.business_center_outlined, 
          _getIndustrySubtitle(context), 'industry'),
        _buildCompactFilterOption(context, 'Seniority', Icons.trending_up_outlined, 
          _getSenioritySubtitle(context), 'seniority'),
        _buildCompactFilterOption(context, 'Skills', Icons.build_outlined, 
          _getSkillsSubtitle(context), 'skills'),
        _buildCompactFilterOption(context, 'Languages', Icons.language_outlined, 
          _getLanguagesSubtitle(context), 'languages'),
      ],
    );
  }

  Widget _buildCompactFilterOption(
    BuildContext context,
    String title,
    IconData icon,
    String subtitle,
    String filterType,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigateToCategory(filterType),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[800]!
                      : Colors.grey[200]!,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[500]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[500]
                      : Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactLocationFilter(BuildContext context) {
    return _CompactLocationFilterContent(
      onBackPressed: _goBack,
    );
  }

  Widget _buildCompactAgeFilter(BuildContext context) {
    return _CompactAgeFilterContent(
      onBackPressed: _goBack,
    );
  }

  Widget _buildCompactGenderFilter(BuildContext context) {
    return _CompactGenderFilterContent(
      onBackPressed: _goBack,
    );
  }

  Widget _buildCompactIndustryFilter(BuildContext context) {
    return _CompactIndustryFilterContent(
      onBackPressed: _goBack,
    );
  }

  Widget _buildCompactSeniorityFilter(BuildContext context) {
    return _CompactSeniorityFilterContent(
      onBackPressed: _goBack,
    );
  }

  Widget _buildCompactSkillsFilter(BuildContext context) {
    return _CompactSkillsFilterContent(
      onBackPressed: _goBack,
    );
  }

  Widget _buildCompactLanguagesFilter(BuildContext context) {
    return _CompactLanguagesFilterContent(
      onBackPressed: _goBack,
    );
  }

  Widget _buildCompactFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey[800]!
                : Colors.grey[200]!,
          ),
        ),
      ),
      child: Row(
        children: [
          // Cancel
          Expanded(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[300]
                      : Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          
          // Apply
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<HomePageCubit>().initforHome(context, forceRefresh: true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: LColors.teal,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Apply',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToCategory(String filterType) {
    print('Navigate to category: $filterType');
    // Convert filterType to lowercase for case-insensitive comparison
    final pageIndex = _categories.indexWhere((cat) => cat.toLowerCase() == filterType.toLowerCase()) + 1;
    print('Page index: $pageIndex');
    setState(() {
      _currentPage = pageIndex;
      _selectedCategory = filterType;
    });
    print('Current page after setState: $_currentPage');
  }

  void _goBack() {
    setState(() {
      _currentPage = 0;
      _selectedCategory = null;
    });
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

// Compact Location Filter
class _CompactLocationFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;

  const _CompactLocationFilterContent({required this.onBackPressed});

  @override
  State<_CompactLocationFilterContent> createState() => _CompactLocationFilterContentState();
}

class _CompactLocationFilterContentState extends State<_CompactLocationFilterContent> {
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
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Location',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // Location Options
          ...LocationScope.values.map((scope) => _buildCompactLocationOption(scope)),

          // Radius Slider (only for Nearby)
          if (_selectedScope == LocationScope.nearby) ...[
            const SizedBox(height: 20),
            Text(
              'Distance: ${_radiusKm.round()} km',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: LColors.teal,
              ),
            ),
            Slider(
              value: _radiusKm,
              min: 5,
              max: 200,
              divisions: 39,
              activeColor: LColors.teal,
              onChanged: (value) {
                setState(() {
                  _radiusKm = value;
                });
                _applyFilter();
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('5 km', style: Theme.of(context).textTheme.bodySmall),
                Text('200 km', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompactLocationOption(LocationScope scope) {
    final isSelected = _selectedScope == scope;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedScope = scope;
            });
            _applyFilter();
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected ? LColors.teal : 
                  Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[700]!
                      : Colors.grey[300]!,
              ),
              borderRadius: BorderRadius.circular(8),
              color: isSelected ? LColors.teal.withOpacity(0.05) : null,
            ),
            child: Row(
              children: [
                Icon(
                  _getScopeIcon(scope),
                  size: 18,
                  color: isSelected ? LColors.teal : 
                    Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[400]
                        : Colors.grey[600],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _getScopeTitle(scope),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? LColors.teal : 
                        Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black87,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    size: 18,
                    color: LColors.teal,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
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

  void _applyFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.locationScope = _selectedScope;
    if (_selectedScope == LocationScope.nearby) {
      cubit.distanceKm = _radiusKm;
    } else {
      cubit.distanceKm = null;
    }
  }
}

// Compact Age Filter
class _CompactAgeFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;

  const _CompactAgeFilterContent({required this.onBackPressed});

  @override
  State<_CompactAgeFilterContent> createState() => _CompactAgeFilterContentState();
}

class _CompactAgeFilterContentState extends State<_CompactAgeFilterContent> {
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
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toggle
          Row(
            children: [
              Switch(
                value: _useAgeRange,
                onChanged: (value) {
                  setState(() {
                    _useAgeRange = value;
                  });
                  _applyFilter();
                },
                activeColor: LColors.teal,
              ),
              const SizedBox(width: 12),
              Text(
                'Enable age filter',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (_useAgeRange) ...[
            // Age Range Display
            Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF9800).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${_minAge.round()}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xFFFF9800),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('to'),
                  ),
                  Text(
                    '${_maxAge.round()}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xFFFF9800),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Text('years'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Min Age Slider
            Text(
              'Min: ${_minAge.round()}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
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
                _applyFilter();
              },
            ),
            const SizedBox(height: 16),

            // Max Age Slider
            Text(
              'Max: ${_maxAge.round()}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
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
                _applyFilter();
              },
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.cake_outlined,
                    size: 32,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[600]
                        : Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Age filter disabled',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _applyFilter() {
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

// Compact Gender Filter
class _CompactGenderFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;

  const _CompactGenderFilterContent({required this.onBackPressed});

  @override
  State<_CompactGenderFilterContent> createState() => _CompactGenderFilterContentState();
}

class _CompactGenderFilterContentState extends State<_CompactGenderFilterContent> {
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedGender = cubit.gender;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gender',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // Gender Options
          ...['Any', 'Man', 'Woman', 'Other'].map((gender) => _buildGenderOption(gender)),
        ],
      ),
    );
  }

  Widget _buildGenderOption(String gender) {
    final isSelected = _selectedGender == gender || (_selectedGender == null && gender == 'Any');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedGender = gender == 'Any' ? null : gender;
            });
            _applyFilter();
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected ? const Color(0xFF9C27B0) : 
                  Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[700]!
                      : Colors.grey[300]!,
              ),
              borderRadius: BorderRadius.circular(8),
              color: isSelected ? const Color(0xFF9C27B0).withOpacity(0.05) : null,
            ),
            child: Row(
              children: [
                Icon(
                  gender == 'Any' ? Icons.people : 
                  gender == 'Man' ? Icons.man :
                  gender == 'Woman' ? Icons.woman : Icons.transgender,
                  size: 18,
                  color: isSelected ? const Color(0xFF9C27B0) : 
                    Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[400]
                        : Colors.grey[600],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    gender,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? const Color(0xFF9C27B0) : 
                        Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black87,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    size: 18,
                    color: const Color(0xFF9C27B0),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _applyFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.gender = _selectedGender;
  }
}

// Compact Industry Filter
class _CompactIndustryFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;

  const _CompactIndustryFilterContent({required this.onBackPressed});

  @override
  State<_CompactIndustryFilterContent> createState() => _CompactIndustryFilterContentState();
}

class _CompactIndustryFilterContentState extends State<_CompactIndustryFilterContent> {
  final Set<String> _selectedIndustries = {};
  final List<String> _industries = [
    'Tech / IT', 'Marketing', 'Finance', 'Design', 'Real Estate',
    'Legal', 'Healthcare', 'Education', 'Consulting', 'Media',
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
        if (_selectedIndustries.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFF2196F3).withOpacity(0.1),
            child: Text(
              '${_selectedIndustries.length} selected',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF2196F3),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _industries.length,
            itemBuilder: (context, index) {
              final industry = _industries[index];
              final isSelected = _selectedIndustries.contains(industry);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 4),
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
                      _applyFilter();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? const Color(0xFF2196F3) : 
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected ? const Color(0xFF2196F3).withOpacity(0.05) : null,
                      ),
                      child: Row(
                        children: [
                          Text(
                            industry,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? const Color(0xFF2196F3) : 
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black87,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: const Color(0xFF2196F3),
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

  void _applyFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.industry.clear();
    cubit.industry.addAll(_selectedIndustries);
  }
}

// Compact Seniority Filter
class _CompactSeniorityFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;

  const _CompactSeniorityFilterContent({required this.onBackPressed});

  @override
  State<_CompactSeniorityFilterContent> createState() => _CompactSeniorityFilterContentState();
}

class _CompactSeniorityFilterContentState extends State<_CompactSeniorityFilterContent> {
  final Set<String> _selectedSeniority = {};
  final List<String> _seniorityLevels = [
    '0-2 years', '3-5 years', '6-10 years', '11-15 years', '15+ years'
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
        if (_selectedSeniority.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFF4CAF50).withOpacity(0.1),
            child: Text(
              '${_selectedSeniority.length} selected',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF4CAF50),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _seniorityLevels.length,
            itemBuilder: (context, index) {
              final seniority = _seniorityLevels[index];
              final isSelected = _selectedSeniority.contains(seniority);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 4),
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
                      _applyFilter();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? const Color(0xFF4CAF50) : 
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected ? const Color(0xFF4CAF50).withOpacity(0.05) : null,
                      ),
                      child: Row(
                        children: [
                          Text(
                            seniority,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? const Color(0xFF4CAF50) : 
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black87,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: const Color(0xFF4CAF50),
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

  void _applyFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.seniority.clear();
    cubit.seniority.addAll(_selectedSeniority);
  }
}

// Compact Skills Filter
class _CompactSkillsFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;

  const _CompactSkillsFilterContent({required this.onBackPressed});

  @override
  State<_CompactSkillsFilterContent> createState() => _CompactSkillsFilterContentState();
}

class _CompactSkillsFilterContentState extends State<_CompactSkillsFilterContent> {
  final Set<String> _selectedSkills = {};
  final List<String> _skills = [
    'Leadership', 'Communication', 'Problem Solving', 'Project Management',
    'Data Analysis', 'Design Thinking', 'Strategic Planning', 'Team Building',
    'Negotiation', 'Public Speaking', 'Coding', 'Marketing',
  ];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedSkills.addAll(cubit.skills);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_selectedSkills.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFFF44336).withOpacity(0.1),
            child: Text(
              '${_selectedSkills.length} selected',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFFF44336),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _skills.length,
            itemBuilder: (context, index) {
              final skill = _skills[index];
              final isSelected = _selectedSkills.contains(skill);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 4),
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
                      _applyFilter();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? const Color(0xFFF44336) : 
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected ? const Color(0xFFF44336).withOpacity(0.05) : null,
                      ),
                      child: Row(
                        children: [
                          Text(
                            skill,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? const Color(0xFFF44336) : 
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black87,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: const Color(0xFFF44336),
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

  void _applyFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.skills.clear();
    cubit.skills.addAll(_selectedSkills);
  }
}

// Compact Languages Filter
class _CompactLanguagesFilterContent extends StatefulWidget {
  final VoidCallback onBackPressed;

  const _CompactLanguagesFilterContent({required this.onBackPressed});

  @override
  State<_CompactLanguagesFilterContent> createState() => _CompactLanguagesFilterContentState();
}

class _CompactLanguagesFilterContentState extends State<_CompactLanguagesFilterContent> {
  final Set<String> _selectedLanguages = {};
  final List<String> _languages = [
    'English', 'Spanish', 'French', 'German', 'Mandarin', 'Japanese',
    'Korean', 'Portuguese', 'Russian', 'Arabic', 'Hindi', 'Italian',
  ];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedLanguages.addAll(cubit.languages);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_selectedLanguages.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFF3F51B5).withOpacity(0.1),
            child: Text(
              '${_selectedLanguages.length} selected',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF3F51B5),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _languages.length,
            itemBuilder: (context, index) {
              final language = _languages[index];
              final isSelected = _selectedLanguages.contains(language);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 4),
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
                      _applyFilter();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? const Color(0xFF3F51B5) : 
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected ? const Color(0xFF3F51B5).withOpacity(0.05) : null,
                      ),
                      child: Row(
                        children: [
                          Text(
                            language,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? const Color(0xFF3F51B5) : 
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black87,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: const Color(0xFF3F51B5),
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

  void _applyFilter() {
    final cubit = context.read<HomePageCubit>();
    cubit.languages.clear();
    cubit.languages.addAll(_selectedLanguages);
  }
}
