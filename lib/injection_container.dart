import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/dio/dio_config.dart';
import 'config/local_storage/app_local_prefs.dart';
import 'feature/auth/forgot_password/data/forgot_password_repository_impl.dart';
import 'feature/auth/forgot_password/data/forgot_password_source.dart';
import 'feature/auth/forgot_password/presentor/forgot_password_repository.dart';
import 'feature/auth/forgot_password/presentor/forgot_password_riverpod.dart';
import 'feature/auth/set_password/data/set_password_data_source.dart';
import 'feature/auth/set_password/data/set_password_repository_impl.dart';
import 'feature/auth/set_password/presentor/set_password_repository.dart';
import 'feature/auth/set_password/presentor/set_password_riverpod.dart';
import 'feature/auth/signUp/presentor/sign_up_riverpod.dart';
import 'feature/auth/login/presentor/login_riverpod.dart';
import 'feature/auth/verify_otp/data/verify_otp_data_source.dart';
import 'feature/auth/verify_otp/data/verify_otp_repository_impl.dart';
import 'feature/auth/verify_otp/presentor/verify_otp_repository.dart';
import 'feature/auth/verify_otp/presentor/verify_otp_riverpod.dart';
import 'feature/home/data/home_data_source.dart';
import 'feature/home/data/home_repository_impl.dart';
import 'feature/home/presentor/home_repository.dart';
import 'feature/home/presentor/home_riverpod.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // State Management
  /// Always use registerFactory for any state management registration.
  sl.registerFactory(() => LoginStateNotifier(appLocalPrefs: sl()));

  sl.registerFactory(() => SignUpStateNotifier());
  sl.registerFactory(() => ForgotPasswordStateNotifier());
  sl.registerFactory(() => SetPasswordStateNotifier());
  sl.registerFactory(() => VerfiyOtpStateNotifier());

  sl.registerFactory(() => HomeStateNotifier(repository: sl()));

  // Repository
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<ForgotPasswordRepository>(
    () => ForgotPasswordRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<SetPasswordRepository>(
    () => SetPasswordRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<VerfiyOtpRepository>(
    () => VerfiyOtpRepositoryImpl(dataSource: sl()),
  );

  // Data Source
  sl.registerLazySingleton<HomeDataSource>(
    () => HomeDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<ForgotPasswordDataSource>(
    () => ForgotPasswordDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<SetPasswordDataSource>(
    () => SetPasswordDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<VerfiyOtpDataSource>(
    () => VerfiyOtpDataSourceImpl(dioClient: sl()),
  );

  // Config
  sl.registerLazySingleton(() => AppLocalPrefs(sP: sl()));

  // Internal
  sl.registerLazySingleton(() => DioClient());

  // External
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPrefs);
}
