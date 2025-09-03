import '../../../../config/local_storage/app_local_prefs.dart';
import '../../../../core/const/app_const.dart';

abstract class LoginLocalDataSource {
  Future<void> updateUserData(Map<String, dynamic> userData);
}

class LoginLocalDataSourceImpl implements LoginLocalDataSource {
  final AppLocalPrefs userDBPref;
  const LoginLocalDataSourceImpl({required this.userDBPref});

  @override
  Future<void> updateUserData(Map<String, dynamic> userData) async {
    await userDBPref.createOrUpdate(userDataKey, userData);
  }
}
