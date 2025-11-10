import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../room/presentor/room_repository.dart';
import 'project_repository.dart';
import 'project_state.dart';

class ProjectStateNotifier extends StateNotifier<ProjectState> {
  final ProjectRepository repository;
  final RoomRepository roomRepository;
  final ImageVideoPicker picker;
  ProjectStateNotifier({
    required this.repository,
    required this.roomRepository,
    required this.picker,
  }) : super(const ProjectState());

  void goToConsentFormPage(Map<String, dynamic> schoolData) {
    Head.to(AppPages.consentForm, arguments: schoolData);
  }

  void goToRoomPage({required Map<String, dynamic> school}) {
    Head.to(
      AppPages.preRecceRoom,
      arguments: PreRecceRoomPageData(school: school),
    );
  }

  void goToImageViewerPage(String imgUrl) {
    Head.to(
      AppPages.imageViewer,
      arguments: VideoImageViewerData(path: imgUrl, isNetwork: true),
    );
  }

  Timer? _debounce;

  void searchSchoolByName(String? val) {
    state = state.copywith(isSearchingPlans: true);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (val == null || val.isEmpty) {
        state = state.copywith(
          searchedPlans: state.plans,
          isSearchingPlans: false,
        );
        return;
      }
      final List<Map<String, dynamic>> searchedOutput = state.plans
          .where(
            (p) => p["schoolName"].toString().toLowerCase().contains(
              val.toLowerCase(),
            ),
          )
          .toList();
      state = state.copywith(
        searchedPlans: searchedOutput,
        isSearchingPlans: false,
      );
    });
  }

  void updateSelectedProjectName(String name) {
    state = state.copywith(selectedProjectName: name);
  }

  void loadPlansByProjectID({required int projectID}) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalPlans();
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        final List<Map<String, dynamic>> plansByID = apiData
            .where((p) => p["projectId"] == projectID)
            .toList();
        state = state.copywith(
          status: ApiStatus.success,
          plans: plansByID,
          searchedPlans: plansByID,
        );
      },
    );
  }

  Future<void> loadProjectsandPlans({bool isRefreshing = false}) async {
    state = state.copywith(status: ApiStatus.loading);
    await _loadProjects(isRefreshing: isRefreshing);
    await _loadPlans(isRefreshing: isRefreshing);
    state = state.copywith(status: ApiStatus.initial);
  }

  Future<void> _loadProjects({bool isRefreshing = false}) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final result = await repository.getProjects(userID);
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          final List<Map<String, dynamic>> allProjects =
              List<Map<String, dynamic>>.from(apiData["data"]);
          for (Map<String, dynamic> project in allProjects) {
            final storeResult = await repository.storeProjectLocally(
              id: project["projectId"].toString(),
              project: project,
            );
            storeResult.fold((failure) {
              showCustomSnackBar(
                message:
                    failure.message ??
                    'Failed to store project with ID : ${project["projectId"]}',
              );
            }, (_) {});
          }
        },
      );
    }
    if (isRefreshing && !isConnected) {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    final localResult = repository.getLocalProjects();
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(projects: apiData);
      },
    );
  }

  Future<void> uploadConsent({
    required String signaturePath,
    required Map<String, dynamic> formData,
    required Map<String, dynamic> schoolData,
  }) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      state = state.copywith(status: ApiStatus.loading);
      final result = await repository.uploadConsentForm(
        formData: formData,
        signaturePath: signaturePath,
      );
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          schoolData["consentFormSubmited"] = true;
          final storeResult = await repository.storePlanLocally(
            id: schoolData["planId"].toString(),
            plan: schoolData,
          );
          storeResult.fold((failure) {
            showCustomSnackBar(
              message:
                  failure.message ??
                  'Failed to store plan with ID : ${schoolData["planId"]}',
            );
          }, (_) {});
          state = state.copywith(status: ApiStatus.initial);
          showCustomSnackBar(
            message: apiData["message"] ?? 'Form submitted successfully!',
          );
        },
      );
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
  }

  Future<String?> _uploadVRIImage({
    required Map<String, dynamic> planData,
    required String folderAppendedPath,
  }) async {
    final String? imgPath = await picker.pickAndSaveImage(
      appendedPath: folderAppendedPath,
    );
    if (imgPath != null) {
      final Map<String, dynamic> postData = {
        'SchoolCode': planData["schoolCode"],
        'PlanId': planData["planId"],
        'ProjectCode': planData["projectCode"],
        'ProjectId': planData["projectId"],
        'UserId': userID,
      };
      final imageResult = await repository.uploadImage(
        path: imgPath,
        postData: postData,
      );
      return imageResult.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? 'Failed to upload VRI Image',
          );
          return null;
        },
        (apiData) {
          final String rawImgUrl = (apiData["data"] as List).first;
          final String imgUrl = rawImgUrl.replaceFirst(
            '~',
            AppConst.imgBaseUrl,
          );
          return imgUrl;
        },
      );
    } else {
      return null;
    }
  }

  Future<void> uploadVRIData({required Map<String, dynamic> schoolData}) async {
    final String folderAppendedPath =
        "PreRecce/${schoolData["projectId"]}/${schoolData["planId"]}";
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      state = state.copywith(status: ApiStatus.loading);
      final Position? position = await getCurrentLocation();
      if (position == null) {
        showCustomSnackBar(
          message: "Failed to get your current location. Try again.",
        );
        state = state.copywith(status: ApiStatus.initial);
        return;
      }
      final String? vriUrl = await _uploadVRIImage(
        folderAppendedPath: folderAppendedPath,
        planData: schoolData,
      );
      if (vriUrl == null) {
        showCustomSnackBar(
          message: "Failed to upload VRI image. Please try again.",
        );
        state = state.copywith(status: ApiStatus.initial);
        return;
      }
      LogManager.traceEvent(
        gesture,
        "User triggered the upload action for VRI images.",
      );
      final Map<String, dynamic> vriData = {
        "schoolId": schoolData["schoolId"],
        "vriLatitude": position.latitude.toString(),
        "vriLongitude": position.longitude.toString(),
        "vriImage": vriUrl,
        "userId": userID,
      };
      final result = await repository.uploadVRIData(vriData: vriData);
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          schoolData["vriImageUrl"] = vriUrl;
          schoolData["latitude"] = position.latitude;
          schoolData["longitude"] = position.longitude;
          final storeResult = await repository.storePlanLocally(
            id: schoolData["planId"].toString(),
            plan: schoolData,
          );
          storeResult.fold((failure) {
            showCustomSnackBar(
              message:
                  failure.message ??
                  'Failed to store plan with ID : ${schoolData["planId"]}',
            );
          }, (_) {});
          state = state.copywith(status: ApiStatus.initial);
          showCustomSnackBar(
            message: apiData["message"] ?? 'Form submitted successfully!',
          );
        },
      );
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
  }

  Future<void> _loadPlans({bool isRefreshing = false}) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final result = await repository.getPlans(userID);
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          final List<Map<String, dynamic>> allPlans =
              List<Map<String, dynamic>>.from(apiData["data"]);
          for (Map<String, dynamic> plan in allPlans) {
            if (plan["isRework"] ?? false) {
              final List<Map<String, dynamic>> allRooms =
                  List<Map<String, dynamic>>.from(plan["roomDetails"]);
              for (Map<String, dynamic> room in allRooms) {
                _addRoom(room: room, schoolID: plan["schoolId"]);
              }
            }
            final storeResult = await repository.storePlanLocally(
              id: plan["planId"].toString(),
              plan: plan,
            );
            storeResult.fold((failure) {
              showCustomSnackBar(
                message:
                    failure.message ??
                    'Failed to store project with ID : ${plan["planId"]}',
              );
            }, (_) {});
          }
        },
      );
    }
    if (isRefreshing && !isConnected) {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
  }

  Future<void> _addRoom({
    required Map<String, dynamic> room,
    required int schoolID,
  }) async {
    final String roomID = room["mobileRoomCode"];
    final List<Map<String, dynamic>> allWalls = List<Map<String, dynamic>>.from(
      room["wallDetails"],
    );
    for (Map<String, dynamic> wall in allWalls) {
      _addWall(wall: wall, roomID: roomID);
    }
    final List<String> wallIDs = allWalls
        .map<String>((w) => w["mobileWallCode"])
        .toList();
    Map<String, dynamic> newRoom = {
      "mobileroomcode": roomID,
      "floor": room["floor"].toString(),
      "roomtype": roomTypes.firstWhere(
        (t) => t["id"] == room["roomTypeId"].toString(),
        orElse: () => {},
      ),
      "roomname": room["roomName"],
      "noofwalls": allWalls.length,
      "roomvideo": "",
      "roomvideoThumbnail": "",
      "schoolID": schoolID,
      "totalArea": 0.0,
      "uploadedAt": "",
      "isSynced": false,
      "syncedAt": "",
      "serverUrl": "",
      "wallIDs": wallIDs,
      "totalWallArea": 0.0,
      "createdAt": DateTime.now().toIso8601String(),
      "isRework": true,
    };
    final roomResult = roomRepository.getLocalRoomByRoomId(roomID);
    await roomResult.fold(
      (_) async {
        await _addRoomLocally(roomID: roomID, newRoom: newRoom);
      },
      (oldRoom) async {
        if (oldRoom["isRework"] != newRoom["isRework"]) {
          await roomRepository.deleteLocalRoom(roomID);
          await _addRoomLocally(roomID: roomID, newRoom: newRoom);
        }
      },
    );
  }

  _addRoomLocally({
    required String roomID,
    required Map<String, dynamic> newRoom,
  }) async {
    final addRoomResult = await roomRepository.storeRoomLocally(
      id: roomID,
      room: newRoom,
    );
    addRoomResult.fold((addFailure) {
      showCustomSnackBar(
        message: addFailure.message ?? 'Failed to store room with ID : $roomID',
      );
    }, (_) {});
  }

  Future<void> _addWall({
    required Map<String, dynamic> wall,
    required String roomID,
  }) async {
    final String wallID = wall["mobileWallCode"];
    Map<String, dynamic> newWall = {
      "roomID": roomID,
      "wallID": wall["wallId"],
      "wallDirection": wall["direction"],
      "wallCondition": "",
      "wallConditions": [],
      "wallExecution": true,
      "wallDXFFile": {"filePath": "", "uploadedAt": "", "serverUrl": ""},
      "wallMeasurementphoto": {
        "imagePath": "",
        "uploadedAt": "",
        "serverUrl": "",
        "isAIImage": true,
      },
      "wallDimesionPhoto": {"imagePath": "", "uploadedAt": "", "serverUrl": ""},
      "wallPhoto": [],
      "wallHeight": 0.0,
      "wallWidth": 0.0,
      "wallAreaSqft": 0.0,
      "wireLength": "",
      "mobilewallcode": wallID,
      "objectIDs": [],
      "createdAt": DateTime.now().toIso8601String(),
      "isCompleted": false,
      "isRework": true,
    };
    final wallResult = roomRepository.getLocalWallByWallId(wallID);
    await wallResult.fold(
      (_) async {
        await _addWallLocally(wallID: wallID, newWall: newWall);
      },
      (oldWall) async {
        if (oldWall["isRework"] != newWall["isRework"]) {
          await roomRepository.deleteLocalWall(wallID);
          await _addWallLocally(wallID: wallID, newWall: newWall);
        }
      },
    );
  }

  _addWallLocally({
    required String wallID,
    required Map<String, dynamic> newWall,
  }) async {
    final addRoomResult = await roomRepository.storeWallLocally(
      id: wallID,
      wall: newWall,
    );
    addRoomResult.fold((addFailure) {
      showCustomSnackBar(
        message: addFailure.message ?? 'Failed to store wall with ID : $wallID',
      );
    }, (_) {});
  }
}

final projectProvider =
    StateNotifierProvider<ProjectStateNotifier, ProjectState>(
      (ref) => sl<ProjectStateNotifier>(),
    );
