import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/extensions/custom_extensions.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/forgot_password_riverpod.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final GlobalKey<FormState> forgotPasswordKey = GlobalKey<FormState>();
  final TextEditingController mobileNoController = TextEditingController();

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
                  final login = ref.watch(forgotPasswordProvider);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: screenHeight! * 0.15),
                      const Text(
                        'Forgot password?',
                        style: TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.w600,
                          color: ColorsConst.black,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      const Text(
                        'No worries, you can reset from here.',
                        style: TextStyle(
                          fontSize: 16.0,
                          color: ColorsConst.textGrey2,
                        ),
                      ),
                      const SizedBox(height: 45.0),
                      CustomTextField(
                        controller: mobileNoController,
                        label: 'Mobile number',
                        hint: "Enter your mobile number",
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
                      const SizedBox(height: 20.0),
                      CustomButton(
                        disable: login.status == ApiStatus.loading,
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
