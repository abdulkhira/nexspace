import 'package:flutter/material.dart';

class NetworkSwitch extends StatelessWidget {
  const NetworkSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  static const double _width = 52;
  static const double _height = 28;
  static const double _thumbSize = 24;
  static const Color _trackColor = Color(0xff24BAA5); // teal/cyan
  static const Color _trackColorOff = Color(0xffE2E8F0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: _width,
        height: _height,
        decoration: BoxDecoration(
          color: value ? _trackColor : _trackColorOff,
          borderRadius: BorderRadius.circular(_height / 2),
        ),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Container(
          width: _thumbSize,
          height: _thumbSize,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: value
              ? Center(
                  child: Text(
                    "ON",
                    style: TextStyle(
                      color: _trackColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
