import 'package:equatable/equatable.dart';

import '../../../core/const/app_const.dart';

class HomeState extends Equatable {
  final ApiStatus status;
  const HomeState({this.status = ApiStatus.initial});

  HomeState copywith({ApiStatus? status}) {
    return HomeState(status: status ?? this.status);
  }

  @override
  List<Object?> get props => [status];
}
