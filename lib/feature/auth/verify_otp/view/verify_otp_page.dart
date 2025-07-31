import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/verify_otp_riverpod.dart';

class VerifyOtpPage extends ConsumerStatefulWidget {
  const VerifyOtpPage({super.key});

  @override
  ConsumerState<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends ConsumerState<VerifyOtpPage> {
  final GlobalKey<FormState> forgotPasswordKey = GlobalKey<FormState>();
  final TextEditingController otpController = TextEditingController();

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
                  final state = ref.watch(verfiyOtpProvider);
                  final notifier = ref.read(verfiyOtpProvider.notifier);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: screenHeight! * 0.15),
                      const Text(
                        'Check your phone number',
                        style: TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.w600,
                          color: ColorsConst.black,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      const Text(
                        'A verification code has been sent to\n9632580741.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.0,
                          color: ColorsConst.textGrey2,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      CustomOtpField(controller: otpController),
                      const SizedBox(height: 20.0),
                      CustomButton(
                        disable: state.status == ApiStatus.loading,
                        name: 'Verify OTP',
                        onTap: () {},
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 35.0),
                        child: RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(
                                text: 'Didn\'t receive OTP? ',
                                style: TextStyle(color: ColorsConst.textGrey2),
                              ),
                              TextSpan(
                                text: 'Click to resend',
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {},
                                style: const TextStyle(
                                  color: ColorsConst.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
