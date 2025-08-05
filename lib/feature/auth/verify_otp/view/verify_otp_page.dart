import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/verify_otp_riverpod.dart';

class VerifyOtpPage extends ConsumerStatefulWidget {
  final String mobileNo;
  final String userID;
  const VerifyOtpPage({
    required this.mobileNo,
    required this.userID,
    super.key,
  });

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
                      Text(
                        'A verification code has been sent to\n${widget.mobileNo}.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16.0,
                          color: ColorsConst.textGrey2,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      CustomOtpField(
                        controller: otpController,
                        onChanged: (value) {
                          notifier.udateCanVerify(value.length == 4);
                          print("---OTP: ${otpController.text}");
                        },
                      ),
                      const SizedBox(height: 20.0),
                      CustomButton(
                        disable:
                            state.status == ApiStatus.loading ||
                            !state.canVerify,
                        name: 'Verify OTP',
                        onTap: () => notifier.goToResetPassword(
                          otp: otpController.text,
                          userId: widget.userID,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 35.0),
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: state.showTimer
                                    ? "Resend OTP in "
                                    : 'Didn\'t receive OTP? ',
                                style: const TextStyle(
                                  color: ColorsConst.textGrey2,
                                ),
                              ),
                              TextSpan(
                                text: state.showTimer
                                    ? "${state.seconds < 10 ? "0${state.seconds}" : state.seconds} sec"
                                    : 'Click to resend',
                                recognizer: TapGestureRecognizer()
                                  ..onTap = state.showTimer
                                      ? null
                                      : () {
                                          notifier.startTimer();
                                        },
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
