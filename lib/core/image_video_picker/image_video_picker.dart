import 'dart:io';
import 'dart:typed_data';

import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_compress/video_compress.dart';

import '../const/app_const.dart';
import '../custom/custom.dart';
import '../utils/custom_utils.dart';

class ImageVideoPicker {
  final ImagePicker _imagePicker = ImagePicker();
  // Check for the Storage permission is given or not.
  Future<bool> _requestStoragePermission() async {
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

  Future<File?> _compressImage(File file, String targetPath) async {
    final dir = await getTemporaryDirectory();
    final String ext = file.path.split(".").last;
    final targetPath =
        "${dir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.$ext";

    XFile? result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 75,
    );

    CustomLogger.p(file.lengthSync(), message: "Old Size");
    CustomLogger.p(await result?.length(), message: "New Size");
    if (result != null) {
      await file.delete();
      return File(result.path);
    }
    return null;
  }

  Future<File?> _compressVideo(File file) async {
    // if (AppConst.androidSDK >= 29 && AppConst.androidSDK < 33) {
    //   CustomLogger.p("Returning same file");
    //   return file;
    // }
    CustomLogger.p(file.lengthSync(), message: "Old Size");
    final MediaInfo? info = await VideoCompress.compressVideo(
      file.path,
      quality: VideoQuality.MediumQuality,
      deleteOrigin: true,
      includeAudio: true,
    );

    CustomLogger.p(info?.filesize, message: "New Size");
    if (info != null && info.path != null) {
      return File(info.path!);
    }
    return null;
  }

  // Call this function to generate Video Thumbnail
  Future<File?> generateVideoThumbnail({
    required File videoFile,
    String? fileName,
    String? appendedPath,
  }) async {
    File? newThumbFile;
    final File tempThumb = await VideoCompress.getFileThumbnail(
      videoFile.path,
      quality: 50,
      position: -1,
    );
    final String customPath =
        "${AppConst.appStoragePath}/Uploads${appendedPath == null ? "" : "/$appendedPath"}/Videos/.thumbnail";
    final Directory thumbCustomDir = Directory(customPath);
    // Create folder if it doesn't exist
    if (!await thumbCustomDir.exists()) {
      await thumbCustomDir.create(recursive: true);
    }
    final String tFileName = fileName ?? videoFile.path.split("/").last;
    final String thumbFileName = "${tFileName}_thumb";
    final String thumbExtension = tempThumb.path.split(".").last;
    final newThumbPath =
        '${thumbCustomDir.path}/$thumbFileName.$thumbExtension';

    newThumbFile = await tempThumb.copy(newThumbPath);
    await tempThumb.delete();
    return newThumbFile;
  }

  // Call this function before attempting to write to external storage
  Future<String?> _saveFile({
    required File sourceFile,
    bool isVideo = false,
    bool deleteSource = true,
    String? appendedPath,
  }) async {
    final File? compressedFile = isVideo
        ? await _compressVideo(sourceFile)
        : await _compressImage(sourceFile, sourceFile.path);
    if (compressedFile == null) {
      return null;
    }
    File? newThumbFile;
    final String customPath =
        "${AppConst.appStoragePath}/Uploads${appendedPath == null ? "" : "/$appendedPath"}/${isVideo ? "Videos" : "Images"}";
    final Directory customDir = Directory(customPath);
    // Create folder if it doesn't exist
    if (!await customDir.exists()) {
      await customDir.create(recursive: true);
    }

    // Define new file path
    final String fileName =
        "CI_${isVideo ? "Vid" : "Img"}_${DateTime.now().toUniqueID()}";
    final String extension = compressedFile.path.split(".").last;
    final newPath = '${customDir.path}/$fileName.$extension';

    if (isVideo) {
      newThumbFile = await generateVideoThumbnail(
        videoFile: compressedFile,
        fileName: fileName,
        appendedPath: appendedPath,
      );
    }

    // Copy file
    final newFile = await compressedFile.copy(newPath);
    // Delete source file
    if (deleteSource) {
      await compressedFile.delete();
    }
    return isVideo && newThumbFile != null
        ? "${newFile.path},${newThumbFile.path}"
        : newFile.path;
  }

  Future<String?> pickAndSaveImage({String? appendedPath}) async {
    if (await _requestStoragePermission()) {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
      );
      String? newPath;
      if (image != null) {
        CustomLogger.p(image.path, message: "Image Path");
        newPath = await _saveFile(
          sourceFile: File(image.path),
          appendedPath: appendedPath,
        );
        CustomLogger.p(newPath, message: "Image New Path");
      }
      return newPath;
    } else {
      showCustomSnackBar(message: 'Please allow permission to capture images.');
      return null;
    }
  }

  Future<String?> pickAndSaveVideo({
    bool isLargeVideo = false,
    String? appendedPath,
  }) async {
    if (await _requestStoragePermission()) {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.camera,
        maxDuration: isLargeVideo ? null : const Duration(seconds: 30),
      );
      String? newPath;
      if (video != null) {
        CustomLogger.p(video.path, message: "Video Path");
        newPath = await _saveFile(
          sourceFile: File(video.path),
          isVideo: true,
          appendedPath: appendedPath,
        );
        CustomLogger.p(newPath, message: "Video New Path");
      }
      return newPath;
    } else {
      showCustomSnackBar(message: 'Please allow permission to record videos.');
      return null;
    }
  }

  Future<String?> pickImage({required ImageSource source}) async {
    if (await _requestStoragePermission()) {
      final XFile? image = await _imagePicker.pickImage(source: source);
      String? newPath;
      if (image != null) {
        CustomLogger.p(image.path, message: "Image Path");
        final File? compressedFile = await _compressImage(
          File(image.path),
          image.path,
        );
        if (compressedFile != null) {
          newPath = compressedFile.path;
        } else {
          showCustomSnackBar(
            message: 'Image compression failed. Please try again.',
          );
          return null;
        }
        CustomLogger.p(newPath, message: "Image New Path");
      }
      return newPath;
    } else {
      showCustomSnackBar(message: 'Please allow permission to capture images.');
      return null;
    }
  }

  Future<String?> pickVideo({required ImageSource source}) async {
    if (await _requestStoragePermission()) {
      final XFile? video = await _imagePicker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 30),
      );
      String? newPath;
      if (video != null) {
        CustomLogger.p(video.path, message: "Video Path");
        final File? compressedFile = await _compressVideo(File(video.path));
        if (compressedFile != null) {
          newPath = compressedFile.path;
        } else {
          showCustomSnackBar(
            message: 'Video compression failed. Please try again.',
          );
          return null;
        }
        CustomLogger.p(newPath, message: "Video New Path");
      }
      return newPath;
    } else {
      showCustomSnackBar(message: 'Please allow permission to record videos.');
      return null;
    }
  }

  Future<String?> createAndSaveDXF({
    required String content,
    String? appendedPath,
  }) async {
    if (await _requestStoragePermission()) {
      final Directory directory = Directory(
        "${AppConst.appStoragePath}/Uploads${appendedPath == null ? "" : "/$appendedPath"}/DXF",
      );
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      final String fileName = "CI_DXF_${DateTime.now().toUniqueID()}.dxf";
      final String newPath = "${directory.path}/$fileName";
      File file = File(newPath);
      await file.writeAsString(content);
      return newPath;
    } else {
      showCustomSnackBar(message: 'Please allow permission to save DXF files.');
      return null;
    }
  }

  Future<String?> saveAIImage({
    required Uint8List bytes,
    required String dimensions,
    String? appendedPath,
  }) async {
    if (await _requestStoragePermission()) {
      final Directory directory = Directory(
        "${AppConst.appStoragePath}/Uploads${appendedPath == null ? "" : "/$appendedPath"}/Images",
      );
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      final String fileName =
          "CI_AI_${DateTime.now().toUniqueID()}_$dimensions.png";
      final String newPath = "${directory.path}/$fileName";
      File file = File(newPath);
      await file.writeAsBytes(bytes);
      return newPath;
    } else {
      showCustomSnackBar(message: 'Please allow permission to save DXF files.');
      return null;
    }
  }
}
