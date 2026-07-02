import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/location_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/age_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/gender_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/industry_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/seniority_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/skills_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/languages_filter_screen.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

/// Shows improved Home Filters modal bottom sheet following Muzz app pattern.
void showImprovedHomeFiltersSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _ImprovedHomeFiltersSheet(),
  );
}

class _ImprovedHomeFiltersSheet extends StatefulWidget {
  const _ImprovedHomeFiltersSheet();

  @override
  State<_ImprovedHomeFiltersSheet> createState() => _ImprovedHomeFiltersSheetState();
}

class _ImprovedHomeFiltersSheetState extends State<_ImprovedHomeFiltersSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          _buildHeader(context),
          
          // Filter Options
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildFilterOption(
                    context,
                    icon: Icons.location_on_outlined,
                    title: "Location",
                    subtitle: _getLocationSubtitle(context),
                    onTap: () => _navigateToFilter(context, 'location'),
                  ),
                  _buildFilterOption(
                    context,
                    icon: Icons.cake_outlined,
                    title: "Age",
                    subtitle: _getAgeSubtitle(context),
                    onTap: () => _navigateToFilter(context, 'age'),
                  ),
                  _buildFilterOption(
                    context,
                    icon: Icons.person_outline,
                    title: "Gender",
                    subtitle: _getGenderSubtitle(context),
                    onTap: () => _navigateToFilter(context, 'gender'),
                  ),
                  _buildFilterOption(
                    context,
                    icon: Icons.business_center_outlined,
                    title: "Industry",
                    subtitle: _getIndustrySubtitle(context),
                    onTap: () => _navigateToFilter(context, 'industry'),
                  ),
                  _buildFilterOption(
                    context,
                    icon: Icons.trending_up_outlined,
                    title: "Seniority",
                    subtitle: _getSenioritySubtitle(context),
                    onTap: () => _navigateToFilter(context, 'seniority'),
                  ),
                  _buildFilterOption(
                    context,
                    icon: Icons.build_outlined,
                    title: "Skills",
                    subtitle: _getSkillsSubtitle(context),
                    onTap: () => _navigateToFilter(context, 'skills'),
                  ),
                  _buildFilterOption(
                    context,
                    icon: Icons.language_outlined,
                    title: "Languages",
                    subtitle: _getLanguagesSubtitle(context),
                    onTap: () => _navigateToFilter(context, 'languages'),
                  ),
                ],
              ),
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close, color: Theme.of(context).iconTheme.color),
          ),
          const Spacer(),
          Text(
            'Filters',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
          const Spacer(),
          if (hasActiveFilters)
            TextButton(
              onPressed: () => _clearAllFilters(context),
              child: Text(
                'Clear All',
                style: TextStyle(color: LColors.teal, fontWeight: FontWeight.w600),
              ),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildFilterOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? LColors.chipBorder
                      : LColors.chipBorder,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: LColors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: LColors.teal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? LColors.chipBorder
                : LColors.chipBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: MainButton(
              title: 'Apply Filters',
              bgColor: LColors.teal,
              titleColor: Colors.white,
              onTap: () {
                Navigator.pop(context);
                // Set applying filters flag to prevent popup during filter application
                final cubit = context.read<HomePageCubit>();
                cubit.setApplyingFiltersFlag(true);
                
                cubit.initforHome(context, forceRefresh: true).then((_) {
                  // Reset applying filters flag immediately after API call completes
                  cubit.setApplyingFiltersFlag(false);
                }).catchError((error) {
                  // Also reset flag on error
                  cubit.setApplyingFiltersFlag(false);
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getLocationSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.locationScope == null) {
      return 'Anywhere';
    }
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
    if (cubit.ageMin == null && cubit.ageMax == null) {
      return 'All ages';
    } else if (cubit.ageMin != null && cubit.ageMax != null) {
      return '${cubit.ageMin?.round()} - ${cubit.ageMax?.round()} years';
    } else if (cubit.ageMin != null) {
      return '${cubit.ageMin?.round()}+ years';
    } else {
      return 'Up to ${cubit.ageMax?.round()} years';
    }
  }

  String _getGenderSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    return cubit.gender ?? 'All genders';
  }

  String _getIndustrySubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.industry.isEmpty) {
      return 'All industries';
    } else if (cubit.industry.length == 1) {
      return cubit.industry.first;
    } else {
      return '${cubit.industry.length} industries';
    }
  }

  String _getSenioritySubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.seniority.isEmpty) {
      return 'All seniority levels';
    } else if (cubit.seniority.length == 1) {
      return cubit.seniority.first;
    } else {
      return '${cubit.seniority.length} levels';
    }
  }

  String _getSkillsSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.skills.isEmpty) {
      return 'All skills';
    } else if (cubit.skills.length == 1) {
      return cubit.skills.first;
    } else {
      return '${cubit.skills.length} skills';
    }
  }

  String _getLanguagesSubtitle(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    if (cubit.languages.isEmpty) {
      return 'All languages';
    } else if (cubit.languages.length == 1) {
      return cubit.languages.first;
    } else {
      return '${cubit.languages.length} languages';
    }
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

  void _clearAllFilters(BuildContext context) {
    print('=== Filter Sheet Clear All Button Tapped ===');
    final cubit = context.read<HomePageCubit>();
    
    // Use the cubit's proper clearAllFilters method
    cubit.clearAllFilters();
    print('Filters cleared from filter sheet');
    
    // Refresh the data
    cubit.initforHome(context, forceRefresh: true);
    print('Data refresh initiated from filter sheet');
    
    // Close the filter sheet
    Navigator.pop(context);
    print('Filter sheet closed');
  }

  void _navigateToFilter(BuildContext context, String filterType) {
    Widget screen;
    switch (filterType) {
      case 'location':
        screen = const LocationFilterScreen();
        break;
      case 'age':
        screen = const AgeFilterScreen();
        break;
      case 'gender':
        screen = const GenderFilterScreen();
        break;
      case 'industry':
        screen = const IndustryFilterScreen();
        break;
      case 'seniority':
        screen = const SeniorityFilterScreen();
        break;
      case 'skills':
        screen = const SkillsFilterScreen();
        break;
      case 'languages':
        screen = const LanguagesFilterScreen();
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    ).then((_) {
      // Rebuild the filter sheet when returning from filter screens
      if (mounted) {
        setState(() {});
      }
    });
  }
}
