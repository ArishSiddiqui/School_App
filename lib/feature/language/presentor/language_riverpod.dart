import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../injection_container.dart';
import 'language_state.dart';

class LanguageStateNotifier extends StateNotifier<LanguageState> {
  LanguageStateNotifier() : super(const LanguageState());

  void selectLangugae(String language) {
    state = state.copywith(selectedLangugae: language);
  }
}

final languageProvider =
    StateNotifierProvider<LanguageStateNotifier, LanguageState>(
      (ref) => sl<LanguageStateNotifier>(),
    );
