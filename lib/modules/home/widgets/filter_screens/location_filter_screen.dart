import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

class LocationFilterScreen extends StatefulWidget {
  final bool isMatchCubit;
  const LocationFilterScreen({super.key, this.isMatchCubit = false});

  @override
  State<LocationFilterScreen> createState() => _LocationFilterScreenState();
}

class _LocationFilterScreenState extends State<LocationFilterScreen> {
  LocationScope? _selectedScope;
  double _radiusKm = 50;

  @override
  void initState() {
    super.initState();
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      _selectedScope = cubit.locationScope;
      _radiusKm = cubit.distanceKm ?? 50;
    } else {
      final cubit = context.read<HomePageCubit>();
      _selectedScope = cubit.locationScope;
      _radiusKm = cubit.distanceKm ?? 50;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Filter'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: Text(
              'Reset',
              style: TextStyle(color: LColors.teal),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Search Radius',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose how far you want to search for profiles',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Location Scope Options
                  ...LocationScope.values.map((scope) => _buildLocationOption(scope)),
                ],
              ),
            ),
          ),

          // Radius Selector (only for Nearby)
          if (_selectedScope == LocationScope.nearby) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.05)
                    : LColors.teal.withOpacity(0.05),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Distance',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "${_radiusKm.round()} km",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: LColors.teal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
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
                        '5 km',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                      Text(
                        '200 km',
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

          // Apply Button
          Container(
            padding: const EdgeInsets.all(20),
            child: MainButton(
              title: 'Apply',
              bgColor: LColors.teal,
              titleColor: Colors.white,
              onTap: _applyFilters,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationOption(LocationScope scope) {
    final isSelected = _selectedScope == scope;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? LColors.teal : Colors.transparent,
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
              _selectedScope = scope;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  _getScopeIcon(scope),
                  color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
                  size: 24,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getScopeTitle(scope),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
                        ),
                      ),
                      const SizedBox(height: 4),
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
                Radio<LocationScope>(
                  value: scope,
                  groupValue: _selectedScope,
                  onChanged: (value) {
                    setState(() {
                      _selectedScope = value;
                    });
                  },
                  activeColor: LColors.teal,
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
        return Icons.near_me_outlined;
      case LocationScope.city:
        return Icons.location_city_outlined;
      case LocationScope.country:
        return Icons.public_outlined;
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

  void _resetFilters() {
    setState(() {
      _selectedScope = null;
      _radiusKm = 50;
    });
  }

  void _applyFilters() {
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      cubit.locationScope = _selectedScope;
      if (_selectedScope == LocationScope.nearby) {
        cubit.distanceKm = _radiusKm;
      } else {
        cubit.distanceKm = null;
      }
    } else {
      final cubit = context.read<HomePageCubit>();
      cubit.locationScope = _selectedScope;
      if (_selectedScope == LocationScope.nearby) {
        cubit.distanceKm = _radiusKm;
      } else {
        cubit.distanceKm = null;
      }
    }
    Navigator.pop(context);
  }
}
