import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/modern_location_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/age_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/gender_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/industry_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/seniority_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/skills_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/languages_filter_screen.dart';

/// Shows modern Home Filters modal bottom sheet with improved design.
void showModernHomeFiltersSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _ModernHomeFiltersSheet(),
  );
}

class _ModernHomeFiltersSheet extends StatelessWidget {
  const _ModernHomeFiltersSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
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
          
          // Filter Options
          Expanded(
            child: ListView(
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
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        children: [
          Text(
            'Filters',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          const Spacer(),
          if (hasActiveFilters)
            GestureDetector(
              onTap: () => _clearAllFilters(context),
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
          onTap: () => _navigateToFilter(context, filterType),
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

  void _clearAllFilters(BuildContext context) {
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

  void _navigateToFilter(BuildContext context, String filterType) {
    Widget screen;
    switch (filterType) {
      case 'location':
        screen = const ModernLocationFilterScreen();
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
    );
  }
}
