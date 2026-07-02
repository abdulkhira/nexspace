import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

class GenderFilterScreen extends StatefulWidget {
  const GenderFilterScreen({super.key});

  @override
  State<GenderFilterScreen> createState() => _GenderFilterScreenState();
}

class _GenderFilterScreenState extends State<GenderFilterScreen> {
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomePageCubit>();
    _selectedGender = cubit.gender;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gender Filter'),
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
                    'Show me',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select the gender you want to see in your discovery',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Gender Options
                  _buildGenderOption('Any', Icons.people_outline, 'Show all genders'),
                  _buildGenderOption('Man', Icons.man_outlined, 'Show men only'),
                  _buildGenderOption('Woman', Icons.woman_outlined, 'Show women only'),
                  _buildGenderOption('Other', Icons.transgender_outlined, 'Show non-binary genders'),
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

  Widget _buildGenderOption(String gender, IconData icon, String description) {
    final isSelected = _selectedGender == gender || (_selectedGender == null && gender == 'Any');
    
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
              _selectedGender = gender == 'Any' ? null : gender;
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
                    icon,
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
                        gender,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Radio<String>(
                  value: gender == 'Any' ? '' : gender,
                  groupValue: _selectedGender ?? '',
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = (value != null && value.isEmpty) ? null : value;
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

  void _resetFilters() {
    setState(() {
      _selectedGender = null;
    });
  }

  void _applyFilters() {
    final cubit = context.read<HomePageCubit>();
    cubit.gender = _selectedGender;
    Navigator.pop(context);
  }
}
