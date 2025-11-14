import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/navigation/navigator.dart';
import '../../../core/const/app_const.dart';
import '../../../core/custom/custom.dart';
import '../../../core/logManager/log_manager.dart';
import '../../../core/networkChecker/network_checker.dart';
import '../../../core/utils/custom_utils.dart';
import '../../../injection_container.dart';
import 'home_repository.dart';
import 'home_state.dart';

class HomeStateNotifier extends StateNotifier<HomeState> {
  final HomeRepository repository;
  HomeStateNotifier({required this.repository}) : super(const HomeState());

  Future<void> _getBillableObstacle() async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final charsData = await repository.getMasterData("BILLABLEOBSTACLETYPE");
      await charsData.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? "Failed to get billable obstacle type.",
          );
        },
        (data) async {
          await repository.storeMasterDataLocally(
            id: billableObjectTypeKey,
            data: data,
          );
          billableObjects = data;
        },
      );
    } else {
      final localData = repository.getLocalMasterData(billableObjectTypeKey);
      localData.fold(
        (failure) {
          showCustomSnackBar(
            message:
                failure.message ??
                "Failed to get local billable obstacle type.",
          );
        },
        (data) async {
          billableObjects = data;
        },
      );
    }
  }

  Future<void> _getNonBillableObstacle() async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final charsData = await repository.getMasterData("OBSTACLETYPE");
      await charsData.fold(
        (failure) {
          showCustomSnackBar(
            message:
                failure.message ?? "Failed to get non-billable obstacle type.",
          );
        },
        (data) async {
          await repository.storeMasterDataLocally(
            id: nonBillableObjectTypeKey,
            data: data,
          );
          nonBillableObjects = data;
        },
      );
    } else {
      final localData = repository.getLocalMasterData(nonBillableObjectTypeKey);
      localData.fold(
        (failure) {
          showCustomSnackBar(
            message:
                failure.message ??
                "Failed to get local non-billable obstacle type.",
          );
        },
        (data) async {
          nonBillableObjects = data;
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
      _getBillableObstacle(),
      _getNonBillableObstacle(),
      _getExecutionRemarks(),
    ]);
  }

  Future<void> uploadLogFile() async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    CustomLogger.p(isConnected, message: "isConnected");
    if (isConnected) {
      final dateTimeResult = repository.getLogUploadedDateTime();
      await dateTimeResult.fold(
        (failure) {
          showCustomSnackBar(
            message:
                failure.message ?? "Failed to get log uploaded date & time.",
          );
        },
        (data) async {
          if (data == null) {
            CustomLogger.p(data, message: "Difference Null");
            await _uploadLog();
          } else {
            final DateTime uploadedAt = DateTime.parse(data);
            final DateTime now = DateTime.now();
            final difference = now.difference(uploadedAt);
            final int differenceInDay = difference.inDays;
            CustomLogger.p(differenceInDay, message: "Difference");
            // if (differenceInDay > 1) {
            await _uploadLog();
            // }
          }
        },
      );
    }
  }

  Future<void> _uploadLog() async {
    state = state.copywith(status: ApiStatus.loading);
    final File logFile = File(
      '${AppConst.appStoragePath}/Uploads/logs/user_logs.txt',
    );
    // final File? logFile = await LogManager.latestLogFile;
    final bool fileExists = await logFile.exists();
    if (fileExists) {
      final Map<String, dynamic> logData = {
        "UserId": userID,
        "LogFileUrl": "",
        "LogDateTime": DateTime.now().toIso8601String(),
      };
      CustomLogger.pP(logData);
      final uploadResult = await repository.uploadLogFile(
        filePath: logFile.path,
        logData: logData,
      );
      await uploadResult.fold((_) {}, (data) async {
        final localResult = await repository.updateLogUploadedDateTime(
          DateTime.now().toIso8601String(),
        );
        await localResult.fold((_) {}, (_) async {
          await LogManager.clearLogFile();
        });
      });
    }
    state = state.copywith(status: ApiStatus.initial);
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
