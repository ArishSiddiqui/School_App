import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class SetPasswordState extends Equatable {
  final bool loading;
  final ApiStatus status;
  const SetPasswordState({
    this.loading = false,
    this.status = ApiStatus.initial,
  });

  SetPasswordState copywith({bool? loading, ApiStatus? status}) {
    return SetPasswordState(
      loading: loading ?? this.loading,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [loading, status];
}
