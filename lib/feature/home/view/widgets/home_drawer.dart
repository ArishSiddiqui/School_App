import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../presentor/home_riverpod.dart';

class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(homeProvider.notifier);
    return Drawer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Image.asset(
                      AssetImages.canImageLogo,
                      width: screenWidth! * 0.3,
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Head.back(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: 2,
                  itemBuilder: (context, index) => ListTile(
                    title: Text(
                      'Item 1',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: ColorsConst.textDarkBlack,
                      ),
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              ListTile(
                onTap: notifier.logOut,
                title: const Row(
                  spacing: 8.0,
                  children: [
                    Icon(Icons.logout_rounded, color: ColorsConst.warningRed),
                    Expanded(
                      child: Text(
                        'Log out',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: ColorsConst.warningRed,
                        ),
                      ),
                    ),
                  ],
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
