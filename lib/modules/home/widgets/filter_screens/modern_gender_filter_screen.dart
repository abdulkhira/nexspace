import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';

class ModernGenderFilterScreen extends StatefulWidget {
  final bool isMatchCubit;
  const ModernGenderFilterScreen({super.key, this.isMatchCubit = false});

  @override
  State<ModernGenderFilterScreen> createState() => _ModernGenderFilterScreenState();
}

class _ModernGenderFilterScreenState extends State<ModernGenderFilterScreen>
    with TickerProviderStateMixin {
  String? _selectedGender;
  late AnimationController _animationController;
  late List<Animation<double>> _animations;

  final List<Map<String, String>> _genderOptions = [
    {
      'value': '',
      'title': 'Any',
      'description': 'Show all genders',
      'icon': 'group',
    },
    {
      'value': 'Male',
      'title': 'Men',
      'description': 'Show men only',
      'icon': 'man',
    },
    {
      'value': 'Female',
      'title': 'Women',
      'description': 'Show women only',
      'icon': 'woman',
    },
    {
      'value': 'Other',
      'title': 'Other',
      'description': 'Show non-binary genders',
      'icon': 'transgender',
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      _selectedGender = cubit.gender;
    } else {
      final cubit = context.read<HomePageCubit>();
      _selectedGender = cubit.gender;
    }
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _animations = List.generate(4, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.1,
            0.4 + (index * 0.1),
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
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          // Section Header
          _buildSectionHeader(context),
          
          // Selection List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: _genderOptions.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final option = _genderOptions[index];
                final isSelected = (_selectedGender == null && option['value'] == '') ||
                                 (_selectedGender == option['value']);
                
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
                        child: _buildGenderOptionCard(
                          context:context,
                          option: option,
                          isSelected: isSelected,
                          onTap: () => _selectGender(option['value']!),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          
          // Footer
          _buildFooter(context),
        ],
      ),
    );
  }
 
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.chevron_left),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text('Gender Filter'),
      actions: [
        TextButton(
          onPressed: _resetFilters,
          child: Text(
            'Reset',
            style: TextStyle(
              color: LColors.teal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Show me',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: LColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select the gender you want to see in your discovery',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: LColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderOptionCard({
    required BuildContext context,
    required Map<String, String> option,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
              ? LColors.surfaceContainerLowest
              : LColors.surfaceContainerLow,
          border: Border.all(
            color: isSelected 
                ? LColors.primary 
                : LColors.outlineVariant.withOpacity(0.3),
            width: isSelected ? 2 : 2,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: LColors.primary.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Icon Container
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? LColors.primary.withOpacity(0.2)
                    : LColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getIconData(option['icon']!),
                color: isSelected 
                    ? LColors.primary 
                    : LColors.onSurfaceVariant,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            
            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option['title']!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected 
                          ? LColors.onSurface 
                          : LColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option['description']!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: LColors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            
            // Radio Indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected 
                      ? LColors.primary 
                      : LColors.outlineVariant,
                  width: 2,
                ),
                color: isSelected ? LColors.primary : Colors.transparent,
              ),
              child: Center(
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  scale: isSelected ? 1.0 : 0.0,
                  child: Icon(
                    Icons.check,
                    color: LColors.onPrimary,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.08)
                : Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Apply Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _applyFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: LColors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Apply',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          // Cancel Button
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: LColors.teal,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'group':
        return Icons.group;
      case 'man':
        return Icons.man;
      case 'woman':
        return Icons.woman;
      case 'transgender':
        return Icons.transgender;
      default:
        return Icons.person;
    }
  }

  void _selectGender(String value) {
    setState(() {
      _selectedGender = value.isEmpty ? null : value;
    });
    
    // Add haptic feedback
    HapticFeedback.lightImpact();
  }

  void _resetFilters() {
    setState(() {
      _selectedGender = null;
    });
  }

  void _applyFilters() {
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      cubit.gender = _selectedGender;
    } else {
      final cubit = context.read<HomePageCubit>();
      cubit.gender = _selectedGender;
    }
    Navigator.pop(context);
  }
}
