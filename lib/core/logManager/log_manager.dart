import 'dart:io';
import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:permission_handler/permission_handler.dart';

import '../const/app_const.dart';

class LogManager {
  static File? _logFile;

  /// Initializes the log file after checking storage permission
  static Future<void> initialize() async {
    final hasPermission = await _requestStoragePermission();
    if (!hasPermission) return;

    final logDir = Directory('${AppConst.appStoragePath}/Uploads/logs');

    if (!await logDir.exists()) {
      await logDir.create(recursive: true);
    }

    final filePath = '${logDir.path}/user_logs.txt';
    _logFile = File(filePath);

    if (!await _logFile!.exists()) {
      await _logFile!.create();
    }

    await _appendToFile(
      '=========== Log Initialized: ${_getCurrentTime()} ===========\n',
    );
  }

  /// Getter to retrieve the latest log file
  static Future<File?> get latestLogFile async {
    if (await _logFile?.exists() ?? false) {
      return _logFile;
    } else {
      return null;
    }
  }

  /// Static method to log an event
  static Future<void> traceEvent(
    String eventType,
    String description, {
    Map<String, dynamic>? metadata,
  }) async {
    try {
      if (_logFile == null) await initialize();

      final timestamp = _getCurrentTime();
      final logEntry = StringBuffer()
        ..writeln('[Time]: $timestamp')
        ..writeln('[Event]: $eventType')
        ..writeln('[Description]: $description');

      if (metadata != null && metadata.isNotEmpty) {
        logEntry.writeln('[Metadata]: ${metadata.toString()}');
      }

      logEntry.writeln(
        '----------------------------------------------------\n',
      );

      await _appendToFile(logEntry.toString());
    } catch (e) {
      print('Error writing log: $e');
    }
  }

  static Future<void> clearLogFile() async {
    try {
      if (_logFile == null) await initialize();

      if (await _logFile!.exists()) {
        await _logFile!.writeAsString('');
      }
    } catch (e) {
      print('Error clearing log file: $e');
    }
  }

  /// Helper to append logs to file
  static Future<void> _appendToFile(String content) async {
    if (_logFile != null) {
      await _logFile!.writeAsString(content, mode: FileMode.append);
    }
  }

  /// Permission handler (based on Android SDK version)
  static Future<bool> _requestStoragePermission() async {
    final bool isPermissionGranted = AppConst.androidSDK <= 29
        ? await Permission.storage.isGranted
        : await Permission.manageExternalStorage.isGranted;
    if (isPermissionGranted) {
      return true;
    } else {
      var status = AppConst.androidSDK <= 29
          ? await Permission.storage.request()
          : await Permission.manageExternalStorage.request();
      return status.isGranted;
    }
  }

  /// Helper for timestamp
  static String _getCurrentTime() {
    return DateTime.now().toYMDHMS;
  }
}
