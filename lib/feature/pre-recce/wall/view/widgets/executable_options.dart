import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class ExecutableOptions extends StatelessWidget {
  final bool groupValue;
  final bool isSynced;
  final void Function(bool?)? onChanged;
  const ExecutableOptions({
    required this.groupValue,
    required this.isSynced,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: RadioListTile<bool>(
            contentPadding: const EdgeInsets.all(0),
            value: true,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            title: const Text(
              "Yes",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: ColorsConst.textBlack,
              ),
            ),
            groupValue: groupValue,
            onChanged: isSynced ? null : onChanged,
          ),
        ),
        Expanded(
          child: RadioListTile<bool>(
            contentPadding: const EdgeInsets.all(0),
            value: false,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            title: const Text(
              "No",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: ColorsConst.textBlack,
              ),
            ),
            groupValue: groupValue,
            onChanged: isSynced ? null : onChanged,
          ),
        ),
      ],
    );
  }
}
