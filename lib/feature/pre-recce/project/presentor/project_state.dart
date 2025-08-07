import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ProjectState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> projects;
  const ProjectState({
    this.status = ApiStatus.initial,
    this.projects = const <Map<String, dynamic>>[],
  });

  ProjectState copywith({
    List<Map<String, dynamic>>? projects,
    ApiStatus? status,
  }) {
    return ProjectState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
    );
  }

  @override
  List<Object?> get props => [status, projects];
}
