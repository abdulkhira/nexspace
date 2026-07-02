import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';

class ModernLocationFilterScreen extends StatefulWidget {
  const ModernLocationFilterScreen({super.key});

  @override
  State<ModernLocationFilterScreen> createState() => _ModernLocationFilterScreenState();
}

class _ModernLocationFilterScreenState extends State<ModernLocationFilterScreen> {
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
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Location Filter',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: Text(
              'Reset',
              style: TextStyle(
                color: LColors.teal,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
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
                  ...LocationScope.values.map((scope) => _buildModernLocationOption(scope)),
                ],
              ),
            ),
          ),

          // Radius Slider (only for Nearby)
          if (_selectedScope == LocationScope.nearby) ...[
            Container(
              margin: const EdgeInsets.all(24),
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
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: LColors.teal.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.near_me,
                          color: LColors.teal,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Distance',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: LColors.teal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: LColors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${_radiusKm.round()} km",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: LColors.teal,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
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
                      Text(
                        '5 km',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                      Text(
                        '200 km',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  backgroundColor: LColors.teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Apply',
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

  Widget _buildModernLocationOption(LocationScope scope) {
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
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Icon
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
                
                // Content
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
                
                // Radio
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

  void _resetFilters() {
    setState(() {
      _selectedScope = null;
      _radiusKm = 50;
    });
  }

  void _applyFilters() {
    final cubit = context.read<HomePageCubit>();
    cubit.locationScope = _selectedScope;
    if (_selectedScope == LocationScope.nearby) {
      cubit.distanceKm = _radiusKm;
    } else {
      cubit.distanceKm = null;
    }
    Navigator.pop(context);
  }
}
