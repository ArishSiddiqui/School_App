import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/wall_riverpod.dart';
import 'widgets/widgets.dart';

class WallPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> roomData;
  final String wallName;
  final Map<String, dynamic>? wallData;
  const WallPage({
    required this.roomData,
    required this.wallName,
    this.wallData,
    super.key,
  });

  @override
  ConsumerState<WallPage> createState() => WallPageState();
}

class WallPageState extends ConsumerState<WallPage> {
  final TextEditingController heightController = TextEditingController();
  final TextEditingController widthController = TextEditingController();
  final GlobalKey<FormState> _wallKey = GlobalKey<FormState>();
  @override
  initState() {
    super.initState();
    // WidgetsBinding.instance.addPostFrameCallback(
    //   (_) async => await ref
    //       .read(planProvider.notifier)
    //       .loadPlansByProjectID(projectID: widget.projectID),
    // );
  }

  @override
  Widget build(BuildContext context) {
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
              "Save",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_wallKey.currentState?.validate() ?? false) {
            notifier.goToAddObjectPage();
          }
        },
        backgroundColor: ColorsConst.primary,
        foregroundColor: ColorsConst.white,
        icon: const Icon(Icons.arrow_forward_rounded),
        label: const Text(
          "Add Objects",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: state.status == ApiStatus.loading
            ? const CustomLoader()
            : Form(
                key: _wallKey,
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Text(
                      widget.wallName,
                      style: const TextStyle(
                        fontSize: 20.0,
                        color: ColorsConst.textDarkBlack,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      "${widget.roomData["roomtype"]} - ${widget.roomData["roomname"]}",
                      style: const TextStyle(
                        fontSize: 16.0,
                        color: ColorsConst.textBlack,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    const QuestionText(text: "Is Wall Executable"),
                    ExecutableOptions(
                      groupValue: state.isExecutable,
                      onChanged: notifier.updateIsExecutable,
                    ),
                    const SizedBox(height: 8.0),
                    const CustomTextField(label: "Remark", maxLines: 3),
                    const SizedBox(height: 16.0),
                    const QuestionText(text: "Wall Video"),
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: GestureDetector(
                        onTap: () {},
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 16.0),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(
                              color: ColorsConst.primary.withValues(
                                alpha: 0.15,
                              ),
                            ),
                            color: ColorsConst.primary.withValues(alpha: 0.125),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.videocam_rounded,
                                color: ColorsConst.primary,
                                size: 36.0,
                              ),
                              SizedBox(height: 8.0),
                              Text(
                                "Video Upload",
                                style: TextStyle(
                                  color: ColorsConst.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const QuestionText(text: "Wall Photos"),
                    const SizedBox(height: 16.0),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 6,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 4.0,
                            mainAxisSpacing: 4.0,
                          ),
                      itemBuilder: (context, index) => Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(
                            color: ColorsConst.primary.withValues(alpha: 0.15),
                          ),
                          color: ColorsConst.primary.withValues(alpha: 0.125),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    Row(
                      spacing: 16.0,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: heightController,
                            onChanged: (height) => notifier.calculateArea(
                              height: height,
                              width: widthController.text,
                            ),
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Required";
                              }
                              return null;
                            },
                            label: "Height",
                            hint: "in",
                          ),
                        ),
                        Expanded(
                          child: CustomTextField(
                            controller: widthController,
                            onChanged: (width) => notifier.calculateArea(
                              width: width,
                              height: heightController.text,
                            ),
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Required";
                              }
                              return null;
                            },
                            label: "Width",
                            hint: "in",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    RichText(
                      text: TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Area: ',
                            style: TextStyle(
                              color: ColorsConst.textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (state.area != null && state.area! > 0.0) ...[
                            TextSpan(
                              text: "${state.area} sqft",
                              style: const TextStyle(
                                color: ColorsConst.textGrey2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 70.0),
                  ],
                ),
              ),
      ),
    );
  }
}
