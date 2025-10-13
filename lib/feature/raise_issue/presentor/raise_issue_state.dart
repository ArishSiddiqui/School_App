import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class RaiseIssueState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> allProjects;
  final List<Map<String, dynamic>> allPlans;
  final List<Map<String, dynamic>> allRooms;
  final List<Map<String, dynamic>> allWalls;
  final List<Map<String, dynamic>> allPanels;
  final Map<String, dynamic>? project;
  final Map<String, dynamic>? plan;
  final Map<String, dynamic>? room;
  final Map<String, dynamic>? wall;
  final Map<String, dynamic>? panel;
  final String? department;
  final String? feature;
  final bool loadingData;

  const RaiseIssueState({
    this.status = ApiStatus.initial,
    this.allProjects = const <Map<String, dynamic>>[],
    this.allPlans = const <Map<String, dynamic>>[],
    this.allRooms = const <Map<String, dynamic>>[],
    this.allWalls = const <Map<String, dynamic>>[],
    this.allPanels = const <Map<String, dynamic>>[],
    this.project,
    this.plan,
    this.room,
    this.wall,
    this.panel,
    this.department,
    this.feature,
    this.loadingData = false,
  });

  RaiseIssueState copyWith({
    ApiStatus? status,
    List<Map<String, dynamic>>? allProjects,
    List<Map<String, dynamic>>? allPlans,
    List<Map<String, dynamic>>? allRooms,
    List<Map<String, dynamic>>? allWalls,
    List<Map<String, dynamic>>? allPanels,
    Map<String, dynamic>? project,
    Map<String, dynamic>? plan,
    Map<String, dynamic>? room,
    Map<String, dynamic>? wall,
    Map<String, dynamic>? panel,
    String? department,
    String? feature,
    bool? loadingData,
  }) {
    return RaiseIssueState(
      status: status ?? this.status,
      allProjects: allProjects ?? this.allProjects,
      allPlans: allPlans ?? this.allPlans,
      allRooms: allRooms ?? this.allRooms,
      allWalls: allWalls ?? this.allWalls,
      allPanels: allPanels ?? this.allPanels,
      project: project ?? this.project,
      plan: plan ?? this.plan,
      room: room ?? this.room,
      wall: wall ?? this.wall,
      panel: panel ?? this.panel,
      department: department ?? this.department,
      feature: feature ?? this.feature,
      loadingData: loadingData ?? this.loadingData,
    );
  }

  @override
  List<Object?> get props => [
    allProjects,
    allPlans,
    allRooms,
    allWalls,
    allPanels,
    project,
    plan,
    room,
    wall,
    panel,
    department,
    feature,
    loadingData,
  ];
}
