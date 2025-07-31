import 'package:flutter/material.dart';

import '../const/color_const.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final void Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  const CustomTextField({
    required this.label,
    this.hint,
    this.onChanged,
    this.validator,
    this.controller,
    this.keyboardType,
    super.key,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  final OutlineInputBorder borderDeco = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8.0),
    borderSide: const BorderSide(color: ColorsConst.borderGrey, width: 1.0),
  );

  final OutlineInputBorder focusedBorderDeco = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8.0),
    borderSide: const BorderSide(color: ColorsConst.primary, width: 1.0),
  );

  final OutlineInputBorder errorBorderDeco = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8.0),
    borderSide: const BorderSide(color: ColorsConst.warningRed, width: 1.0),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: ColorsConst.textBlack,
          ),
        ),
        const SizedBox(height: 7.0),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          onChanged: widget.onChanged,
          style: const TextStyle(color: ColorsConst.textBlack),
          keyboardType: widget.keyboardType,
          decoration: InputDecoration(
            isCollapsed: true,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 11.0,
              horizontal: 15.0,
            ),
            hintText: widget.hint,
            hintStyle: const TextStyle(color: ColorsConst.textGrey),
            border: borderDeco,
            enabledBorder: borderDeco,
            disabledBorder: borderDeco,
            errorBorder: errorBorderDeco,
            focusedErrorBorder: errorBorderDeco,
            focusedBorder: focusedBorderDeco,
          ),
        ),
      ],
    );
  }
}
