import 'package:can_image/feature/auth/set_password/view/set_password_page.dart';
import 'package:can_image/feature/auth/verify_otp/view/verify_otp_page.dart';
import 'package:flutter/material.dart';

import '../../core/custom/custom.dart';
import '../../feature/auth/forgot_password/view/forgot_password_page.dart';
import '../../feature/auth/login/view/login_page.dart';
import '../../feature/auth/signUp/view/sign_up_page.dart';
import '../../feature/home/view/home_page.dart';
import 'app_navigation.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    return switch (settings.name) {
      AppPages.login => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const LoginPage(),
      ),
      AppPages.signUp => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          return const SignUpPage();
        },
      ),
      AppPages.forgotPassword => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const ForgotPasswordPage(),
      ),
      AppPages.setPassword => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const SetPasswordPage(),
      ),
      AppPages.verifyOtp => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const VerifyOtpPage(),
      ),
      AppPages.home => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const HomePage(),
      ),
      _ => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const CustomNoPageWidget(),
      ),
    };
  }
}
