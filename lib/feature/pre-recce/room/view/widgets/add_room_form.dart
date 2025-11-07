import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../config/navigation/navigator.dart';
import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/asset_const.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/custom/custom.dart';
import '../../presentor/room_riverpod.dart';

class AddRoomForm extends StatefulWidget {
  final int schoolID;
  final Map<String, dynamic>? room;
  const AddRoomForm({required this.schoolID, this.room, super.key});

  @override
  State<AddRoomForm> createState() => _AddRoomFormState();
}

class _AddRoomFormState extends State<AddRoomForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ValueNotifier<String?> _roomTypeNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _floorNotifier = ValueNotifier<String?>(null);
  // final TextEditingController floorController = TextEditingController();
  final TextEditingController roomNameController = TextEditingController();
  Map<String, dynamic> roomTypeData = {};
  final TextEditingController wallNumberController = TextEditingController(
    text: "4",
  );

  @override
  void initState() {
    super.initState();
    initialize();
  }

  void initialize() {
    if (widget.room != null) {
      roomTypeData = Map<String, dynamic>.from(widget.room?["roomtype"] ?? {});
      _roomTypeNotifier.value = roomTypeData["name"];
      // floorController.text = widget.room?["floor"].toString() ?? "";
      _floorNotifier.value = widget.room?["floor"];
      roomNameController.text = widget.room?["roomname"];
      wallNumberController.text = widget.room?["noofwalls"].toString() ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.only(
          top: 16.0,
          right: 16.0,
          left: 16.0,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.0),
          gradient: lightYellowGradient,
        ),
        child: Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(roomProvider);
            final notifier = ref.read(roomProvider.notifier);
            return state.status == ApiStatus.loading
                ? const CustomLoader()
                : Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${widget.room == null ? "Add" : "Update"} Class Details",
                            style: const TextStyle(
                              fontSize: 20.0,
                              color: ColorsConst.iconBlack,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SvgPicture.asset(AssetIcons.wallDetails, width: 25.0),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                      Expanded(
                        child: Form(
                          key: _formKey,
                          child: ListView(
                            children: [
                              // CustomTextField(
                              //   controller: floorController,
                              //   validator: (val) {
                              //     if (val == null || val.isEmpty) {
                              //       return "Required";
                              //     }
                              //     return null;
                              //   },
                              //   label: "Floor",
                              // ),
                              ValueListenableBuilder(
                                valueListenable: _floorNotifier,
                                builder: (context, val, _) {
                                  return CustomDropDownFormField(
                                    value: val,
                                    label: "Floor",
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return "Required";
                                      }
                                      return null;
                                    },
                                    items: floorTypes
                                        .map<DropdownMenuItem<String>>(
                                          (String f) => DropdownMenuItem(
                                            value: f,
                                            child: Text(f),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) => _floorNotifier.value = v,
                                  );
                                },
                              ),
                              const SizedBox(height: 16.0),
                              ValueListenableBuilder(
                                valueListenable: _roomTypeNotifier,
                                builder: (context, val, _) {
                                  return CustomDropDownFormField(
                                    value: val,
                                    label: "Room Type",
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return "Required";
                                      }
                                      return null;
                                    },
                                    items: roomTypes
                                        .map<DropdownMenuItem<String>>(
                                          (Map<String, dynamic> r) =>
                                              DropdownMenuItem(
                                                value: r["name"],
                                                child: Text(r["name"]),
                                              ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      _roomTypeNotifier.value = v;
                                      roomTypeData = roomTypes.firstWhere(
                                        (r) => r["name"] == v,
                                        orElse: () => {},
                                      );
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 16.0),
                              CustomTextField(
                                controller: roomNameController,
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Required";
                                  }
                                  return null;
                                },
                                label: "Room Name",
                              ),
                              const SizedBox(height: 16.0),
                              CustomTextField(
                                controller: wallNumberController,
                                keyboardType: TextInputType.number,
                                inputFormatter: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Required";
                                  } else if (int.parse(val) <= 0 ||
                                      int.parse(val) > 10) {
                                    return "Number should be greater then 0 and less then 10";
                                  } else if (widget.room != null &&
                                      widget.room?["noofwalls"] >
                                          int.parse(val)) {
                                    return "The number of walls cannot be less than the previously entered value";
                                  }
                                  return null;
                                },
                                label: "Number of Walls",
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Row(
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
                                name:
                                    "${widget.room == null ? "Add" : "Update"} Class",
                                onTap: () async {
                                  if (_formKey.currentState?.validate() ??
                                      false) {
                                    final String roomID =
                                        widget.room != null &&
                                            widget.room?["mobileroomcode"] !=
                                                null &&
                                            widget
                                                .room?["mobileroomcode"]
                                                .isNotEmpty
                                        ? widget.room!["mobileroomcode"]
                                        : "RM_${DateTime.now().toUniqueID()}";
                                    final List<String> newWallIDs =
                                        await notifier.createWalls(
                                          roomID: roomID,
                                          wallNo: int.parse(
                                            wallNumberController.text,
                                          ),
                                          addedWallNos:
                                              (widget.room?["wallIDs"]
                                                          as List<String>? ??
                                                      <String>[])
                                                  .length,
                                        );
                                    List<String> wallIDs =
                                        widget.room?["wallIDs"]
                                            as List<String>? ??
                                        <String>[];
                                    if (newWallIDs.isNotEmpty) {
                                      for (String id in newWallIDs) {
                                        wallIDs.add(id);
                                      }
                                    }
                                    final Map<String, dynamic> roomData = {
                                      "mobileroomcode": roomID,
                                      "floor": _floorNotifier.value,
                                      // "floor": floorController.text,
                                      "roomtype": roomTypeData,
                                      "roomname": roomNameController.text,
                                      "noofwalls": int.parse(
                                        wallNumberController.text,
                                      ),
                                      "schoolID": widget.schoolID,
                                      "roomvideo": widget.room?["roomvideo"],
                                      "roomvideoThumbnail":
                                          widget.room?["roomvideoThumbnail"] ??
                                          "",
                                      "totalArea": widget.room?["totalArea"],
                                      "uploadedAt": widget.room?["uploadedAt"],
                                      "serverUrl": widget.room?["serverUrl"],
                                      "isSynced":
                                          widget.room?["isSynced"] ?? false,
                                      "syncedAt": widget.room?["syncedAt"],
                                      "isRework":
                                          widget.room?["isRework"] ?? false,
                                      "createdAt":
                                          widget.room?["createdAt"] ??
                                          DateTime.now().toIso8601String(),
                                      "wallIDs": wallIDs,
                                    };
                                    await notifier.storeRoom(
                                      id: roomID,
                                      room: roomData,
                                      isUpdating: widget.room != null,
                                    );
                                    notifier.getRoomsBySchoolID(
                                      widget.schoolID,
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }
}
