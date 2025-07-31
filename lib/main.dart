import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/navigation/navigator.dart';
import 'core/const/app_const.dart';
import 'core/const/theme_const.dart';
import 'core/custom/custom.dart';
import 'core/networkChecker/network_checker.dart';
import 'injection_container.dart' as di;

void main() async {
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return CustomErrorWidget(details: details);
  };

  WidgetsFlutterBinding.ensureInitialized();
  await AppConst.init();
  await di.init();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  initState() {
    super.initState();
    verifyConnection();
  }

  @override
  Widget build(BuildContext context) {
    final mQ = MediaQuery.of(context);
    screenHeight = mQ.size.height;
    screenWidth = mQ.size.width;
    pendingScreenHeight =
        mQ.size.height - (mQ.viewPadding.top + kBottomNavigationBarHeight);
    return MaterialApp(
      title: 'Flutter Demo',
      scaffoldMessengerKey: messangerKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeConst.appTheme,
      navigatorKey: navigatorKey,
      initialRoute: AppPages.verifyOtp,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
