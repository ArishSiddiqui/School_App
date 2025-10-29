import '../../../../config/local_storage/app_local_prefs.dart';

abstract class RaiseIssueLocalDataSource {
  // Pre-Recce
  List<Map<String, dynamic>> getAllPreRecceProjects();
  List<Map<String, dynamic>> getAllPreReccePlans();
  List<Map<String, dynamic>> getAllPreRecceRooms();
  List<Map<String, dynamic>> getAllPreRecceWalls();

  // Execution
  List<Map<String, dynamic>> getAllExecutionProjects();
  List<Map<String, dynamic>> getAllExecutionPlans();
  List<Map<String, dynamic>> getAllExecutionRooms();
  List<Map<String, dynamic>> getAllExecutionWalls();
  List<Map<String, dynamic>> getAllExecutionPanels();

  // Post-Recce
  List<Map<String, dynamic>> getAllPostRecceProjects();
  List<Map<String, dynamic>> getAllPostReccePlans();
  List<Map<String, dynamic>> getAllPostRecceRooms();
  List<Map<String, dynamic>> getAllPostRecceWalls();
  List<Map<String, dynamic>> getAllPostReccePanels();

  // Pre-Recce
  List<Map<String, dynamic>> getAllOtherProjects();
  List<Map<String, dynamic>> getAllOtherPlans();
  List<Map<String, dynamic>> getAllOtherRooms();
  List<Map<String, dynamic>> getAllOtherWalls();
}

class RaiseIssueLocalDataSourceImpl implements RaiseIssueLocalDataSource {
  final AppLocalPrefs preRecceprojectDBPref;
  final AppLocalPrefs preRecceplanDBPref;
  final AppLocalPrefs preRecceroomDBPref;
  final AppLocalPrefs preReccewallDBPref;
  final AppLocalPrefs executionprojectDBPref;
  final AppLocalPrefs executionplanDBPref;
  final AppLocalPrefs executionroomDBPref;
  final AppLocalPrefs executionwallDBPref;
  final AppLocalPrefs executionpanelDBPref;
  final AppLocalPrefs postRecceprojectDBPref;
  final AppLocalPrefs postRecceplanDBPref;
  final AppLocalPrefs postRecceroomDBPref;
  final AppLocalPrefs postReccewallDBPref;
  final AppLocalPrefs postReccepanelDBPref;
  final AppLocalPrefs otherprojectDBPref;
  final AppLocalPrefs otherplanDBPref;
  final AppLocalPrefs otherroomDBPref;
  final AppLocalPrefs otherwallDBPref;

  RaiseIssueLocalDataSourceImpl({
    required this.preRecceprojectDBPref,
    required this.preRecceplanDBPref,
    required this.preRecceroomDBPref,
    required this.preReccewallDBPref,
    required this.executionprojectDBPref,
    required this.executionplanDBPref,
    required this.executionroomDBPref,
    required this.executionwallDBPref,
    required this.executionpanelDBPref,
    required this.postRecceprojectDBPref,
    required this.postRecceplanDBPref,
    required this.postRecceroomDBPref,
    required this.postReccewallDBPref,
    required this.postReccepanelDBPref,
    required this.otherprojectDBPref,
    required this.otherplanDBPref,
    required this.otherroomDBPref,
    required this.otherwallDBPref,
  });

  // Pre-Recce
  @override
  List<Map<String, dynamic>> getAllPreRecceProjects() {
    return _getAllFromPref(preRecceprojectDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllPreReccePlans() {
    return _getAllFromPref(preRecceplanDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllPreRecceRooms() {
    return _getAllFromPref(preRecceroomDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllPreRecceWalls() {
    return _getAllFromPref(preReccewallDBPref);
  }

  // Execution
  @override
  List<Map<String, dynamic>> getAllExecutionProjects() {
    return _getAllFromPref(executionprojectDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllExecutionPlans() {
    return _getAllFromPref(executionplanDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllExecutionRooms() {
    return _getAllFromPref(executionroomDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllExecutionWalls() {
    return _getAllFromPref(executionwallDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllExecutionPanels() {
    return _getAllFromPref(executionpanelDBPref);
  }

  // Post-Recce
  @override
  List<Map<String, dynamic>> getAllPostRecceProjects() {
    return _getAllFromPref(postRecceprojectDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllPostReccePlans() {
    return _getAllFromPref(postRecceplanDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllPostRecceRooms() {
    return _getAllFromPref(postRecceroomDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllPostRecceWalls() {
    return _getAllFromPref(postReccewallDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllPostReccePanels() {
    return _getAllFromPref(postReccepanelDBPref);
  }

  // Other
  @override
  List<Map<String, dynamic>> getAllOtherProjects() {
    return _getAllFromPref(otherprojectDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllOtherPlans() {
    return _getAllFromPref(otherplanDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllOtherRooms() {
    return _getAllFromPref(otherroomDBPref);
  }

  @override
  List<Map<String, dynamic>> getAllOtherWalls() {
    return _getAllFromPref(otherwallDBPref);
  }

  // Helper method to reduce code repetition
  List<Map<String, dynamic>> _getAllFromPref(AppLocalPrefs pref) {
    final List<Map<String, dynamic>> allData = [];
    final Map data = pref.readAll();
    data.forEach((k, v) => allData.add(Map<String, dynamic>.from(v)));
    return allData;
  }
}
