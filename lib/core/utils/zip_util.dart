import 'dart:io';
import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../const/app_const.dart';
import '../error/exceptions.dart';

/// Creates a ZIP file (with full nested structure) in the parent folder
/// of [folderPath]. Returns the ZIP file path.
Future<String> zipFolder(String folderPath) async {
  final sourceDir = Directory("${AppConst.appStoragePath}/Uploads/$folderPath");

  if (!await sourceDir.exists()) {
    throw LocalDBException("Folder does not exist: ${sourceDir.path}");
  }

  // Prepare zip file path in parent directory
  final parentDir = sourceDir.parent.path;
  final zipFilePath = p.join(parentDir, '${p.basename(folderPath)}.zip');

  // If ZIP exists, overwrite
  final existingZip = File(zipFilePath);
  if (await existingZip.exists()) {
    await existingZip.delete();
  }

  final archive = Archive();

  // Recursively add files and folders
  void addDirectoryToArchive(Directory dir, String basePath) {
    for (final entity in dir.listSync(recursive: false)) {
      if (entity is File) {
        final relativePath = p.relative(entity.path, from: basePath);
        // print('Adding File: $relativePath');
        final bytes = entity.readAsBytesSync();
        archive.addFile(ArchiveFile(relativePath, bytes.length, bytes));
      } else if (entity is Directory) {
        final relativePath = p.relative(entity.path, from: basePath);
        // print('Adding Directory: $relativePath/');
        archive.addFile(ArchiveFile('$relativePath/', 0, []));
        addDirectoryToArchive(entity, basePath);
      }
    }
  }

  addDirectoryToArchive(sourceDir, sourceDir.path);

  // Encode the archive to ZIP
  final zipData = ZipEncoder().encode(archive);

  await File(zipFilePath).writeAsBytes(zipData, flush: true);
  return zipFilePath;
}
