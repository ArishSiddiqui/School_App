import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../injection_container.dart';
import 'language_state.dart';

class LanguageStateNotifier extends StateNotifier<LanguageState> {
  LanguageStateNotifier() : super(const LanguageState());

  Timer? _timer;

  void startTimer() {
    _timer?.cancel();
    state = state.copywith(showTimer: true);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.seconds > 0) {
        int second = state.seconds;
        state = state.copywith(seconds: second - 1);
      } else {
        state = state.copywith(seconds: 60, showTimer: false);
        _timer?.cancel();
      }
    });
  }

  void udateCanVerify(bool val) {
    state = state.copywith(canVerify: val);
  }

  void goToResetPassword() {
    Head.to(AppPages.setPassword);
  }
}

final languageProvider =
    StateNotifierProvider<LanguageStateNotifier, LanguageState>(
      (ref) => sl<LanguageStateNotifier>(),
    );
