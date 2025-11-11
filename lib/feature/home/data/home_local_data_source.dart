import '../../../../config/local_storage/app_local_prefs.dart';
import '../../../core/const/app_const.dart';

abstract class HomeLocalDataSource {
  Future<void> storeMasterData({
    required String id,
    required List<Map<String, dynamic>> data,
  });
  List<Map<String, dynamic>> getMasterData(String id);
  String? getLogUploadDateTime();
  Future<void> updateLogUploadDateTime(String dateTime);
  Future<void> logOut();
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  final AppLocalPrefs masterDBPref;
  final AppLocalPrefs userDBPref;
  HomeLocalDataSourceImpl({
    required this.masterDBPref,
    required this.userDBPref,
  });

  @override
  Future<void> storeMasterData({
    required String id,
    required List<Map<String, dynamic>> data,
  }) async {
    await masterDBPref.createOrUpdateWithType<List<Map<String, dynamic>>>(
      id,
      data,
    );
  }

  @override
  List<Map<String, dynamic>> getMasterData(String id) {
    return ((masterDBPref.readWithType(id) ?? []) as List)
        .map((d) => Map<String, dynamic>.from(d))
        .toList();
  }

  @override
  Future<void> logOut() async {
    await userDBPref.delete(userDataKey);
  }

  @override
  String? getLogUploadDateTime() {
    return userDBPref.readWithType(logUploadedAtKey);
  }

  @override
  Future<void> updateLogUploadDateTime(String dateTime) async {
    await userDBPref.createOrUpdateWithType<String>(logUploadedAtKey, dateTime);
  }
}
