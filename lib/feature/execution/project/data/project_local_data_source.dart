import '../../../../config/local_storage/app_local_prefs.dart';
import '../../../../core/error/exceptions.dart';

abstract class ExecutionProjectLocalDataSource {
  List<Map<String, dynamic>> getProjects();
  List<Map<String, dynamic>> getPlans();
  Map<String, dynamic> getPlanByID(String planID);
  Future<void> createProject({
    required String id,
    required Map<String, dynamic> project,
  });
  Future<void> createPlan({
    required String id,
    required Map<String, dynamic> plan,
  });
  // Room Operations
  Future<void> createRoom({
    required String id,
    required Map<String, dynamic> room,
  });
  Map<String, dynamic> getRoomByRoomID(String roomID);
  Future<void> deleteRoom(String id);
  // Wall Operations
  Future<void> createWall({
    required String id,
    required Map<String, dynamic> wall,
  });
  Map<String, dynamic> getWallByWallID(String id);
  Future<void> deleteWall(String id);
  // Panel Operations
  Future<void> createPanel({
    required String id,
    required Map<String, dynamic> panel,
  });
  Map<String, dynamic> getPanelByPanelID(String id);
  Future<void> deletePanel(String id);
  List<Map<String, dynamic>> getPanelByPanelIds(List<String> ids);
}

class ExecutionProjectLocalDataSourceImpl
    implements ExecutionProjectLocalDataSource {
  final AppLocalPrefs projectDBPref;
  final AppLocalPrefs planDBPref;
  final AppLocalPrefs roomDBPref;
  final AppLocalPrefs wallDBPref;
  final AppLocalPrefs panelDBPref;
  ExecutionProjectLocalDataSourceImpl({
    required this.projectDBPref,
    required this.planDBPref,
    required this.roomDBPref,
    required this.wallDBPref,
    required this.panelDBPref,
  });
  @override
  List<Map<String, dynamic>> getPlans() {
    List<Map<String, dynamic>> allPlans = [];
    final data = planDBPref.readAll();
    if (data.isNotEmpty) {
      allPlans = data.entries.map((e) {
        return Map<String, dynamic>.from(e.value);
      }).toList();
    }
    return allPlans;
  }

  @override
  List<Map<String, dynamic>> getProjects() {
    List<Map<String, dynamic>> allProjects = [];
    final data = projectDBPref.readAll();
    if (data.isNotEmpty) {
      allProjects = data.entries.map((e) {
        return Map<String, dynamic>.from(e.value);
      }).toList();
    }
    return allProjects;
  }

  @override
  Future<void> createProject({
    required String id,
    required Map<String, dynamic> project,
  }) async {
    Map<String, dynamic> data = projectDBPref.read(id) ?? {};
    data.addAll(project);
    await projectDBPref.createOrUpdate(id, data);
  }

  @override
  Future<void> createPlan({
    required String id,
    required Map<String, dynamic> plan,
  }) async {
    Map<String, dynamic> data = planDBPref.read(id) ?? {};
    data.addAll(plan);
    await planDBPref.createOrUpdate(id, data);
  }

  // Panel Operations

  @override
  Future<void> createPanel({
    required String id,
    required Map<String, dynamic> panel,
  }) async {
    Map<String, dynamic> data = panelDBPref.read(id) ?? {};
    data.addAll(panel);
    await panelDBPref.createOrUpdate(id, data);
  }

  @override
  Map<String, dynamic> getPanelByPanelID(String id) {
    final Map<String, dynamic>? panel = panelDBPref.read(id);
    if (panel != null) {
      return panel;
    } else {
      throw LocalDBException("Failed to find panel with id: $id");
    }
  }

  @override
  Future<void> deletePanel(String id) async {
    await panelDBPref.delete(id);
  }

  // Room Operations

  @override
  Future<void> createRoom({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    Map<String, dynamic> data = roomDBPref.read(id) ?? {};
    data.addAll(room);
    await roomDBPref.createOrUpdate(id, data);
  }

  @override
  Map<String, dynamic> getRoomByRoomID(String roomID) {
    final Map<String, dynamic>? room = roomDBPref.read(roomID);
    if (room != null) {
      return room;
    } else {
      throw LocalDBException("Failed to find room with id: $roomID");
    }
  }

  @override
  Future<void> deleteRoom(String id) async {
    await roomDBPref.delete(id);
  }

  // Wall Operations

  @override
  Future<void> createWall({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    Map<String, dynamic> data = wallDBPref.read(id) ?? {};
    data.addAll(wall);
    await wallDBPref.createOrUpdate(id, data);
  }

  @override
  Map<String, dynamic> getWallByWallID(String id) {
    final Map<String, dynamic>? wall = wallDBPref.read(id);
    if (wall != null) {
      return wall;
    } else {
      throw LocalDBException("Failed to find wall with id: $id");
    }
  }

  @override
  Future<void> deleteWall(String id) async {
    await wallDBPref.delete(id);
  }

  @override
  List<Map<String, dynamic>> getPanelByPanelIds(List<String> ids) {
    List<Map<String, dynamic>> allObjects = [];
    for (String id in ids) {
      final Map<String, dynamic> object = panelDBPref.read(id) ?? {};
      allObjects.add(object);
    }
    return allObjects;
  }

  @override
  Map<String, dynamic> getPlanByID(String planID) {
    final Map<String, dynamic>? plan = planDBPref.read(planID);
    if (plan != null) {
      return plan;
    } else {
      throw LocalDBException("Failed to find plan with id: $planID");
    }
  }
}
