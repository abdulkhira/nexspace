import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

class SkillsFilterScreen extends StatefulWidget {
  final bool isMatchCubit;
  const SkillsFilterScreen({super.key, this.isMatchCubit = false});

  @override
  State<SkillsFilterScreen> createState() => _SkillsFilterScreenState();
}

class _SkillsFilterScreenState extends State<SkillsFilterScreen> {
  final Set<String> _selectedSkills = {};
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredSkills = [];

  final List<String> _allSkills = [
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
    'Analytics 📈',
    'Time Management ⏰',
    'Critical Thinking 🧠',
    'Creativity 💡',
    'Adaptability 🔄',
    'Cloud Computing ☁️',
    'Machine Learning 🤖',
    'Mobile Development 📲',
    'Web Development 🌐',
    'UI/UX Design 📐',
    'Digital Marketing 📣',
    'Social Media 📱',
    'Content Creation 📝',
    'Video Production 🎥',
    'Photography 📷',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      _selectedSkills.addAll(cubit.skills);
    } else {
      final cubit = context.read<HomePageCubit>();
      _selectedSkills.addAll(cubit.skills);
    }
    _filteredSkills = List.from(_allSkills);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      final query = _searchController.text.toLowerCase();
      if (query.isEmpty) {
        _filteredSkills = List.from(_allSkills);
      } else {
        _filteredSkills = _allSkills
            .where((skill) => skill.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Skills Filter'),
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
          // Search Bar
          Container(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search skills...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[700]!
                        : Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: LColors.teal),
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey[50],
              ),
            ),
          ),

          // Selected Count
          if (_selectedSkills.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: LColors.teal.withOpacity(0.1),
              child: Text(
                '${_selectedSkills.length} skill${_selectedSkills.length == 1 ? '' : 's'} selected',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: LColors.teal,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Visual Indication: Selected Skills chips with Spacing
          if (_selectedSkills.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Selected Skills',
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
                  children: _selectedSkills.map((skill) {
                    final skillParts = skill.split(' ');
                    final cleanTitle = skillParts.length > 1
                        ? skillParts.sublist(0, skillParts.length - 1).join(' ')
                        : skill;
                    final emoji = skillParts.length > 1 ? skillParts.last : '';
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
                          _selectedSkills.remove(skill);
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
                  _searchController.text.isEmpty ? 'All Skills' : 'Search Results',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).indicatorColor.withOpacity(0.7),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Skills List
          Expanded(
            child: _filteredSkills.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 48,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[600]
                              : Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No skills found',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[400]
                                : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filteredSkills.length,
                    itemBuilder: (context, index) {
                      final skill = _filteredSkills[index];
                      final isSelected = _selectedSkills.contains(skill);
                      final skillParts = skill.split(' ');
                      final cleanTitle = skillParts.length > 1
                          ? skillParts.sublist(0, skillParts.length - 1).join(' ')
                          : skill;
                      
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
                                  _selectedSkills.remove(skill);
                                } else {
                                  _selectedSkills.add(skill);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Text(
                                    skill.split(' ').last,
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: isSelected ? LColors.teal : Theme.of(context).indicatorColor,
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
                                          _selectedSkills.add(skill);
                                        } else {
                                          _selectedSkills.remove(skill);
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
      _selectedSkills.clear();
      _searchController.clear();
      _filteredSkills = List.from(_allSkills);
    });
  }

  void _applyFilters() {
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      cubit.skills.clear();
      cubit.skills.addAll(_selectedSkills);
    } else {
      final cubit = context.read<HomePageCubit>();
      cubit.skills.clear();
      cubit.skills.addAll(_selectedSkills);
    }
    Navigator.pop(context);
  }
}
