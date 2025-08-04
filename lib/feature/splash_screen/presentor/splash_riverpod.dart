import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../injection_container.dart';

class SplashStateNotifier extends StateNotifier<void> {
  SplashStateNotifier() : super(null);

  void goToNextPage() async {
    await Future.delayed(const Duration(seconds: 2));
    Head.to(AppPages.language);
  }
}

final splashProvider = StateNotifierProvider<SplashStateNotifier, void>(
  (ref) => sl<SplashStateNotifier>(),
);
