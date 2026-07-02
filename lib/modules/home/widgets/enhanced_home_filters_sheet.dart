import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/language/localization/app_localization.dart';

/// Shows enhanced Home Filters modal bottom sheet with location scope options.
void showHomeFiltersSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _EnhancedHomeFiltersSheet(),
  );
}

class _EnhancedHomeFiltersSheet extends StatefulWidget {
  const _EnhancedHomeFiltersSheet();

  @override
  State<_EnhancedHomeFiltersSheet> createState() => _EnhancedHomeFiltersSheetState();
}

class _EnhancedHomeFiltersSheetState extends State<_EnhancedHomeFiltersSheet> {
  late HomePageCubit cubit;
  LocationScope? _selectedScope;
  double _radiusKm = 50;

  static const List<String> _industryOptions = [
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

  static const List<String> _seniorityOptions = [
    '0-2 years',
    '3-5 years',
    '6-10 years',
    '11-15 years',
    '15+ years',
  ];

  static const List<String> _skillsOptions = [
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

  static const List<String> _languageOptions = [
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
  ];

  static const List<String> _genderOptions = [
    'Any',
    'Man',
    'Woman',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    cubit = context.read<HomePageCubit>();
    _selectedScope = cubit.locationScope;
    _radiusKm = cubit.distanceKm ?? 50;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          _buildHeader(context),
          
          // Filters Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location Scope Section
                  _buildLocationScopeSection(context),
                  const SizedBox(height: 24),

                  // Distance Range (only for Nearby)
                  if (_selectedScope == LocationScope.nearby) ...[
                    _buildDistanceRangeSection(context),
                    const SizedBox(height: 24),
                  ],

                  // Age Range
                  _buildAgeRangeSection(context),
                  const SizedBox(height: 24),

                  // Gender
                  _buildGenderSection(context),
                  const SizedBox(height: 24),

                  // Industry
                  _buildIndustrySection(context),
                  const SizedBox(height: 24),

                  // Seniority
                  _buildSenioritySection(context),
                  const SizedBox(height: 24),

                  // Skills
                  _buildSkillsSection(context),
                  const SizedBox(height: 24),

                  // Languages
                  _buildLanguagesSection(context),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close, color: Theme.of(context).indicatorColor),
          ),
          const Spacer(),
          Text(
            AppLocalizations.of(context)?.translate('Discovery Filters') ?? 'Discovery Filters',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).indicatorColor,
            ),
          ),
          const Spacer(),
          if (_hasActiveFilters()) ...[
            TextButton(
              onPressed: _clearAllFilters,
              child: Text(
                AppLocalizations.of(context)?.translate('Clear All') ?? 'Clear All',
                style: TextStyle(color: LColors.teal),
              ),
            ),
          ] else ...[
            const SizedBox(width: 48),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationScopeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          context,
          AppLocalizations.of(context)?.translate('Location Scope') ?? 'Location Scope',
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.05)
                : LColors.teal.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: LocationScope.values.map((scope) => RadioListTile<LocationScope>(
              title: Text(_getScopeTitle(scope)),
              subtitle: Text(_getScopeSubtitle(scope)),
              value: scope,
              groupValue: _selectedScope,
              onChanged: (value) {
                setState(() {
                  _selectedScope = value;
                });
              },
              activeColor: LColors.teal,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildDistanceRangeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          context,
          AppLocalizations.of(context)?.translate('Search Radius') ?? 'Search Radius',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.05)
                : LColors.teal.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)?.translate('Radius') ?? 'Radius',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "${_radiusKm.round()} km",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: LColors.teal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "5 km",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    ),
                  ),
                  Text(
                    "200 km",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAgeRangeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          context,
          AppLocalizations.of(context)?.translate('Age Range') ?? 'Age Range',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.05)
                : LColors.teal.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)?.translate('Min Age') ?? 'Min Age',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: LColors.teal.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<int>(
                        value: cubit.ageMin?.round(),
                        hint: Text('18'),
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: List.generate(65, (index) => index + 18).map((age) {
                          return DropdownMenuItem<int>(
                            value: age,
                            child: Text(age.toString()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            cubit.ageMin = value?.toDouble();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)?.translate('Max Age') ?? 'Max Age',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: LColors.teal.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<int>(
                        value: cubit.ageMax?.round(),
                        hint: Text('100'),
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: List.generate(83, (index) => index + 18).map((age) {
                          return DropdownMenuItem<int>(
                            value: age,
                            child: Text(age.toString()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            cubit.ageMax = value?.toDouble();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          context,
          AppLocalizations.of(context)?.translate('Gender') ?? 'Gender',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _genderOptions.map((gender) {
            final isSelected = (cubit.gender == null && gender == 'Any') || 
                              (cubit.gender != null && cubit.gender == gender);
            return FilterChip(
              label: Text(gender),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  cubit.gender = selected ? (gender == 'Any' ? null : gender) : null;
                });
              },
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withOpacity(0.1)
                  : LColors.teal.withOpacity(0.1),
              selectedColor: LColors.teal.withOpacity(0.2),
              checkmarkColor: LColors.teal,
              labelStyle: TextStyle(
                color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildIndustrySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          context,
          AppLocalizations.of(context)?.translate('Industry') ?? 'Industry',
        ),
        const SizedBox(height: 12),
        _chipWrap(context, _industryOptions, cubit.industry, (industry) {
          setState(() {
            if (cubit.industry.contains(industry)) {
              cubit.industry.remove(industry);
            } else {
              cubit.industry.add(industry);
            }
          });
        }),
      ],
    );
  }

  Widget _buildSenioritySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          context,
          AppLocalizations.of(context)?.translate('Role / Seniority') ?? 'Role / Seniority',
        ),
        const SizedBox(height: 12),
        _chipWrap(context, _seniorityOptions, cubit.seniority, (seniority) {
          setState(() {
            if (cubit.seniority.contains(seniority)) {
              cubit.seniority.remove(seniority);
            } else {
              cubit.seniority.add(seniority);
            }
          });
        }),
      ],
    );
  }

  Widget _buildSkillsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          context,
          AppLocalizations.of(context)?.translate('Skills') ?? 'Skills',
        ),
        const SizedBox(height: 12),
        _chipWrap(context, _skillsOptions, cubit.skills, (skill) {
          setState(() {
            if (cubit.skills.contains(skill)) {
              cubit.skills.remove(skill);
            } else {
              cubit.skills.add(skill);
            }
          });
        }),
      ],
    );
  }

  Widget _buildLanguagesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          context,
          AppLocalizations.of(context)?.translate('Languages') ?? 'Languages',
        ),
        const SizedBox(height: 12),
        _chipWrap(context, _languageOptions, cubit.languages, (language) {
          setState(() {
            if (cubit.languages.contains(language)) {
              cubit.languages.remove(language);
            } else {
              cubit.languages.add(language);
            }
          });
        }),
      ],
    );
  }

  Widget _buildFooterActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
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
          Expanded(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppLocalizations.of(context)?.translate('Cancel') ?? 'Cancel',
                style: TextStyle(
                  color: Theme.of(context).indicatorColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: MainButton(
              title: AppLocalizations.of(context)?.translate('Apply Filters') ?? 'Apply Filters',
              bgColor: LColors.teal,
              titleColor: Colors.white,
              onTap: _applyFilters,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).indicatorColor,
        ),
      ),
    );
  }

  Widget _chipWrap(BuildContext context, List<String> options, Set<String> selectedItems, Function(String) onTap) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = selectedItems.contains(option);
        return FilterChip(
          label: Text(
            option,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? Colors.white : Theme.of(context).indicatorColor,
            ),
          ),
          selected: isSelected,
          onSelected: (selected) => onTap(option),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withOpacity(0.1)
              : LColors.teal.withOpacity(0.1),
          selectedColor: LColors.teal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        );
      }).toList(),
    );
  }

  bool _hasActiveFilters() {
    return cubit.industry.isNotEmpty ||
        cubit.seniority.isNotEmpty ||
        cubit.skills.isNotEmpty ||
        cubit.languages.isNotEmpty ||
        cubit.distanceKm != null ||
        cubit.ageMin != null ||
        cubit.ageMax != null ||
        (cubit.gender != null && cubit.gender != 'Any') ||
        cubit.locationScope != null;
  }

  void _clearAllFilters() {
    setState(() {
      cubit.distanceKm = null;
      cubit.industry.clear();
      cubit.seniority.clear();
      cubit.skills.clear();
      cubit.ageMin = null;
      cubit.ageMax = null;
      cubit.gender = null;
      cubit.languages.clear();
      cubit.locationScope = null;
      _selectedScope = null;
      _radiusKm = 50;
    });
  }

  void _applyFilters() {
    cubit.locationScope = _selectedScope;
    if (_selectedScope == LocationScope.nearby) {
      cubit.distanceKm = _radiusKm;
    } else {
      cubit.distanceKm = null;
    }
    Navigator.pop(context);
    cubit.initforHome(context, forceRefresh: true);
  }

  String _getScopeTitle(LocationScope scope) {
    switch (scope) {
      case LocationScope.nearby:
        return AppLocalizations.of(context)?.translate("Nearby") ?? "Nearby";
      case LocationScope.city:
        return AppLocalizations.of(context)?.translate("City Wide") ?? "City Wide";
      case LocationScope.country:
        return AppLocalizations.of(context)?.translate("Country Wide") ?? "Country Wide";
    }
  }

  String _getScopeSubtitle(LocationScope scope) {
    switch (scope) {
      case LocationScope.nearby:
        return AppLocalizations.of(context)?.translate("Search within a specific radius") ??
            "Search within a specific radius";
      case LocationScope.city:
        return AppLocalizations.of(context)?.translate("Search across your entire city") ??
            "Search across your entire city";
      case LocationScope.country:
        return AppLocalizations.of(context)?.translate("Search across the entire country") ??
            "Search across the entire country";
    }
  }
}
