import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/extensions/custom_extensions.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/set_password_riverpod.dart';

class SetPasswordPage extends ConsumerStatefulWidget {
  const SetPasswordPage({super.key});

  @override
  ConsumerState<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends ConsumerState<SetPasswordPage> {
  final GlobalKey<FormState> forgotPasswordKey = GlobalKey<FormState>();
  final TextEditingController passwordController1 = TextEditingController();
  final TextEditingController passwordController2 = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) async {
          if (didPop) {
            return;
          }
        },
        child: SingleChildScrollView(
          child: Container(
            height: screenHeight,
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: forgotPasswordKey,
              child: Consumer(
                builder: (context, ref, _) {
                  final state = ref.watch(setPasswordProvider);
                  final notifier = ref.read(setPasswordProvider.notifier);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: screenHeight! * 0.15),
                      const Text(
                        'Set new password?',
                        style: TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.w600,
                          color: ColorsConst.black,
                        ),
                      ),
                      const SizedBox(height: 45.0),
                      CustomTextField(
                        controller: passwordController1,
                        label: 'Password',
                        validator: (val) {
                          if (val == null) {
                            return 'Please enter Mobile Number';
                          }
                          if (val.isValidMobileNum()) {
                            return null;
                          }
                          return 'Please enter valid Email or Mobile Number';
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomTextField(
                        controller: passwordController2,
                        label: 'Confirm Password',
                        validator: (val) {
                          if (val == null) {
                            return 'Please enter Mobile Number';
                          }
                          if (val.isValidMobileNum()) {
                            return null;
                          }
                          return 'Please enter valid Email or Mobile Number';
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 22.0,
                              color: ColorsConst.iconGrey,
                            ),
                            const SizedBox(width: 8.0),
                            const Expanded(
                              child: Text(
                                'Must be at least 8 characters.',
                                style: TextStyle(color: ColorsConst.textGrey2),
                              ),
                            ),
                          ],
                        ),
                      ),
                      CustomButton(
                        disable: state.status == ApiStatus.loading,
                        name: 'Reset password',
                        onTap: () {},
                      ),
                      const SizedBox(height: 35.0),
                      TextButton.icon(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20.0,
                          color: ColorsConst.iconGrey,
                        ),
                        label: const Text(
                          "Back to log in",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: ColorsConst.textGrey2,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
