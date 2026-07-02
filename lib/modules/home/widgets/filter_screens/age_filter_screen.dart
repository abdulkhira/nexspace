import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

class AgeFilterScreen extends StatefulWidget {
  final bool isMatchCubit;
  const AgeFilterScreen({super.key, this.isMatchCubit = false});

  @override
  State<AgeFilterScreen> createState() => _AgeFilterScreenState();
}

class _AgeFilterScreenState extends State<AgeFilterScreen> {
  double _minAge = 18;
  double _maxAge = 100;
  bool _useAgeRange = false;

  @override
  void initState() {
    super.initState();
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      _minAge = cubit.ageMin ?? 18;
      _maxAge = cubit.ageMax ?? 100;
      _useAgeRange = cubit.ageMin != null || cubit.ageMax != null;
    } else {
      final cubit = context.read<HomePageCubit>();
      _minAge = cubit.ageMin?.toDouble() ?? 18;
      _maxAge = cubit.ageMax?.toDouble() ?? 100;
      _useAgeRange = cubit.ageMin != null || cubit.ageMax != null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Age Filter'),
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
                  // Toggle Switch
                  Row(
                    children: [
                      Switch(
                        value: _useAgeRange,
                        onChanged: (value) {
                          setState(() {
                            _useAgeRange = value;
                          });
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
                    const SizedBox(height: 8),
                    Text(
                      'Set the age range for profiles you want to see',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[400]
                            : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Age Range Display
                    Container(
                      width: double.infinity,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: LColors.teal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${_minAge.round()}',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: LColors.teal,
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
                              color: LColors.teal,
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
                          activeColor: LColors.teal,
                          onChanged: (value) {
                            setState(() {
                              _minAge = value;
                              if (_minAge > _maxAge) {
                                _maxAge = _minAge;
                              }
                            });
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
                          activeColor: LColors.teal,
                          onChanged: (value) {
                            setState(() {
                              _maxAge = value;
                              if (_maxAge < _minAge) {
                                _minAge = _maxAge;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ] else ...[
                    // Disabled state
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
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
            ),
          ),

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

  void _resetFilters() {
    setState(() {
      _useAgeRange = false;
      _minAge = 18;
      _maxAge = 100;
    });
  }

  void _applyFilters() {
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      if (_useAgeRange) {
        cubit.ageMin = _minAge;
        cubit.ageMax = _maxAge;
      } else {
        cubit.ageMin = null;
        cubit.ageMax = null;
      }
    } else {
      final cubit = context.read<HomePageCubit>();
      if (_useAgeRange) {
        cubit.ageMin = _minAge;
        cubit.ageMax = _maxAge;
      } else {
        cubit.ageMin = null;
        cubit.ageMax = null;
      }
    }
    Navigator.pop(context);
  }
}
