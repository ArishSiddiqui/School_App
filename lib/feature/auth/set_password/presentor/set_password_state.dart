import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class SetPasswordState extends Equatable {
  final bool isCorrectPassword;
  final ApiStatus status;
  const SetPasswordState({
    this.isCorrectPassword = false,
    this.status = ApiStatus.initial,
  });

  SetPasswordState copywith({bool? isCorrectPassword, ApiStatus? status}) {
    return SetPasswordState(
      isCorrectPassword: isCorrectPassword ?? this.isCorrectPassword,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [isCorrectPassword, status];
}
