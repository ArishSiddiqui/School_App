import 'package:flutter/material.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import 'widgets/widgets.dart';

class AddObjectPage extends StatelessWidget {
  const AddObjectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: ColorsConst.primary),
            onPressed: () {},
            child: const Text(
              "Save",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          backgroundColor: ColorsConst.white,
          isScrollControlled: true,
          constraints: BoxConstraints(maxHeight: screenHeight! * 0.7),
          isDismissible: false,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(24.0),
          ),
          context: context,
          builder: (context) => const AddObjectForm(),
        ),
        backgroundColor: ColorsConst.primary,
        foregroundColor: ColorsConst.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          "Add Objects",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const QuestionText(text: "Wall Measurements"),
            const SizedBox(height: 16.0),
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                  color: ColorsConst.bgGrey,
                ),
              ),
            ),
            const SizedBox(height: 70.0),
          ],
        ),
      ),
    );
  }
}
