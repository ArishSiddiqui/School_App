import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/navigation/navigator.dart';
import '../../../core/const/app_const.dart';
import '../../../core/networkChecker/network_checker.dart';
import '../../../core/utils/custom_utils.dart';
import '../../../injection_container.dart';
import 'home_repository.dart';
import 'home_state.dart';

class HomeStateNotifier extends StateNotifier<HomeState> {
  final HomeRepository repository;
  HomeStateNotifier({required this.repository}) : super(const HomeState());

  Future<void> _getObstacle() async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final charsData = await repository.getMasterData("OBSTACLETYPE");
      await charsData.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? "Failed to get obstacle type.",
          );
        },
        (data) async {
          await repository.storeMasterDataLocally(
            id: objectTypeKey,
            data: data,
          );
          objects = data;
        },
      );
    } else {
      final localData = repository.getLocalMasterData(objectTypeKey);
      localData.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? "Failed to get local obstacle type.",
          );
        },
        (data) async {
          objects = data;
        },
      );
    }
  }

  Future<void> _getExecutionRemarks() async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final charsData = await repository.getMasterData("EXECWALLCONDITION");
      await charsData.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? "Failed to get execution remark type.",
          );
        },
        (data) async {
          await repository.storeMasterDataLocally(
            id: executionRemarkKey,
            data: data,
          );
          executionRemarks = data;
        },
      );
    } else {
      final localData = repository.getLocalMasterData(executionRemarkKey);
      localData.fold(
        (failure) {
          showCustomSnackBar(
            message:
                failure.message ?? "Failed to get local execution remark type.",
          );
        },
        (data) async {
          executionRemarks = data;
        },
      );
    }
  }

  Future<void> _getRoomType() async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final charsData = await repository.getMasterData("RoomType");
      await charsData.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? "Failed to get room type.",
          );
        },
        (data) async {
          await repository.storeMasterDataLocally(id: roomTypeKey, data: data);
          roomTypes = data;
        },
      );
    } else {
      final localData = repository.getLocalMasterData(roomTypeKey);
      localData.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? "Failed to get local room type.",
          );
        },
        (data) async {
          roomTypes = data;
        },
      );
    }
  }

  Future<void> _getWallCondition() async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final charsData = await repository.getMasterData("WALLCONDITION");
      await charsData.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? "Failed to get wall condition type.",
          );
        },
        (data) async {
          await repository.storeMasterDataLocally(
            id: conditionTypeKey,
            data: data,
          );
          wallConditions = data;
        },
      );
    } else {
      final localData = repository.getLocalMasterData(conditionTypeKey);
      localData.fold(
        (failure) {
          showCustomSnackBar(
            message:
                failure.message ?? "Failed to get local wall condition type.",
          );
        },
        (data) async {
          wallConditions = data;
        },
      );
    }
  }

  Future<void> getAllMasterData() async {
    await Future.wait([
      _getRoomType(),
      _getWallCondition(),
      _getObstacle(),
      _getExecutionRemarks(),
    ]);
  }

  Future<void> logOut() async {
    final result = await repository.logOutUser();
    result.fold(
      (failure) {
        showCustomSnackBar(message: failure.message ?? "Failed to log out");
      },
      (_) {
        Head.offAll(AppPages.login);
      },
    );
  }
}

final homeProvider = StateNotifierProvider<HomeStateNotifier, HomeState>(
  (ref) => sl<HomeStateNotifier>(),
);
