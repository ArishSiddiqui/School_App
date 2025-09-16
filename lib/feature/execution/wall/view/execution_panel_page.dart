import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/execution_wall_riverpod.dart';
import 'widgets/widgets.dart';

class ExecutionPanelPage extends ConsumerStatefulWidget {
  // final Map<String, dynamic> wallData;
  // final bool isSynced;
  const ExecutionPanelPage({
    // required this.wallData,
    // required this.isSynced,
    super.key,
  });

  @override
  ConsumerState<ExecutionPanelPage> createState() => _ExecutionPanelPageState();
}

class _ExecutionPanelPageState extends ConsumerState<ExecutionPanelPage> {
  final TextEditingController remarkController = TextEditingController();
  final TextEditingController wireLengthController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final String imgPath =
        "https://images.livspace-cdn.com/w:3840/plain/https://d3gq2merok8n5r.cloudfront.net/abhinav/design-ideas-thumbnails-1628773921-7vSz1/amj-2025-1744185110-pMHWe/living-1744276479-FMn7z/a152-1749032765-qDIkj.jpg";
    // final state = ref.watch(executionWallProvider);
    // final notifier = ref.read(executionWallProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Panel"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Head.to(
                  AppPages.imageViewer,
                  arguments: VideoImageViewerData(
                    path: imgPath,
                    isNetwork: false,
                  ),
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      color: ColorsConst.bgGrey,
                      image: DecorationImage(
                        image: NetworkImage(imgPath),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              // CustomTextField(
              //   canEdit: false,
              //   onTap: isSynced
              //       ? null
              //       : () async {
              //           final List<Map<String, dynamic>>? result =
              //               await showDialog<List<Map<String, dynamic>>>(
              //                 context:
              //                     navigatorKey.currentContext ?? context,
              //                 barrierDismissible: false,
              //                 builder: (context) {
              //                   return AlertDialog(
              //                     shape: RoundedRectangleBorder(
              //                       borderRadius: BorderRadius.circular(
              //                         12.0,
              //                       ),
              //                     ),
              //                     contentPadding: EdgeInsets.zero,
              //                     content: SelectWallConditionDialog(
              //                       selectedItems: selectedConditions,
              //                     ),
              //                   );
              //                 },
              //               );
              //           if (result != null) {
              //             selectedConditions = result;
              //             final List<String> conditions = result
              //                 .map<String>((r) => r["name"])
              //                 .toList();
              //             remarkController.text = conditions.join(", ");
              //           }
              //         },
              //   label: " Execution Remark",
              //   maxLines: 3,
              //   controller: remarkController,
              //   validator: (val) {
              //     if (val == null || val.trim().isEmpty) {
              //       return "Required";
              //     }
              //     return null;
              //   },
              // ),
              // const SizedBox(height: 16.0),
              CustomTextField(
                label: "Length of wire",
                controller: wireLengthController,
              ),
              const SizedBox(height: 16.0),
              QuestionText(
                text: "Wall Photos",
                sndWidget: SvgPicture.asset(AssetIcons.images),
              ),
              const SizedBox(height: 16.0),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 2,
                // state.wallImages.length < 6 && !isSynced
                //     ? state.wallImages.length + 1
                //     : state.wallImages.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 4.0,
                  mainAxisSpacing: 4.0,
                ),
                itemBuilder: (context, index) =>
                    // state.wallImages.length < 6 &&
                    //     index == state.wallImages.length
                    // ?
                    GestureDetector(
                      // onTap: notifier.pickImage,
                      child: DottedBorder(
                        radius: const Radius.circular(8.0),
                        borderType: BorderType.RRect,
                        strokeWidth: 0.5,
                        color: ColorsConst.purple,
                        dashPattern: const [8, 2],
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0),
                            color: ColorsConst.lightPurple,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add,
                                color: ColorsConst.violet.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              Text(
                                "Add Photo",
                                style: TextStyle(
                                  color: ColorsConst.violet.withValues(
                                    alpha: 0.5,
                                  ),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                // : GestureDetector(
                //     // onTap: () => notifier.goToImageViewerPage(
                //     //   state.wallImages[index]["imagePath"],
                //     // ),
                //     child: Container(
                //       decoration: BoxDecoration(
                //         borderRadius: BorderRadius.circular(8.0),
                //         border: Border.all(
                //           color: ColorsConst.violet.withValues(
                //             alpha: 0.15,
                //           ),
                //         ),
                //         // image: DecorationImage(
                //         //   image: FileImage(
                //         //     File(state.wallImages[index]["imagePath"]),
                //         //   ),
                //         //   fit: BoxFit.cover,
                //         // ),
                //       ),
                //       child: isSynced
                //           ? null
                //           : Stack(
                //               children: [
                //                 Positioned(
                //                   right: 0.0,
                //                   child: IconButton(
                //                     style: IconButton.styleFrom(
                //                       backgroundColor: ColorsConst.black
                //                           .withValues(alpha: 0.4),
                //                     ),
                //                     onPressed: () {},
                //                     // =>
                //                     //     notifier.deleteImage(index),
                //                     icon: const Icon(
                //                       Icons.delete_outline_rounded,
                //                       color: ColorsConst.white,
                //                     ),
                //                   ),
                //                 ),
                //               ],
                //             ),
                //     ),
                //   ),
              ),
              const Spacer(),
              CustomButton(name: "Save", onTap: () {}),
            ],
          ),
        ),
      ),
    );
  }
}
