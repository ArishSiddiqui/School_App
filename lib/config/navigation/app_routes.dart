import 'package:flutter/material.dart';

import '../../core/custom/custom.dart';
import '../../feature/auth/forgot_password/view/forgot_password_page.dart';
import '../../feature/auth/login/view/login_page.dart';
import '../../feature/auth/set_password/view/set_password_page.dart';
import '../../feature/auth/signUp/view/sign_up_page.dart';
import '../../feature/auth/verify_otp/view/verify_otp_page.dart';
import '../../feature/home/view/home_page.dart';
import '../../feature/language/view/language_page.dart';
import '../../feature/pre-recce/plan/view/plan_page.dart';
import '../../feature/pre-recce/project/view/project_page.dart';
import '../../feature/pre-recce/room/view/room_detail_page.dart';
import '../../feature/pre-recce/room/view/room_page.dart';
import '../../feature/pre-recce/wall/view/add_object_page.dart';
import '../../feature/pre-recce/wall/view/wall_page.dart';
import '../../feature/splash_screen/view/splash_page.dart';
import '../../feature/video_image_viewer/image_viewer.dart';
import '../../feature/video_image_viewer/video_player.dart';
import 'app_navigation.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    return switch (settings.name) {
      AppPages.splash => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const SplashPage(),
      ),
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
        builder: (BuildContext context) =>
            SetPasswordPage(userId: settings.arguments as String),
      ),
      AppPages.verifyOtp => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final data = settings.arguments as VerifyOtpPageData;
          return VerifyOtpPage(mobileNo: data.mobileNo, userID: data.userID);
        },
      ),
      AppPages.home => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const HomePage(),
      ),
      AppPages.language => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const LanguagePage(),
      ),
      AppPages.preRecceProject => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const ProjectPage(),
      ),
      AppPages.preRecceWall => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceWallPageData data =
              settings.arguments as PreRecceWallPageData;
          return WallPage(roomData: data.roomData, wallData: data.wallData);
        },
      ),
      AppPages.addWallObject => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceAddObjectPageData data =
              settings.arguments as PreRecceAddObjectPageData;
          return AddObjectPage(
            wallData: data.wallData,
            isSynced: data.isSynced,
          );
        },
      ),
      AppPages.preReccePlan => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreReccePlanPageData data =
              settings.arguments as PreReccePlanPageData;
          return PlanPage(
            projectID: data.projectID,
            projectName: data.projectName,
          );
        },
      ),
      AppPages.preRecceRoom => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceRoomPageData data =
              settings.arguments as PreRecceRoomPageData;
          return RoomPage(school: data.school);
        },
      ),
      AppPages.preRecceRoomDetail => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          return RoomDetailPage(
            roomData: settings.arguments as Map<String, dynamic>,
          );
        },
      ),
      AppPages.videoPlayer => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final VideoImageViewerData data =
              settings.arguments as VideoImageViewerData;
          return VideoPlayerPage(path: data.path, isNetwork: data.isNetwork);
        },
      ),
      AppPages.imageViewer => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final VideoImageViewerData data =
              settings.arguments as VideoImageViewerData;
          return ImageViewerPage(path: data.path, isNetwork: data.isNetwork);
        },
      ),
      _ => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const CustomNoPageWidget(),
      ),
    };
  }
}

class VideoImageViewerData {
  final String path;
  final bool isNetwork;
  const VideoImageViewerData({required this.path, this.isNetwork = false});
}

class VerifyOtpPageData {
  final String mobileNo;
  final String userID;
  const VerifyOtpPageData({required this.mobileNo, required this.userID});
}

class PreReccePlanPageData {
  final int projectID;
  final String projectName;
  const PreReccePlanPageData({
    required this.projectID,
    required this.projectName,
  });
}

class PreRecceAddObjectPageData {
  final Map<String, dynamic> wallData;
  final bool isSynced;
  const PreRecceAddObjectPageData({
    required this.wallData,
    required this.isSynced,
  });
}

class PreRecceRoomPageData {
  final Map<String, dynamic> school;
  const PreRecceRoomPageData({required this.school});
}

class PreRecceWallPageData {
  final Map<String, dynamic> roomData;
  final Map<String, dynamic> wallData;
  const PreRecceWallPageData({required this.roomData, required this.wallData});
}
