import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/location_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/age_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/modern_gender_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/industry_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/seniority_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/skills_filter_screen.dart';
import 'package:nexspace/modules/home/widgets/filter_screens/languages_filter_screen.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

/// Shows modern NexSpaces filters modal bottom sheet
void showNexSpacesFiltersSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _NexSpacesFiltersSheet(),
  );
}

class _NexSpacesFiltersSheet extends StatefulWidget {
  const _NexSpacesFiltersSheet();

  @override
  State<_NexSpacesFiltersSheet> createState() => _NexSpacesFiltersSheetState();
}

class _NexSpacesFiltersSheetState extends State<_NexSpacesFiltersSheet>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _animations = List.generate(7, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.05,
            0.3 + (index * 0.05),
            curve: Curves.easeOut,
          ),
        ),
      );
    });
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MatchCubit>();
    final activeFiltersCount = _getActiveFiltersCount(cubit);

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(context, activeFiltersCount),
          
          // Summary Section
          if (activeFiltersCount > 0) _buildSummarySection(context, cubit),
          
          // Filter Options
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  _buildFilterCard(
                    context,
                    index: 0,
                    icon: Icons.near_me,
                    title: "Location",
                    subtitle: _getLocationSubtitle(cubit),
                    isActive: _isLocationActive(cubit),
                    onTap: () => _navigateToFilter(context, 'location'),
                  ),
                  _buildFilterCard(
                    context,
                    index: 1,
                    icon: Icons.cake,
                    title: "Age Range",
                    subtitle: _getAgeSubtitle(cubit),
                    isActive: _isAgeActive(cubit),
                    onTap: () => _navigateToFilter(context, 'age'),
                  ),
                  _buildFilterCard(
                    context,
                    index: 2,
                    icon: Icons.wc,
                    title: "Gender Identity",
                    subtitle: _getGenderSubtitle(cubit),
                    isActive: _isGenderActive(cubit),
                    onTap: () => _navigateToFilter(context, 'gender'),
                  ),
                  _buildFilterCard(
                    context,
                    index: 3,
                    icon: Icons.work,
                    title: "Industry",
                    subtitle: _getIndustrySubtitle(cubit),
                    isActive: _isIndustryActive(cubit),
                    onTap: () => _navigateToFilter(context, 'industry'),
                  ),
                  _buildFilterCard(
                    context,
                    index: 4,
                    icon: Icons.leaderboard,
                    title: "Seniority",
                    subtitle: _getSenioritySubtitle(cubit),
                    isActive: _isSeniorityActive(cubit),
                    onTap: () => _navigateToFilter(context, 'seniority'),
                  ),
                  _buildFilterCard(
                    context,
                    index: 5,
                    icon: Icons.psychology,
                    title: "Skills",
                    subtitle: _getSkillsSubtitle(cubit),
                    isActive: _isSkillsActive(cubit),
                    onTap: () => _navigateToFilter(context, 'skills'),
                  ),
                  _buildFilterCard(
                    context,
                    index: 6,
                    icon: Icons.translate,
                    title: "Languages",
                    subtitle: _getLanguagesSubtitle(cubit),
                    isActive: _isLanguagesActive(cubit),
                    onTap: () => _navigateToFilter(context, 'languages'),
                  ),
                ],
              ),
            ),
          ),

          // Footer
          _buildFooter(context, activeFiltersCount),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int activeFiltersCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: LColors.outlineVariant.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close, color: LColors.primary),
            style: IconButton.styleFrom(
              backgroundColor: LColors.surfaceContainerLow,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Connections Filters',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: LColors.primary,
              ),
            ),
          ),
          if (activeFiltersCount > 0)
            TextButton(
              onPressed: () => _clearAllFilters(context),
              child: Text(
                'Clear All',
                style: TextStyle(
                  color: LColors.secondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context, MatchCubit cubit) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LColors.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(
            color: LColors.outlineVariant.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Active Filters (${_getActiveFiltersCount(cubit)})',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: LColors.onSurfaceVariant,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _buildActiveFilterChips(context, cubit),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActiveFilterChips(BuildContext context, MatchCubit cubit) {
    final chips = <Widget>[];
    
    if (_isGenderActive(cubit)) {
      chips.add(_buildChip(_getGenderSubtitle(cubit)));
    }
    
    if (_isAgeActive(cubit)) {
      chips.add(_buildChip(_getAgeSubtitle(cubit)));
    }
    
    if (_isLocationActive(cubit)) {
      chips.add(_buildChip(_getLocationSubtitle(cubit)));
    }
    
    if (_isSkillsActive(cubit)) {
      chips.add(_buildChip('${cubit.skills.length} Skills'));
    }
    
    if (_isIndustryActive(cubit)) {
      chips.add(_buildChip('${cubit.industry.length} Industries'));
    }
    
    if (_isSeniorityActive(cubit)) {
      chips.add(_buildChip('${cubit.seniority.length} Seniorities'));
    }
    
    if (_isLanguagesActive(cubit)) {
      chips.add(_buildChip('${cubit.languages.length} Languages'));
    }
    
    return chips;
  }

  Widget _buildChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: LColors.primaryContainer.withOpacity(0.2),
        border: Border.all(
          color: LColors.primaryContainer.withOpacity(0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: LColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFilterCard(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return AnimatedBuilder(
      animation: _animations[index],
      builder: (context, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.1),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: _animations[index],
            curve: Curves.easeOut,
          )),
          child: FadeTransition(
            opacity: _animations[index],
            child: GestureDetector(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isActive 
                      ? LColors.surfaceContainerLowest
                      : LColors.surfaceContainerLow,
                  border: Border.all(
                    color: isActive 
                        ? LColors.primary 
                        : LColors.outlineVariant.withOpacity(0.3),
                    width: isActive ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: LColors.primary.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    // Icon Container
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isActive
                            ? LColors.primary
                            : LColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: isActive 
                            ? LColors.onPrimary 
                            : LColors.onSurfaceVariant,
                        size: 22,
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
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: isActive 
                                  ? FontWeight.bold 
                                  : FontWeight.w600,
                              color: isActive 
                                  ? LColors.onSurface 
                                  : LColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isActive 
                                  ? LColors.primary 
                                  : LColors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Chevron
                    Icon(
                      Icons.chevron_right,
                      color: LColors.outlineVariant,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooter(BuildContext context, int activeFiltersCount) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LColors.surface.withOpacity(0.9),
        border: Border(
          top: BorderSide(
            color: LColors.outlineVariant.withOpacity(0.2),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Cancel Button
          Expanded(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: LColors.secondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          
          // Apply Button
          Expanded(
            flex: 2,
            child: MainButton(
              title: activeFiltersCount > 0 
                  ? 'Show Profiles' 
                  : 'Show All Profiles',
              bgColor: LColors.primary,
              titleColor: LColors.onPrimary,
              onTap: () {
                Navigator.pop(context);
                final matchCubit = context.read<MatchCubit>();
                matchCubit.loadingState();
                
                final filters = {
                  if (matchCubit.locationScope != null)
                    "location_scope": matchCubit.locationScope!.name,
                  if (matchCubit.distanceKm != null)
                    "distance_km": matchCubit.distanceKm,
                  if (matchCubit.industry.isNotEmpty)
                    "industry": matchCubit.industry.toList(),
                  if (matchCubit.seniority.isNotEmpty)
                    "seniority": matchCubit.seniority.toList(),
                  if (matchCubit.skills.isNotEmpty)
                    "skills": matchCubit.skills.toList(),
                  if (matchCubit.ageMin != null)
                    "age_min": matchCubit.ageMin?.round(),
                  if (matchCubit.ageMax != null)
                    "age_max": matchCubit.ageMax?.round(),
                  if (matchCubit.gender != null && matchCubit.gender != 'Any')
                    "gender": matchCubit.gender,
                  if (matchCubit.languages.isNotEmpty)
                    "languages": matchCubit.languages.toList(),
                };

                matchCubit
                    .getConnectedUsers(context, filters: filters, forceRefresh: true)
                    .then((browseUsersModel) {
                  matchCubit.completeState(browseUsersModel);
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  int _getActiveFiltersCount(MatchCubit cubit) {
    int count = 0;
    if (_isLocationActive(cubit)) count++;
    if (_isAgeActive(cubit)) count++;
    if (_isGenderActive(cubit)) count++;
    if (_isIndustryActive(cubit)) count++;
    if (_isSeniorityActive(cubit)) count++;
    if (_isSkillsActive(cubit)) count++;
    if (_isLanguagesActive(cubit)) count++;
    return count;
  }

  bool _isLocationActive(MatchCubit cubit) =>
      cubit.locationScope != null || cubit.distanceKm != null;
  bool _isAgeActive(MatchCubit cubit) => cubit.ageMin != null || cubit.ageMax != null;
  bool _isGenderActive(MatchCubit cubit) => cubit.gender != null && cubit.gender != 'Any';
  bool _isIndustryActive(MatchCubit cubit) => cubit.industry.isNotEmpty;
  bool _isSeniorityActive(MatchCubit cubit) => cubit.seniority.isNotEmpty;
  bool _isSkillsActive(MatchCubit cubit) => cubit.skills.isNotEmpty;
  bool _isLanguagesActive(MatchCubit cubit) => cubit.languages.isNotEmpty;

  String _getLocationSubtitle(MatchCubit cubit) {
    if (cubit.locationScope == LocationScope.city) {
      return 'City Wide';
    } else if (cubit.locationScope == LocationScope.country) {
      return 'Country Wide';
    } else if (cubit.locationScope == LocationScope.nearby &&
        cubit.distanceKm != null) {
      return 'Within ${cubit.distanceKm!.round()} km';
    } else if (cubit.distanceKm != null) {
      return 'Within ${cubit.distanceKm!.round()} km';
    }
    return 'Anywhere';
  }

  String _getAgeSubtitle(MatchCubit cubit) {
    if (cubit.ageMin == null && cubit.ageMax == null) {
      return 'All ages';
    } else if (cubit.ageMin != null && cubit.ageMax != null) {
      return '${cubit.ageMin!.round()} - ${cubit.ageMax!.round()} years';
    } else if (cubit.ageMin != null) {
      return '${cubit.ageMin!.round()}+ years';
    } else {
      return 'Up to ${cubit.ageMax!.round()} years';
    }
  }

  String _getGenderSubtitle(MatchCubit cubit) {
    switch (cubit.gender) {
      case 'Male':
        return 'Men';
      case 'Female':
        return 'Women';
      case 'Other':
        return 'Non-binary';
      case null:
      case 'Any':
      default:
        return 'All genders';
    }
  }

  String _getIndustrySubtitle(MatchCubit cubit) {
    if (cubit.industry.isEmpty) {
      return 'All Professional Backgrounds';
    } else if (cubit.industry.length == 1) {
      return cubit.industry.first;
    } else {
      return '${cubit.industry.length} industries';
    }
  }

  String _getSenioritySubtitle(MatchCubit cubit) {
    if (cubit.seniority.isEmpty) {
      return 'All Experience Levels';
    } else if (cubit.seniority.length == 1) {
      return cubit.seniority.first;
    } else {
      return '${cubit.seniority.length} seniority levels';
    }
  }

  String _getSkillsSubtitle(MatchCubit cubit) {
    if (cubit.skills.isEmpty) {
      return 'All Skills';
    } else if (cubit.skills.length == 1) {
      return cubit.skills.first;
    } else {
      return '${cubit.skills.length} Specialized Skills selected';
    }
  }

  String _getLanguagesSubtitle(MatchCubit cubit) {
    if (cubit.languages.isEmpty) {
      return 'All Communication Preferences';
    } else if (cubit.languages.length == 1) {
      return cubit.languages.first;
    } else {
      return '${cubit.languages.length} languages';
    }
  }

  void _navigateToFilter(BuildContext context, String filterType) {
    Widget screen;
    switch (filterType) {
      case 'location':
        screen = const LocationFilterScreen(isMatchCubit: true);
        break;
      case 'age':
        screen = const AgeFilterScreen(isMatchCubit: true);
        break;
      case 'gender':
        screen = const ModernGenderFilterScreen(isMatchCubit: true);
        break;
      case 'industry':
        screen = const IndustryFilterScreen(isMatchCubit: true);
        break;
      case 'seniority':
        screen = const SeniorityFilterScreen(isMatchCubit: true);
        break;
      case 'skills':
        screen = const SkillsFilterScreen(isMatchCubit: true);
        break;
      case 'languages':
        screen = const LanguagesFilterScreen(isMatchCubit: true);
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _clearAllFilters(BuildContext context) {
    final matchCubit = context.read<MatchCubit>();
    setState(() {
      matchCubit.locationScope = null;
      matchCubit.distanceKm = null;
      matchCubit.industry.clear();
      matchCubit.seniority.clear();
      matchCubit.skills.clear();
      matchCubit.ageMin = null;
      matchCubit.ageMax = null;
      matchCubit.gender = null;
      matchCubit.languages.clear();
    });
    matchCubit.loadingState();
    matchCubit.getConnectedUsers(context, filters: {}, forceRefresh: true).then((browseUsersModel) {
      matchCubit.completeState(browseUsersModel);
    });
    Navigator.pop(context);
  }
}
