import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ProjectState extends Equatable {
  final ApiStatus status;
  const ProjectState({this.status = ApiStatus.initial});

  ProjectState copywith({bool? rememberMe, ApiStatus? status}) {
    return ProjectState(
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [status];
}
