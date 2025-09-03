import 'package:can_image/core/const/app_const.dart';
import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class PositionTextField extends StatefulWidget {
  final IconData icon;
  final void Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final bool canEdit;
  const PositionTextField({
    required this.icon,
    this.onChanged,
    this.validator,
    this.controller,
    this.canEdit = true,
    super.key,
  });

  @override
  State<PositionTextField> createState() => PositionTextFieldState();
}

class PositionTextFieldState extends State<PositionTextField> {
  late FocusNode _focusNode;
  bool hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        hasFocus = _focusNode.hasFocus;
      });
    });
  }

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
    return SizedBox(
      width: screenWidth! * 0.25,
      child: Row(
        spacing: 4.0,
        children: [
          Expanded(
            child: TextFormField(
              enabled: widget.canEdit,
              focusNode: _focusNode,
              controller: widget.controller,
              validator: widget.validator,
              onChanged: widget.onChanged,
              style: const TextStyle(color: ColorsConst.textBlack),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                isCollapsed: true,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 11.0,
                  horizontal: 15.0,
                ),
                // suffixIcon: ,
                hintText: "in",
                hintStyle: const TextStyle(color: ColorsConst.textGrey),
                border: borderDeco,
                enabledBorder: borderDeco,
                disabledBorder: borderDeco,
                errorBorder: errorBorderDeco,
                focusedErrorBorder: errorBorderDeco,
                focusedBorder: focusedBorderDeco,
              ),
            ),
          ),
          Icon(
            widget.icon,
            color: hasFocus ? ColorsConst.primary : ColorsConst.iconGrey,
          ),
        ],
      ),
    );
  }
}
