import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';

class LoadingIndicator extends StatelessWidget {
  final double size;
  final Color? color;

  const LoadingIndicator({
    super.key,
    this.size = 40,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          color: color ?? LColors.teal,
          strokeWidth: 3,
        ),
      ),
    );
  }
}
