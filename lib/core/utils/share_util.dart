import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';

import 'snack_bar_util.dart';

class ShareUtil {
  static final _instance = SharePlus.instance;

  static Future<void> shareFile(String path) async {
    final params = ShareParams(files: [XFile(path)]);

    final result = await _instance.share(params);

    if (result.status == ShareResultStatus.success) {
      showCustomSnackBar(message: 'File shared successfully!');
    } else if (result.status == ShareResultStatus.unavailable) {
      showCustomSnackBar(
        message: 'No compatible app found to share this file.',
      );
    }
  }
}
