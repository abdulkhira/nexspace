import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

class SeniorityFilterScreen extends StatefulWidget {
  final bool isMatchCubit;
  const SeniorityFilterScreen({super.key, this.isMatchCubit = false});

  @override
  State<SeniorityFilterScreen> createState() => _SeniorityFilterScreenState();
}

class _SeniorityFilterScreenState extends State<SeniorityFilterScreen> {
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
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      _selectedSeniority.addAll(cubit.seniority);
    } else {
      final cubit = context.read<HomePageCubit>();
      _selectedSeniority.addAll(cubit.seniority);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seniority Filter'),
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
          // Header Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.05)
                : LColors.teal.withOpacity(0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Experience Level',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: LColors.teal,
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: LColors.teal.withOpacity(0.1),
              child: Text(
                '${_selectedSeniority.length} level${_selectedSeniority.length == 1 ? '' : 's'} selected',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: LColors.teal,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Visual Indication: Selected Experience Levels chips with Spacing
          if (_selectedSeniority.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Selected Experience Levels',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).indicatorColor.withOpacity(0.7),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedSeniority.map((level) {
                    return Chip(
                      label: Text(
                        level,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: LColors.teal,
                      deleteIcon: const Icon(Icons.close, size: 14, color: Colors.white),
                      onDeleted: () {
                        setState(() {
                          _selectedSeniority.remove(level);
                        });
                      },
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide.none,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'All Experience Levels',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).indicatorColor.withOpacity(0.7),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _seniorityLevels.length,
              itemBuilder: (context, index) {
                final seniority = _seniorityLevels[index];
                final isSelected = _selectedSeniority.contains(seniority);
                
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
                          if (isSelected) {
                            _selectedSeniority.remove(seniority);
                          } else {
                            _selectedSeniority.add(seniority);
                          }
                        });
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
                                color: isSelected ? LColors.teal.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _getSeniorityIcon(seniority),
                                color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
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
                                      color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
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
                            Checkbox(
                              value: isSelected,
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedSeniority.add(seniority);
                                  } else {
                                    _selectedSeniority.remove(seniority);
                                  }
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
              },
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

  void _resetFilters() {
    setState(() {
      _selectedSeniority.clear();
    });
  }

  void _applyFilters() {
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      cubit.seniority.clear();
      cubit.seniority.addAll(_selectedSeniority);
    } else {
      final cubit = context.read<HomePageCubit>();
      cubit.seniority.clear();
      cubit.seniority.addAll(_selectedSeniority);
    }
    Navigator.pop(context);
  }
}
