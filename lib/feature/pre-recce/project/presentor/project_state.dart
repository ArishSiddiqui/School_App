import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ProjectState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> projects;
  final List<Map<String, dynamic>> plans;
  const ProjectState({
    this.status = ApiStatus.initial,
    this.projects = const <Map<String, dynamic>>[],
    this.plans = const <Map<String, dynamic>>[],
  });

  ProjectState copywith({
    List<Map<String, dynamic>>? projects,
    List<Map<String, dynamic>>? plans,
    ApiStatus? status,
  }) {
    return ProjectState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      plans: plans ?? this.plans,
    );
  }

  @override
  List<Object?> get props => [status, projects, plans];
}
