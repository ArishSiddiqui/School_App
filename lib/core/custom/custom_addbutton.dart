import 'package:flutter/material.dart';
import '../../core/const/color_const.dart';

class customaddbutton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool disable;
  final Color? backgroundColor;
  final Color? textColor;

  const customaddbutton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.disable = false,
    this.backgroundColor,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: disable
              ? ColorsConst.borderGrey
              : backgroundColor ?? ColorsConst.violet,
          foregroundColor: textColor ?? ColorsConst.white,
          padding: const EdgeInsets.symmetric(vertical: 16,),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: disable ? null : onPressed,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
