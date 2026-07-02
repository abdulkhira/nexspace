import 'package:flutter/material.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../language/localization/app_localization.dart';

class SelectAgeWidget extends StatefulWidget {
  final OnBordingProvider onBordingProvider;
  final OnbordingCubit onbordingCubit;

  const SelectAgeWidget({
    super.key,
    required this.onBordingProvider,
    required this.onbordingCubit,
  });

  @override
  State<SelectAgeWidget> createState() => _SelectAgeWidgetState();
}

class _SelectAgeWidgetState extends State<SelectAgeWidget> {
  late DateTime _selectedDate;

  final List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  late FixedExtentScrollController _dayController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;

  late List<int> _years;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.onBordingProvider.bdatePicker ?? DateTime(1997, 12, 24);
    final currentYear = DateTime.now().year;
    _years = List.generate(83, (i) => currentYear - 18 - i); // 18 to 100

    _dayController = FixedExtentScrollController(initialItem: _selectedDate.day - 1);
    _monthController = FixedExtentScrollController(initialItem: _selectedDate.month - 1);
    _yearController = FixedExtentScrollController(
        initialItem: _years.indexOf(_selectedDate.year).clamp(0, _years.length - 1));
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  void _updateDate(int day, int month, int year) {
    final maxDay = _daysInMonth(year, month);
    final safeDay = day.clamp(1, maxDay);
    _selectedDate = DateTime(year, month, safeDay);
    widget.onBordingProvider.updatebdate(_selectedDate);
  }

  Widget _buildColumn({
    required FixedExtentScrollController controller,
    required List<String> items,
    required void Function(int) onSelected,
  }) {
    return Expanded(
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 52,
        physics: const FixedExtentScrollPhysics(),
        perspective: 0.003,
        diameterRatio: 1.4,
        onSelectedItemChanged: onSelected,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: items.length,
          builder: (context, index) {
            final isSelected = controller.hasClients &&
                controller.selectedItem == index;
            return Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: isSelected ? 24 : 18,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected ? LColors.teal : Colors.grey.shade400,
                ),
                child: Text(items[index]),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = List.generate(
        _daysInMonth(_selectedDate.year, _selectedDate.month), (i) => '${i + 1}');
    final months = _months;
    final years = _years.map((y) => '$y').toList();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)?.translate("How old are you? 📅") ??
                  "How old are you? 📅",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizBoxH(size: 0.012),
            Text(
              AppLocalizations.of(context)?.translate(
                      "Share your birthdate so we can show your age, your full birthday stays private") ??
                  "Share your birthdate so we can show your age, your full birthday stays private",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: LColors.textSecondary),
            ),
            const SizBoxH(size: 0.024),

            // Selected date display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(
                color: LColors.teal.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.onBordingProvider.bdatePicker == null
                    ? (AppLocalizations.of(context)?.translate("Select your date of birth") ?? "Select your date of birth")
                    : '${_months[_selectedDate.month - 1]} ${_selectedDate.day}, ${_selectedDate.year}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: LColors.teal,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizBoxH(size: 0.018),

            // Column headers
            Row(
              children: ['Day', 'Month', 'Year'].map((label) => Expanded(
                child: Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                    letterSpacing: 1.2,
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 8),

            // Wheel pickers
            Stack(
              alignment: Alignment.center,
              children: [
                // Selection highlight bar
                IgnorePointer(
                  child: Container(
                    height: 52,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: LColors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(
                  height: 260,
                  child: Row(
                    children: [
                      // Day
                      StatefulBuilder(builder: (ctx, ss) {
                        return _buildColumn(
                          controller: _dayController,
                          items: days,
                          onSelected: (i) {
                            ss(() {});
                            _updateDate(i + 1, _selectedDate.month, _selectedDate.year);
                            setState(() {});
                          },
                        );
                      }),
                      // Month
                      StatefulBuilder(builder: (ctx, ss) {
                        return _buildColumn(
                          controller: _monthController,
                          items: months,
                          onSelected: (i) {
                            ss(() {});
                            _updateDate(_selectedDate.day, i + 1, _selectedDate.year);
                            setState(() {});
                          },
                        );
                      }),
                      // Year
                      StatefulBuilder(builder: (ctx, ss) {
                        return _buildColumn(
                          controller: _yearController,
                          items: years,
                          onSelected: (i) {
                            ss(() {});
                            _updateDate(_selectedDate.day, _selectedDate.month, _years[i]);
                            setState(() {});
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
