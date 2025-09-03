import 'package:can_image/core/const/asset_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/room_riverpod.dart';
import 'widgets/widgets.dart';

class RoomPage extends ConsumerStatefulWidget {
  final int schoolID;
  final String schoolName;
  const RoomPage({required this.schoolID, required this.schoolName, super.key});

  @override
  ConsumerState<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends ConsumerState<RoomPage> {
  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
          (_) =>
          ref.read(roomProvider.notifier).getRoomsBySchoolID(widget.schoolID),
    );
  }

  Future<T?> showAddRoomBottomSheet<T>({Map<String, dynamic>? room}) {
    return showModalBottomSheet(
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
        child: AddRoomForm(schoolID: widget.schoolID, room: room),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(roomProvider);
    final notifier = ref.read(roomProvider.notifier);
    return Scaffold(
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: showAddRoomBottomSheet,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text(
                "Add Room",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsConst.violet,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),

        appBar: const CustomAppBar(showBackButton: true),
        body: SafeArea(
          child: state.status == ApiStatus.loading
              ? const CustomLoader()
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: state.rooms.isEmpty
                    ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 24),
                        const Text(
                          "No rooms Found.",
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Please add a room to continue",
                          style: TextStyle(
                            fontSize: 20,
                            color: ColorsConst.violet,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Image.asset(
                          AssetImages.room, // your image asset
                          width: 300,
                          height: 300,
                        ),

                      ],
                    ),
                  ),
                )
                    : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  itemCount: state.rooms.length,
                  itemBuilder: (context, index) => RoomTile(
                    name:
                    "${state.rooms[index]["roomtype"]} - ${state.rooms[index]["roomname"]}",
                    onTileTap: () =>
                        notifier.goToRoomDetailPage(roomData: state.rooms[index]),
                    onDeleteTap: () async {
                      await notifier.deleteRoom(
                        state.rooms[index]["mobileroomcode"],
                      );
                      notifier.getRoomsBySchoolID(widget.schoolID);
                    },
                    onEditTap: () =>
                        showAddRoomBottomSheet(room: state.rooms[index]),
                    onUploadTap: () {},
                  ),
                  separatorBuilder: (_, __) =>
                  const Divider(height: 0.0, color: ColorsConst.borderGrey),
                ),
              )

            ],
          ),
        )

    );
  }
}
