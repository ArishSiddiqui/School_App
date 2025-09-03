import 'package:flutter/material.dart';
import '../const/color_const.dart';

class QuestionText extends StatelessWidget {
  final String text;
  final VoidCallback? onVideoTap; // to handle video icon tap

  const QuestionText({
    required this.text,
    this.onVideoTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: ColorsConst.textBlack,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.videocam, color: Colors.deepPurple),
          onPressed: onVideoTap ?? () {},
        ),
      ],
    );
  }
}
