import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../injection_container.dart';
import '../../../config/local_storage/app_local_prefs.dart';
import '../../../core/const/app_const.dart';

class SplashStateNotifier extends StateNotifier<void> {
  final AppLocalPrefs userDBPref;
  SplashStateNotifier({required this.userDBPref}) : super(null);

  String? getStoredLanguage() {
    final data = userDBPref.read(userLanguage);
    return data?[userLanguage];
  }

  void goToNextPage() async {
    await Future.delayed(const Duration(seconds: 2));
    final data = userDBPref.read(userLanguage);
    if (data == null) {
      Head.off(AppPages.language);
      return;
    }
    Head.off(AppPages.preRecceProject);
  }
}

final splashProvider = StateNotifierProvider<SplashStateNotifier, void>(
  (ref) => sl<SplashStateNotifier>(),
);
