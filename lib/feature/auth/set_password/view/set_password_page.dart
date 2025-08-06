import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/set_password_riverpod.dart';

class SetPasswordPage extends ConsumerStatefulWidget {
  final String userId;
  const SetPasswordPage({required this.userId, super.key});

  @override
  ConsumerState<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends ConsumerState<SetPasswordPage> {
  final GlobalKey<FormState> _resetKey = GlobalKey<FormState>();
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
              key: _resetKey,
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
                        isPasswordField: true,
                        onChanged: (val) =>
                            notifier.updateIsCorrectPassword(val.length >= 8),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please enter new password';
                          }
                          if (val.length < 8) {
                            return 'Password must be at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomTextField(
                        controller: passwordController2,
                        label: 'Confirm Password',
                        isPasswordField: true,
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please enter new password';
                          }
                          if (val != passwordController1.text) {
                            return 'Password does not match';
                          }
                          return null;
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 22.0,
                              color: state.isCorrectPassword
                                  ? ColorsConst.coolGreen
                                  : ColorsConst.iconGrey,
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
                        onTap: () {
                          if (_resetKey.currentState?.validate() ?? false) {
                            notifier.resetPassword(
                              password: passwordController1.text,
                              userId: widget.userId,
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 35.0),
                      TextButton.icon(
                        onPressed: () => Head.offAll(AppPages.login),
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
