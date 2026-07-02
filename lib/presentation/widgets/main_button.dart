import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class MainButton extends StatelessWidget {
  final void Function()? onTap;
  final Color? bgColor;
  final String title;
  final Color? titleColor;
  final Color? iconColor;
  final String? iconpath;
  final double? titleFontSize;
  final double? iconSize;
  final double? radius;
  final MainAxisAlignment? mainAxisAlignment;
  final Color? borderColor;
  final bool isEnabled;
  final bool isLoading;

  const MainButton({
    super.key,
    this.onTap,
    required this.title,
    this.bgColor,
    this.iconpath,
    this.iconColor,
    this.titleColor,
    this.radius,
    this.iconSize,
    this.titleFontSize,
    this.mainAxisAlignment,
    this.borderColor,
    this.isEnabled = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool active = isEnabled && !isLoading;
    return ElevatedButton(
        style: Theme.of(context).elevatedButtonTheme.style!.copyWith(
            backgroundColor: WidgetStatePropertyAll(active ? bgColor : null),
            side: (borderColor != null && active)
                ? WidgetStatePropertyAll(BorderSide(color: borderColor!, width: 1.2))
                : null,
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius ?? 12)))),
        onPressed: active ? (onTap ?? () {}) : null,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.center,
                children: [
                  iconpath?.isEmpty ?? true
                      ? const SizedBox()
                      : SvgPicture.asset(
                          iconpath!,
                          height: iconSize ?? 25,
                          color: active ? iconColor : Colors.grey.shade500,
                        ),
                  iconpath?.isEmpty ?? true
                      ? const SizedBox()
                      : const SizedBox(
                          width: 8,
                        ),
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                          fontSize: titleFontSize ?? 18,
                          fontWeight: FontWeight.w600,
                          color: active ? (titleColor ?? Colors.white) : Colors.grey.shade500),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ));
  }
}

