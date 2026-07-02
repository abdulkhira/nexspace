import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';

class LanguagesFilterScreen extends StatefulWidget {
  final bool isMatchCubit;
  const LanguagesFilterScreen({super.key, this.isMatchCubit = false});

  @override
  State<LanguagesFilterScreen> createState() => _LanguagesFilterScreenState();
}

class _LanguagesFilterScreenState extends State<LanguagesFilterScreen> {
  final Set<String> _selectedLanguages = {};
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredLanguages = [];

  final List<String> _allLanguages = [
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
    'Dutch',
    'Turkish',
    'Polish',
    'Thai',
    'Vietnamese',
    'Indonesian',
    'Malay',
    'Filipino',
    'Swedish',
    'Norwegian',
    'Danish',
    'Finnish',
    'Greek',
    'Czech',
    'Hungarian',
    'Romanian',
    'Ukrainian',
    'Hebrew',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      _selectedLanguages.addAll(cubit.languages);
    } else {
      final cubit = context.read<HomePageCubit>();
      _selectedLanguages.addAll(cubit.languages);
    }
    _filteredLanguages = List.from(_allLanguages);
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
        _filteredLanguages = List.from(_allLanguages);
      } else {
        _filteredLanguages = _allLanguages
            .where((language) => language.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Languages Filter'),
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
                hintText: 'Search languages...',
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
          if (_selectedLanguages.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: LColors.teal.withOpacity(0.1),
              child: Text(
                '${_selectedLanguages.length} language${_selectedLanguages.length == 1 ? '' : 's'} selected',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: LColors.teal,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Visual Indication: Selected Languages chips with Spacing
          if (_selectedLanguages.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Selected Languages',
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
                  children: _selectedLanguages.map((lang) {
                    return Chip(
                      label: Text(
                        '${_getLanguageFlag(lang)} $lang',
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
                          _selectedLanguages.remove(lang);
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
          ],

          // Section Title: All Languages / Search Results
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _searchController.text.isEmpty ? 'All Languages' : 'Search Results',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).indicatorColor.withOpacity(0.7),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Languages List
          Expanded(
            child: _filteredLanguages.isEmpty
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
                          'No languages found',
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
                    itemCount: _filteredLanguages.length,
                    itemBuilder: (context, index) {
                      final language = _filteredLanguages[index];
                      final isSelected = _selectedLanguages.contains(language);
                      final flag = _getLanguageFlag(language);
                      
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
                                  _selectedLanguages.remove(language);
                                } else {
                                  _selectedLanguages.add(language);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Text(
                                    flag,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      language,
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
                                          _selectedLanguages.add(language);
                                        } else {
                                          _selectedLanguages.remove(language);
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

  String _getLanguageFlag(String language) {
    switch (language) {
      case 'English': return '🇺🇸';
      case 'Spanish': return '🇪🇸';
      case 'French': return '🇫🇷';
      case 'German': return '🇩🇪';
      case 'Mandarin': return '🇨🇳';
      case 'Japanese': return '🇯🇵';
      case 'Korean': return '🇰🇷';
      case 'Portuguese': return '🇵🇹';
      case 'Russian': return '🇷🇺';
      case 'Arabic': return '🇸🇦';
      case 'Hindi': return '🇮🇳';
      case 'Italian': return '🇮🇹';
      case 'Dutch': return '🇳🇱';
      case 'Turkish': return '🇹🇷';
      case 'Polish': return '🇵🇱';
      case 'Thai': return '🇹🇭';
      case 'Vietnamese': return '🇻🇳';
      case 'Indonesian': return '🇮🇩';
      case 'Malay': return '🇲🇾';
      case 'Filipino': return '🇵🇭';
      case 'Swedish': return '🇸🇪';
      case 'Norwegian': return '🇳🇴';
      case 'Danish': return '🇩🇰';
      case 'Finnish': return '🇫🇮';
      case 'Greek': return '🇬🇷';
      case 'Czech': return '🇨🇿';
      case 'Hungarian': return '🇭🇺';
      case 'Romanian': return '🇷🇴';
      case 'Ukrainian': return '🇺🇦';
      case 'Hebrew': return '🇮🇱';
      default: return '🌐';
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedLanguages.clear();
      _searchController.clear();
      _filteredLanguages = List.from(_allLanguages);
    });
  }

  void _applyFilters() {
    if (widget.isMatchCubit) {
      final cubit = context.read<MatchCubit>();
      cubit.languages.clear();
      cubit.languages.addAll(_selectedLanguages);
    } else {
      final cubit = context.read<HomePageCubit>();
      cubit.languages.clear();
      cubit.languages.addAll(_selectedLanguages);
    }
    Navigator.pop(context);
  }
}
