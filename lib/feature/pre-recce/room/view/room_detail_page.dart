import 'package:can_image/core/custom/custom_cardbox.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/room_riverpod.dart';
import 'widgets/widgets.dart';

class RoomDetailPage extends StatelessWidget {
  final Map<String, dynamic> roomData;
  RoomDetailPage({required this.roomData, super.key});

  final List<String> wallNames = ["Front Wall", "Back Wall", "Right Wall", "Left Wall"];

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
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Container(
                    padding: const EdgeInsets.all(16), // inner spacing for card content
                    decoration: BoxDecoration(
                      color:   const Color(0xFFFFF6ED),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Room Info
                        CustomCardbox(
                          title: roomData["roomtype"],
                          icon: Icons.chair,
                          onTap: () {
                            print("${roomData["roomtype"]} tapped");
                          },
                        ),
                        CustomCardbox(
                          title: roomData["roomname"],
                          icon: Icons.home,
                          onTap: () {
                            print("${roomData["roomname"]} tapped");
                          },
                        ),

                        const SizedBox(height: 10),

                        /// Room Video
                        const QuestionText(text: "Room Video"),
                        const SizedBox(height: 5),
                        SizedBox(
                          height: 180,
                          child: GestureDetector(
                            onTap: () => notifier.pickVideo(roomData),
                            child: DottedBorder(
                              color: ColorsConst.violet,
                              strokeWidth: 1.5,
                              dashPattern: const [6, 3],
                              borderType: BorderType.RRect,
                              radius: const Radius.circular(8),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F0FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.videocam_rounded,
                                      color: ColorsConst.violet,
                                      size: 50.0,
                                    ),
                                    SizedBox(height: 6.0),
                                    Text(
                                      " Upload Video ",
                                      style: TextStyle(
                                        color: ColorsConst.violet,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: roomData["noofwalls"],
                          itemBuilder: (context, index) {
                            final String wallName =
                            index < 4 ? wallNames[index] : "Other ${index - 3}";
                            return CustomCardbox(
                              title: wallName,
                              icon: Icons.arrow_forward_rounded,
                              backgroundColor: const Color(0xFFFFF6ED),
                              borderColor: ColorsConst.violet,
                              onTap: () => notifier.goToWallPage(
                                roomData: roomData,
                                wallName: wallName,
                              ),
                            );
                          },
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                        ),
                      ],
                    ),
                  ),
                )

              ],
            );
          },
        ),
      ),
    );
  }
}




