import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'config/multi_language/multi_language.dart';
import 'config/navigation/navigator.dart';
import 'core/const/app_const.dart';
import 'core/const/theme_const.dart';
import 'core/custom/custom.dart';
import 'injection_container.dart' as di;

void main() async {
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return CustomErrorWidget(details: details);
  };

  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  await AppConst.init();
  CustomLogger.p(AppConst.appStoragePath);
  await di.init();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mQ = MediaQuery.of(context);
    screenHeight = mQ.size.height;
    screenWidth = mQ.size.width;
    pendingScreenHeight =
        mQ.size.height - (mQ.viewPadding.top + mQ.viewPadding.bottom);
    return Consumer(
      builder: (context, ref, _) {
        final locale = ref.watch(localeProvider);
        return MaterialApp(
          title: 'Can Image',
          locale: locale,
          supportedLocales: supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          scaffoldMessengerKey: messangerKey,
          debugShowCheckedModeBanner: false,
          theme: ThemeConst.appTheme,
          navigatorKey: navigatorKey,
          // initialRoute: AppPages.login,
          onGenerateRoute: AppRoutes.generateRoute,
        );
      },
    );
  }
}
