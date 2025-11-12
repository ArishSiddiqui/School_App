import 'package:flutter/material.dart';

import '../../../../../config/navigation/navigator.dart';
import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/custom/custom.dart';

class SelectWallConditionDialog extends StatefulWidget {
  final List<Map<String, dynamic>> selectedItems;
  const SelectWallConditionDialog({required this.selectedItems, super.key});

  @override
  State<SelectWallConditionDialog> createState() =>
      _SelectWallConditionDialogState();
}

class _SelectWallConditionDialogState extends State<SelectWallConditionDialog> {
  List<Map<String, dynamic>> _selectedItems = [];

  @override
  void initState() {
    super.initState();
    setState(() {
      _selectedItems = List<Map<String, dynamic>>.from(widget.selectedItems);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenWidth! * 0.6,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        gradient: lightYellowGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Select Wall Condition",
            style: TextStyle(
              color: ColorsConst.textBlack,
              fontWeight: FontWeight.w600,
            ),
          ),
          ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            itemCount: executionRemarks.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final bool isSelected = _selectedItems.any(
                (item) => item["name"] == executionRemarks[index]["name"],
              );
              return InkWell(
                onTap: () {
                  setState(() {
                    if (_selectedItems.any(
                      (item) => item["name"] == executionRemarks[index]["name"],
                    )) {
                      _selectedItems.removeWhere(
                        (item) =>
                            item["name"] == executionRemarks[index]["name"],
                      );
                    } else {
                      _selectedItems.add(executionRemarks[index]);
                    }
                  });
                },
                child: Row(
                  spacing: 8.0,
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      color: isSelected
                          ? ColorsConst.indigo
                          : ColorsConst.iconGrey,
                      size: 22.0,
                    ),
                    Expanded(
                      child: Text(
                        executionRemarks[index]["name"],
                        style: const TextStyle(
                          color: ColorsConst.textGrey2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 8.0),
          ),
          Row(
            spacing: 12.0,
            children: [
              Expanded(
                child: CustomButton(
                  name: "Cancel",
                  onTap: () => Head.back(),
                  variant: ButtonVariant.outlined,
                ),
              ),
              Expanded(
                child: CustomButton(
                  name: "OK",
                  onTap: () => Head.back(_selectedItems),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
