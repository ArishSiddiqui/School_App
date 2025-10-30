import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class RaiseIssueState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> allProjects;
  final List<Map<String, dynamic>> allPlans;
  final List<Map<String, dynamic>> allRooms;
  final List<Map<String, dynamic>> allWalls;
  final List<Map<String, dynamic>> allPanels;
  final List<Map<String, dynamic>> filteredPlans;
  final List<Map<String, dynamic>> filteredRooms;
  final List<Map<String, dynamic>> filteredWalls;
  final List<Map<String, dynamic>> filteredPanels;
  final List<Map<String, dynamic>> raisedIssue;
  final Map<String, dynamic>? project;
  final Map<String, dynamic>? plan;
  final Map<String, dynamic>? room;
  final Map<String, dynamic>? wall;
  final Map<String, dynamic>? panel;
  final String? department;
  final String? feature;
  final String? filePath;
  final bool pickingFile;
  final bool isVideFile;
  final bool loadingData;
  final bool refreshing;

  const RaiseIssueState({
    this.status = ApiStatus.initial,
    this.allProjects = const <Map<String, dynamic>>[],
    this.allPlans = const <Map<String, dynamic>>[],
    this.allRooms = const <Map<String, dynamic>>[],
    this.allWalls = const <Map<String, dynamic>>[],
    this.allPanels = const <Map<String, dynamic>>[],
    this.filteredPlans = const <Map<String, dynamic>>[],
    this.filteredPanels = const <Map<String, dynamic>>[],
    this.filteredWalls = const <Map<String, dynamic>>[],
    this.filteredRooms = const <Map<String, dynamic>>[],
    this.raisedIssue = const <Map<String, dynamic>>[],
    this.project,
    this.plan,
    this.room,
    this.wall,
    this.panel,
    this.department,
    this.feature,
    this.filePath,
    this.pickingFile = false,
    this.isVideFile = false,
    this.loadingData = false,
    this.refreshing = false,
  });

  RaiseIssueState copyWith({
    ApiStatus? status,
    List<Map<String, dynamic>>? allProjects,
    List<Map<String, dynamic>>? allPlans,
    List<Map<String, dynamic>>? allRooms,
    List<Map<String, dynamic>>? allWalls,
    List<Map<String, dynamic>>? allPanels,
    List<Map<String, dynamic>>? filteredPlans,
    List<Map<String, dynamic>>? filteredRooms,
    List<Map<String, dynamic>>? filteredWalls,
    List<Map<String, dynamic>>? filteredPanels,
    List<Map<String, dynamic>>? raisedIssue,
    Map<String, dynamic>? project,
    Map<String, dynamic>? plan,
    Map<String, dynamic>? room,
    Map<String, dynamic>? wall,
    Map<String, dynamic>? panel,
    String? department,
    String? feature,
    String? filePath,
    bool? pickingFile,
    bool? isVideFile,
    bool? loadingData,
    bool? refreshing,
  }) {
    return RaiseIssueState(
      status: status ?? this.status,
      allProjects: allProjects ?? this.allProjects,
      allPlans: allPlans ?? this.allPlans,
      allRooms: allRooms ?? this.allRooms,
      allWalls: allWalls ?? this.allWalls,
      allPanels: allPanels ?? this.allPanels,
      filteredPlans: filteredPlans ?? this.filteredPlans,
      filteredRooms: filteredRooms ?? this.filteredRooms,
      filteredWalls: filteredWalls ?? this.filteredWalls,
      filteredPanels: filteredPanels ?? this.filteredPanels,
      raisedIssue: raisedIssue ?? this.raisedIssue,
      project: project ?? this.project,
      plan: plan ?? this.plan,
      room: room ?? this.room,
      wall: wall ?? this.wall,
      panel: panel ?? this.panel,
      department: department ?? this.department,
      feature: feature ?? this.feature,
      filePath: filePath ?? this.filePath,
      pickingFile: pickingFile ?? this.pickingFile,
      isVideFile: isVideFile ?? this.isVideFile,
      loadingData: loadingData ?? this.loadingData,
      refreshing: refreshing ?? this.refreshing,
    );
  }

  @override
  List<Object?> get props => [
    allProjects,
    allPlans,
    allRooms,
    allWalls,
    allPanels,
    filteredPanels,
    filteredPlans,
    filteredRooms,
    filteredWalls,
    raisedIssue,
    project,
    plan,
    room,
    wall,
    panel,
    department,
    feature,
    filePath,
    pickingFile,
    isVideFile,
    loadingData,
    refreshing,
  ];
}
