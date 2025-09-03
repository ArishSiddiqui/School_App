import 'package:can_image/core/const/color_const.dart';
import 'package:flutter/material.dart';

class CustomCardbox extends StatelessWidget {
  final String title;
  final IconData? icon;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor; // 👈 new

  const CustomCardbox({
    Key? key,
    required this.title,
    this.icon,
    required this.onTap,
    this.backgroundColor = const Color(0xFFF5F0FF),
    this.borderColor = Colors.transparent, // default no border
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: ColorsConst.violet.withOpacity(0.2),
              blurRadius: 0,
              spreadRadius: 1,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            if (icon != null)
              Icon(
                icon,
                color: Colors.deepPurple,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
