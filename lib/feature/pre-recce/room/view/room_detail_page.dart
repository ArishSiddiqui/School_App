import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/room_riverpod.dart';
import 'widgets/widgets.dart';

class RoomDetailPage extends StatelessWidget {
  final Map<String, dynamic> roomData;
  RoomDetailPage({required this.roomData, super.key});

  final List<String> wallNames = ["Front", "Back", "Right", "Left"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true),
      body: SafeArea(
        child: Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(roomProvider);
            final notifier = ref.read(roomProvider.notifier);
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${roomData["roomtype"]} - ${roomData["roomname"]}",
                        style: const TextStyle(
                          fontSize: 20.0,
                          color: ColorsConst.textDarkBlack,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      const QuestionText(text: "Room Video"),
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: GestureDetector(
                          onTap: () => notifier.pickVideo(roomData),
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
                              color: ColorsConst.primary.withValues(
                                alpha: 0.125,
                              ),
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
                    ],
                  ),
                ),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: roomData["noofwalls"],
                  itemBuilder: (context, index) {
                    final String wallName = index < 4
                        ? wallNames[index]
                        : "Wall ${index - 3}";
                    return WallTile(
                      name: wallName,
                      onTileTap: () => notifier.goToWallPage(
                        roomData: roomData,
                        wallName: wallName,
                      ),
                    );
                  },
                  separatorBuilder: (_, __) =>
                      const Divider(height: 0.0, color: ColorsConst.borderGrey),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
