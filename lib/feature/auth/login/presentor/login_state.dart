import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class LoginState extends Equatable {
  final bool rememberMe;
  final ApiStatus status;
  const LoginState({this.rememberMe = true, this.status = ApiStatus.initial});

  LoginState copywith({bool? rememberMe, ApiStatus? status}) {
    return LoginState(
      rememberMe: rememberMe ?? this.rememberMe,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [rememberMe, status];
}
