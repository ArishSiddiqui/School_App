import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/local_storage/app_local_prefs.dart';
// import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'login_repository.dart';
import 'login_state.dart';

class LoginStateNotifier extends StateNotifier<LoginState> {
  final AppLocalPrefs appLocalPrefs;
  final LoginRepository repository;
  LoginStateNotifier({required this.appLocalPrefs, required this.repository})
    : super(const LoginState());

  void updateRememberMe(bool? val) {
    state = state.copywith(rememberMe: val);
  }

  Future<void> login({required String cred, required String password}) async {
    state = state.copywith(status: ApiStatus.loading);
    final loginData = {
      "loginid": cred,
      "password": password,
      "uid": AppConst.deviceID,
    };
    final result = await repository.login(loginData);
    result.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(status: ApiStatus.success);
      },
    );
  }
}

final loginProvider = StateNotifierProvider<LoginStateNotifier, LoginState>(
  (ref) => sl<LoginStateNotifier>(),
);
