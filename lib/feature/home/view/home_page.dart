import 'dart:async';

import 'package:can_image/config/navigation/navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/color_const.dart';
import '../../../core/appChecker/app_checker.dart';
// import '../../../core/const/app_const.dart';
import '../../../core/const/app_const.dart';
import '../../../core/custom/custom.dart';
import 'widgets/widgets.dart';
// import '../presentor/home_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  StreamSubscription<List<AppChecks>>? _subscription;
  bool showingPopUp = false;

  @override
  void dispose() {
    super.dispose();
    _subscription?.cancel();
  }

  @override
  void initState() {
    super.initState();
    // _subscription = DeviceChecksService.startMonitoring().listen((
    //   validationList,
    // ) async {
    // if (showingPopUp) {
    //   showingPopUp = false;
    //   Head.back();
    // }
    // if (validationList.isNotEmpty) {
    //   await showDialog(
    //     context: navigatorKey.currentContext ?? context,
    //     barrierDismissible: false,
    //     builder: (context) {
    //       showingPopUp = true;
    //       return AlertDialog(
    //         backgroundColor: ColorsConst.white,
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadiusGeometry.circular(12.0),
    //           side: const BorderSide(color: ColorsConst.borderGrey),
    //         ),
    //         contentPadding: const EdgeInsets.all(16.0),
    //         content: ValidationErrorDialog(
    //           errors: validationList,
    //           onOkTap: () {
    //             showingPopUp = false;
    //             Head.back();
    //           },
    //         ),
    //       );
    //     },
    //   );
    //   showingPopUp = false;
    // }
    // });
  }

  final List<Map<String, dynamic>> services = [
    {
      "name": "Pre-Recce",
      "icon": Icons.aspect_ratio_rounded,
      "pageName": AppPages.preRecceProject,
    },
    {
      "name": "Execution",
      "icon": Icons.imagesearch_roller_rounded,
      // "pageName": ,
    },
    {
      "name": "Post-Recce",
      "icon": Icons.handyman_rounded,
      // "pageName": AppPages.home,
    },
    {
      "name": "Others",
      "icon": Icons.home_repair_service_rounded,
      // "pageName": AppPages.home,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // final homeData = ref.watch(homeProvider);
    return Scaffold(
      appBar: CustomAppBar(
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.menu_rounded)),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 20.0,
                horizontal: 16.0,
              ),
              child: Text(
                "Hi, $userName",
                style: const TextStyle(
                  fontSize: 20.0,
                  color: ColorsConst.textBlack,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                itemCount: services.length,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.4,
                  crossAxisSpacing: 12.0,
                  mainAxisSpacing: 12.0,
                ),
                itemBuilder: (context, index) => DashBoardCard(
                  name: services[index]["name"],
                  icon: services[index]["icon"],
                  pageName: services[index]["pageName"],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
