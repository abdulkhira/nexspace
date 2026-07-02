import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/widgets/discovery_hub_filters_sheet.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/language/localization/app_localization.dart';

class NoMoreProfilesPopup extends StatelessWidget {
  final VoidCallback? onRefresh;
  final bool isInline;

  const NoMoreProfilesPopup({super.key, this.onRefresh, this.isInline = false});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    final hasFilters = cubit.industry.isNotEmpty ||
        cubit.seniority.isNotEmpty ||
        cubit.skills.isNotEmpty ||
        cubit.languages.isNotEmpty ||
        cubit.distanceKm != null ||
        cubit.ageMin != null ||
        cubit.ageMax != null ||
        (cubit.gender != null && cubit.gender != 'Any');

    final mainContent = Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: LColors.teal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasFilters ? Icons.filter_alt_off_outlined : Icons.search_off_outlined,
                size: 40,
                color: LColors.teal,
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              AppLocalizations.of(context)?.translate("No More Profiles Found") ?? "No More Profiles Found",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.white 
                    : LColors.tealDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Subtitle
            Text(
              hasFilters
                  ? (AppLocalizations.of(context)?.translate("You've reached the end of profiles matching your current filters.") ??
                      "You've reached the end of profiles matching your current filters.")
                  : (AppLocalizations.of(context)?.translate("You've seen all available profiles in your area.") ??
                      "You've seen all available profiles in your area."),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey[400]
                    : Colors.grey[600]!,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Suggestions
            _buildSuggestions(context, hasFilters),
            const SizedBox(height: 24),

            // Action Buttons
            if (hasFilters) ...[
              MainButton(
                title: AppLocalizations.of(context)?.translate("Clear All Filters") ?? "Clear All Filters",
                bgColor: LColors.teal,
                titleColor: Colors.white,
                onTap: () {
                  print('=== Clear All Filters Button Tapped ===');
                  print('Cubit: $cubit');
                  print('onRefresh callback: $onRefresh');
                  
                  _clearAllFilters(cubit);
                  print('Filters cleared, now closing popup...');
                  
                  if (!isInline) {
                    Navigator.of(context).pop();
                  }
                  print('Popup closed, calling refresh callback...');
                  
                  // Use the callback to refresh without context issues
                  if (onRefresh != null) {
                    print('onRefresh is not null, calling it...');
                    onRefresh!();
                    print('onRefresh called successfully');
                  } else {
                    print('ERROR: onRefresh is null!');
                  }
                },
              ),
              const SizedBox(height: 12),
            ],

            Container(
              decoration: BoxDecoration(
                border: Border.all(color: LColors.teal),
                borderRadius: BorderRadius.circular(8),
              ),
              child: MainButton(
                title: AppLocalizations.of(context)?.translate("Modify Filters") ?? "Modify Filters",
                bgColor: Colors.transparent,
                titleColor: LColors.teal,
                onTap: () {
                  if (!isInline) {
                    Navigator.of(context).pop();
                  }
                  showDiscoveryHubFiltersSheet(context);
                },
              ),
            ),
            if (!isInline) ...[
              const SizedBox(height: 12),
              // Cancel Button
              MainButton(
                title: AppLocalizations.of(context)?.translate("Cancel") ?? "Cancel",
                bgColor: Colors.transparent,
                titleColor: LColors.textSecondary,
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ],
        ),
      );

    if (isInline) {
      return mainContent;
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: mainContent,
    );
  }

  Widget _buildSuggestions(BuildContext context, bool hasFilters) {
    final suggestions = hasFilters
        ? [
            "Increase search radius",
            "Remove some filters",
            "Try different age range",
            "Include more industries",
          ]
        : [
            "Expand to city-wide search",
            "Try country-wide search",
            "Increase search radius",
            "Add specific preferences",
          ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withOpacity(0.05)
            : LColors.teal.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)?.translate("Suggestions:") ?? "Suggestions:",
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: LColors.teal,
            ),
          ),
          const SizedBox(height: 8),
          ...suggestions.map((suggestion) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 16,
                  color: LColors.teal.withOpacity(0.7),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    suggestion,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[300]!
                          : Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  void _clearAllFilters(HomePageCubit cubit) {
    print('Clearing all filters...');
    cubit.clearAllFilters();
    print('All filters cleared, refreshing profiles...');
  }

  
  void _showLocationScopeOptions(BuildContext context, HomePageCubit cubit) {
    showDialog(
      context: context,
      builder: (context) => _LocationScopeDialog(cubit: cubit),
    );
  }
}

class _LocationScopeDialog extends StatefulWidget {
  final HomePageCubit cubit;

  const _LocationScopeDialog({required this.cubit});

  @override
  State<_LocationScopeDialog> createState() => _LocationScopeDialogState();
}

class _LocationScopeDialogState extends State<_LocationScopeDialog> {
  LocationScope? _selectedScope;
  double _radiusKm = 50;

  @override
  void initState() {
    super.initState();
    _selectedScope = widget.cubit.locationScope;
    _radiusKm = widget.cubit.distanceKm ?? 50;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              AppLocalizations.of(context)?.translate("Explore Wider Area") ?? "Explore Wider Area",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Subtitle
            Text(
              AppLocalizations.of(context)?.translate("Expand your search to find more profiles") ??
                  "Expand your search to find more profiles",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey[400]
                    : Colors.grey[600]!,
              ),
            ),
            const SizedBox(height: 24),

            // Location Scope Options
            Text(
              AppLocalizations.of(context)?.translate("Location Scope") ?? "Location Scope",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            ...LocationScope.values.map((scope) => RadioListTile<LocationScope>(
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
              contentPadding: EdgeInsets.zero,
            )),

            // Radius Selector (only for Nearby)
            if (_selectedScope == LocationScope.nearby) ...[
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context)?.translate("Search Radius") ?? "Search Radius",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${_radiusKm.round()} km",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: LColors.teal,
                      fontWeight: FontWeight.w600,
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
                              : Colors.grey[600]!,
                        ),
                      ),
                      Text(
                        "200 km",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.grey[400]
                              : Colors.grey[600]!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      AppLocalizations.of(context)?.translate("Cancel") ?? "Cancel",
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MainButton(
                    title: AppLocalizations.of(context)?.translate("Apply") ?? "Apply",
                    bgColor: LColors.teal,
                    titleColor: Colors.white,
                    onTap: () {
                      widget.cubit.locationScope = _selectedScope;
                      if (_selectedScope == LocationScope.nearby) {
                        widget.cubit.distanceKm = _radiusKm;
                      } else {
                        widget.cubit.distanceKm = null;
                      }
                      Navigator.of(context).pop();
                      widget.cubit.initforHome(context, forceRefresh: true);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
