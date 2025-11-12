import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'config/multi_language/multi_language.dart';
import 'config/navigation/navigator.dart';
import 'core/const/app_const.dart';
import 'core/const/theme_const.dart';
import 'core/custom/custom.dart';
import 'core/logManager/log_manager.dart';
import 'injection_container.dart' as di;

void main() async {
  runZonedGuarded(
    () async {
      ErrorWidget.builder = (FlutterErrorDetails details) {
        return CustomErrorWidget(details: details);
      };

      WidgetsFlutterBinding.ensureInitialized();
      final dir = await getApplicationDocumentsDirectory();
      Hive.init(dir.path);
      await AppConst.init();
      await di.init();
      await Firebase.initializeApp();

      // Capture Flutter framework errors
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.dumpErrorToConsole(details);
        FirebaseCrashlytics.instance.recordFlutterFatalError(details);
        LogManager.traceEvent(
          'FlutterError',
          details.exceptionAsString(),
          metadata: {
            'context': details.context?.toDescription(),
            'stack': details.stack?.toString(),
            'library': details.library,
          },
        );
      };

      // Capture errors on PlatformDispatcher
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        LogManager.traceEvent(
          'PlatformDispatcherError',
          error.toString(),
          metadata: {'stack': stack.toString()},
        );
        return true;
      };
      runApp(const ProviderScope(child: MyApp()));
    },
    (error, stack) {
      LogManager.traceEvent(
        'UncaughtError',
        error.toString(),
        metadata: {'stack': stack.toString()},
      );
    },
  );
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
          onGenerateRoute: AppRoutes.generateRoute,
        );
      },
    );
  }
}
