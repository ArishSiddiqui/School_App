import 'package:can_image/config/navigation/navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/color_const.dart';
import '../../../core/custom/custom.dart';
// import '../presentor/home_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
  }

  final List<Map<String, dynamic>> services = [
    {
      "name": "Pre-Recce",
      "icon": Icons.aspect_ratio_rounded,
      "pageName": AppPages.home,
    },
    {
      "name": "Execution",
      "icon": Icons.imagesearch_roller_rounded,
      "pageName": AppPages.home,
    },
    {
      "name": "Post-Recce",
      "icon": Icons.handyman_rounded,
      "pageName": AppPages.home,
    },
    {
      "name": "Others",
      "icon": Icons.home_repair_service_rounded,
      "pageName": AppPages.home,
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
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
              child: Text(
                "Hi, User Name",
                style: TextStyle(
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
                itemBuilder: (context, index) => Container(
                  decoration: BoxDecoration(
                    color: ColorsConst.bgGrey,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(services[index]["icon"], color: ColorsConst.primary),
                      const SizedBox(height: 8.0),
                      Text(
                        services[index]["name"],
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: ColorsConst.textGrey2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
