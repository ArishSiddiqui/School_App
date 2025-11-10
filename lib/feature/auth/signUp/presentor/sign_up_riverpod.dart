import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'sign_up_repository.dart';
import 'sign_up_state.dart';

class SignUpStateNotifier extends StateNotifier<SignUpState> {
  final SignUpRepository repository;
  SignUpStateNotifier({required this.repository}) : super(const SignUpState());

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required String password,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final signUpData = {
      "firstName": firstName,
      "lastName": lastName,
      "phone": mobileNumber,
      "password": password,
      "uid": AppConst.deviceID,
    };
    LogManager.traceEvent(
      gesture,
      "User initiated the account creation process.",
    );
    final result = await repository.signUp(signUpData);
    await result.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) async {
        final updateSignUpData = {
          "id": apiData["data"]?["id"] ?? "",
          "uid": AppConst.deviceID,
        };
        final updateResult = await repository.updateSignUp(updateSignUpData);
        updateResult.fold(
          (failure) {
            state = state.copywith(status: ApiStatus.error);
            showCustomSnackBar(message: failure.message ?? 'An error occurred');
          },
          (apiData) {
            state = state.copywith(status: ApiStatus.success);
            showCustomSnackBar(message: 'Registration successful!');
            Head.offAll(AppPages.login);
          },
        );
      },
    );
  }
}

final signUpProvider = StateNotifierProvider<SignUpStateNotifier, SignUpState>(
  (ref) => sl<SignUpStateNotifier>(),
);
