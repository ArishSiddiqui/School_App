import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/wall_riverpod.dart';
import 'widgets/widgets.dart';

class AddObjectPage extends ConsumerWidget {
  const AddObjectPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wallProvider);
    final notifier = ref.read(wallProvider.notifier);

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: ColorsConst.primary),
            onPressed: () {},
            child: const Text(
              "Update",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          backgroundColor: ColorsConst.white,
          isScrollControlled: true,
          constraints: BoxConstraints(maxHeight: screenHeight! * 0.8),
          isDismissible: false,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(24.0),
          ),
          context: context,
          builder: (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: AddObjectForm(
              wallHeight: state.height!,
              wallWidth: state.width!,
            ),
          ),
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
        child: Column(
          // padding: const EdgeInsets.all(16.0),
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
                child: state.height == null || state.width == null
                    ? null
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final parentWidth = constraints.maxWidth;
                          final parentHeight = constraints.maxHeight;

                          final rectWidth = state.width!;
                          final rectHeight = state.height!;

                          // Scale factor so rectangle fits inside container
                          final scale = [
                            parentWidth / rectWidth,
                            parentHeight / rectHeight,
                          ].reduce((a, b) => a < b ? a : b);
                          print(scale);
                          final scaledWidth = rectWidth * scale;
                          final scaledHeight = rectHeight * scale;

                          return InteractiveViewer(
                            minScale: scale > 1 ? 0.5 : scale,
                            maxScale: scale * 9.0,
                            boundaryMargin: const EdgeInsets.all(
                              double.infinity,
                            ),
                            child: Center(
                              child: Transform.scale(
                                scale: scale > 1 ? 0.5 : scale,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    // Rectangle
                                    Container(
                                      height: scaledHeight,
                                      width: scaledWidth,
                                      decoration: const BoxDecoration(
                                        color: ColorsConst.white,
                                        boxShadow: [
                                          BoxShadow(
                                            offset: Offset(2, 2),
                                            blurRadius: 4.0,
                                            spreadRadius: 0.0,
                                            color: ColorsConst.disabledGrey,
                                          ),
                                        ],
                                      ),
                                    ),

                                    // --- Width Label ---
                                    Positioned(
                                      top: -20,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          border: Border(
                                            left: BorderSide(
                                              color: ColorsConst.iconGrey,
                                            ),
                                            right: BorderSide(
                                              color: ColorsConst.iconGrey,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.arrow_back_rounded,
                                              size: 16.0,
                                              color: ColorsConst.iconGrey,
                                            ),
                                            const Spacer(),
                                            Text(
                                              "$rectWidth in",
                                              style: const TextStyle(
                                                color:
                                                    ColorsConst.textDarkBlack,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const Spacer(),
                                            const Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 16.0,
                                              color: ColorsConst.iconGrey,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    // --- Height Label ---
                                    Positioned(
                                      left: -20,
                                      top: 0,
                                      bottom: 0,
                                      child: RotatedBox(
                                        quarterTurns: -1,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            border: Border(
                                              left: BorderSide(
                                                color: ColorsConst.iconGrey,
                                              ),
                                              right: BorderSide(
                                                color: ColorsConst.iconGrey,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.arrow_back_rounded,
                                                size: 16.0,
                                                color: ColorsConst.iconGrey,
                                              ),
                                              const Spacer(),
                                              Text(
                                                "$rectHeight in",
                                                style: const TextStyle(
                                                  color:
                                                      ColorsConst.textDarkBlack,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const Spacer(),
                                              const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 16.0,
                                                color: ColorsConst.iconGrey,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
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
