import '../../../../config/local_storage/app_local_prefs.dart';

abstract class WallLocalDataSource {
  List<Map<String, dynamic>> getPlans();
}

class WallLocalDataSourceImpl implements WallLocalDataSource {
  final AppLocalPrefs wallDBPref, objectDBPref;
  WallLocalDataSourceImpl({
    required this.wallDBPref,
    required this.objectDBPref,
  });
  @override
  List<Map<String, dynamic>> getPlans() {
    List<Map<String, dynamic>> allPlans = [];
    // final data = planDBPref.readAll();
    // if (data.isNotEmpty) {
    //   allPlans = data.entries.map((e) {
    //     return Map<String, dynamic>.from(e.value);
    //   }).toList();
    // }
    return allPlans;
  }
}
