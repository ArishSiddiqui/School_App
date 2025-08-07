import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/multi_language/multi_language.dart';
import '../../../core/const/app_const.dart';
import '../../../core/const/asset_const.dart';
import '../presentor/splash_riverpod.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final langCode = ref.read(splashProvider.notifier).getStoredLanguage();
      if (langCode != null) {
        ref.read(localeProvider.notifier).state = Locale(langCode);
      }
      ref.read(splashProvider.notifier).goToNextPage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AssetImages.canImageLogo,
              width: screenWidth! * 0.65,
              fit: BoxFit.fitWidth,
            ),
          ],
        ),
      ),
    );
  }
}
