import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

class IndustryFilterScreen extends StatefulWidget {
  final bool isMatchCubit;
  const IndustryFilterScreen({super.key, this.isMatchCubit = false});

  @override
  State<IndustryFilterScreen> createState() => _IndustryFilterScreenState();
}

class _IndustryFilterScreenState extends State<IndustryFilterScreen> {
  final Set<String> _selectedIndustries = {};
  final List<String> _industries = [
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
    'Agriculture 🌾',
    'Transportation 🚚',
    'Construction 🏗️',
    'Retail 🛍️',
    'Energy ⚡',
    'Pharmaceutical 💊',
    'Aerospace ✈️',
    'Telecommunications 📱',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      _selectedIndustries.addAll(cubit.industry);
    } else {
      final cubit = context.read<HomePageCubit>();
      _selectedIndustries.addAll(cubit.industry);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Industry Filter'),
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
          // Selected Count
          if (_selectedIndustries.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: LColors.teal.withOpacity(0.1),
              child: Text(
                '${_selectedIndustries.length} industry${_selectedIndustries.length == 1 ? 'y' : 'ies'} selected',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: LColors.teal,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Visual Indication: Selected Industries chips with Spacing
          if (_selectedIndustries.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Selected Industries',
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
                  children: _selectedIndustries.map((industry) {
                    final industryParts = industry.split(' ');
                    final cleanTitle = industryParts.length > 1
                        ? industryParts.sublist(0, industryParts.length - 1).join(' ')
                        : industry;
                    final emoji = industryParts.length > 1 ? industryParts.last : '';
                    return Chip(
                      label: Text(
                        '$emoji $cleanTitle',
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
                          _selectedIndustries.remove(industry);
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
                  'All Industries',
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
              itemCount: _industries.length,
              itemBuilder: (context, index) {
                final industry = _industries[index];
                final isSelected = _selectedIndustries.contains(industry);
                final industryParts = industry.split(' ');
                final cleanTitle = industryParts.length > 1
                    ? industryParts.sublist(0, industryParts.length - 1).join(' ')
                    : industry;
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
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
                            _selectedIndustries.remove(industry);
                          } else {
                            _selectedIndustries.add(industry);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isSelected ? LColors.teal.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  industry.split(' ').last,
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                cleanTitle,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
                                ),
                              ),
                            ),
                            Checkbox(
                              value: isSelected,
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedIndustries.add(industry);
                                  } else {
                                    _selectedIndustries.remove(industry);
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

  void _resetFilters() {
    setState(() {
      _selectedIndustries.clear();
    });
  }

  void _applyFilters() {
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      cubit.industry.clear();
      cubit.industry.addAll(_selectedIndustries);
    } else {
      final cubit = context.read<HomePageCubit>();
      cubit.industry.clear();
      cubit.industry.addAll(_selectedIndustries);
    }
    Navigator.pop(context);
  }
}
