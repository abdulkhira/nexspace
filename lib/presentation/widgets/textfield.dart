import 'package:nexspace/core/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

class TextFieldPro extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextAlign? textalingn;
  final String? suffixIconPath;
  final String? prefixIconIconPath;
  final String? prefix;
  final List<TextInputFormatter>? format;
  final int? maxline;
  final TextInputType? inputType;
  final void Function(String)? onChangee;
  final bool? readOnly;
  final bool? obscureText;
  final void Function()? ontapp;
  final void Function()? surfixOntap;
  final bool? enabledd;
  final String? labelText;
  final Color? svgColor;
  final TextCapitalization? textCapitalization;
  final FocusNode? focusNode;
  final String? errorText;
  const TextFieldPro(
      {super.key,
      required this.controller,
      required this.hintText,
      this.textalingn,
      this.focusNode,
      this.suffixIconPath,
      this.onChangee,
      this.format,
      this.prefix,
      this.inputType,
      this.maxline,
      this.readOnly,
      this.ontapp,
      this.enabledd,
      this.prefixIconIconPath,
      this.surfixOntap,
      this.obscureText,
      this.labelText,
      this.svgColor,
      this.textCapitalization,
      this.errorText});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null && labelText!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              labelText ?? "",
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
            ),
          ),
        TextFormField(
          onTap: ontapp ?? () {},
          maxLines: maxline ?? 1,
          focusNode: focusNode,
          obscureText: obscureText ?? false,
          enabled: enabledd ?? true,
          minLines: 1,
          inputFormatters: format ?? [],
          onChanged: onChangee,
          readOnly: readOnly ?? false,
          style: Theme.of(context).textTheme.bodyMedium,
          controller: controller,
          textAlign: textalingn ?? TextAlign.center,
          textAlignVertical: TextAlignVertical.center,
          keyboardType: inputType ?? TextInputType.name,
          textCapitalization: textCapitalization ?? TextCapitalization.none,
          decoration: InputDecoration(
              fillColor: Theme.of(context).cardColor,
              filled: true,
              prefixIcon: prefixIconIconPath?.isNotEmpty ?? false
                  ? SizedBox(
                      height: 25,
                      width: 25,
                      child: Center(
                        child: SvgPicture.asset(
                          prefixIconIconPath!,
                          height: 25,
                          width: 25,
                          colorFilter: ColorFilter.mode(
                              Theme.of(context).indicatorColor,
                              BlendMode.srcIn),
                        ),
                      ),
                    )
                  : null,
              suffixIcon: suffixIconPath?.isNotEmpty ?? false
                  ? InkWell(
                      onTap: surfixOntap,
                      child: SizedBox(
                        height: 25,
                        width: 25,
                        child: Center(
                          child: SvgPicture.asset(
                            suffixIconPath!,
                            height: 25,
                            width: 25,
                            colorFilter: ColorFilter.mode(
                                svgColor ?? Theme.of(context).indicatorColor,
                                BlendMode.srcIn),
                          ),
                        ),
                      ),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    BorderSide(color: Theme.of(context).dividerTheme.color!),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    BorderSide(color: Theme.of(context).dividerTheme.color!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    BorderSide(color: Theme.of(context).dividerTheme.color!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: LColors.teal),
              ),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
              hintText: hintText,
              errorText: errorText,
              prefix: Text(prefix ?? ""),
              prefixStyle: Theme.of(context).textTheme.bodyMedium,
              hintStyle: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: LColors.textSecondary)),
        )
      ],
    );
  }
}
