import 'dart:async';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/other_wall_riverpod.dart';
// import 'widgets/widgets.dart';

class OtherWallPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> roomData;
  final Map<String, dynamic> wallData;
  final String folderAppendedPath;
  const OtherWallPage({
    required this.roomData,
    required this.wallData,
    required this.folderAppendedPath,
    super.key,
  });

  @override
  ConsumerState<OtherWallPage> createState() => OtherWallPageState();
}

class OtherWallPageState extends ConsumerState<OtherWallPage> {
  final TextEditingController wireLengthController = TextEditingController();
  late String wallID;
  Timer? _timer;
  late String folderAppendedPath;
  @override
  initState() {
    super.initState();
    initialize();
  }

  initialize() {
    folderAppendedPath =
        "${widget.folderAppendedPath}/${widget.wallData["mobileWallCode"]}";
    wireLengthController.text = widget.wallData["wireLength"] ?? "0";
    wallID = widget.wallData["wallId"].toString();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = ref.read(postRecceWallProvider.notifier);
      notifier.getWallData(wallID: wallID);
    });
  }

  @override
  void deactivate() {
    super.deactivate();
    ref.invalidate(postRecceWallProvider);
  }

  @override
  Widget build(BuildContext context) {
    final bool isSynced = widget.roomData["isSynced"] ?? false;
    final state = ref.watch(postRecceWallProvider);
    final notifier = ref.read(postRecceWallProvider.notifier);
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: "${widget.wallData["wallName"]} Wall",
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: state.status == ApiStatus.loading
              ? const CustomLoader()
              : ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.0),
                        border: const Border(
                          bottom: BorderSide(
                            color: ColorsConst.purple,
                            width: 2.0,
                          ),
                        ),
                        color: ColorsConst.lightPurple,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${widget.wallData["wallName"]}",
                                  style: const TextStyle(
                                    fontSize: 20.0,
                                    color: ColorsConst.textDarkBlack,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SvgPicture.asset(AssetIcons.wall),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${widget.roomData["roomName"]}",
                                  style: const TextStyle(
                                    fontSize: 16.0,
                                    color: ColorsConst.textBlack,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              SvgPicture.asset(AssetIcons.classRoom),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    CustomTextField(
                      label: "Length of wire (meter)",
                      controller: wireLengthController,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        _timer?.cancel();
                        _timer = Timer(
                          const Duration(milliseconds: 500),
                          () => notifier.updateLengthOfWire(
                            id: wallID,
                            wireLength: val,
                          ),
                        );
                      },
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
                      itemCount: state.wallImages.length < 6 && !isSynced
                          ? state.wallImages.length + 1
                          : state.wallImages.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 4.0,
                            mainAxisSpacing: 4.0,
                          ),
                      itemBuilder: (context, index) =>
                          index == state.wallImages.length
                          ? GestureDetector(
                              onTap: () => notifier.pickWallImage(
                                wallID: wallID,
                                folderAppendedPath: folderAppendedPath,
                              ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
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
                            )
                          : GestureDetector(
                              onTap: () => notifier.goToImageViewerPage(
                                state.wallImages[index]["imagePath"],
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.0),
                                  border: Border.all(
                                    color: ColorsConst.violet.withValues(
                                      alpha: 0.15,
                                    ),
                                  ),
                                  image: DecorationImage(
                                    image: FileImage(
                                      File(
                                        state.wallImages[index]["imagePath"],
                                      ),
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: isSynced
                                    ? null
                                    : Stack(
                                        children: [
                                          Positioned(
                                            right: 0.0,
                                            child: IconButton(
                                              style: IconButton.styleFrom(
                                                backgroundColor: ColorsConst
                                                    .black
                                                    .withValues(alpha: 0.4),
                                              ),
                                              onPressed: () =>
                                                  notifier.deleteWallImage(
                                                    id: wallID,
                                                    index: index,
                                                  ),
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                color: ColorsConst.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 16.0),
                    // ListView.separated(
                    //   shrinkWrap: true,
                    //   physics: const NeverScrollableScrollPhysics(),
                    //   itemCount: state.panels.length,
                    //   itemBuilder: (context, index) {
                    //     return PanelTile(
                    //       panel: state.panels[index],
                    //       // isSynced: isSynced,
                    //       onTileTap: () => notifier.goToPanelPage(
                    //         panelData: state.panels[index],
                    //         wallData: widget.wallData,
                    //         isSynced: isSynced,
                    //         folderAppendedPath: folderAppendedPath,
                    //       ),
                    //     );
                    //   },
                    //   separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                    // ),
                  ],
                ),
        ),
      ),
    );
  }
}
