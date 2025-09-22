import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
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
                    crossAxisAlignment: CrossAxisAlignment.start, //
                    children: [
                      SizedBox(height: screenHeight! * 0.15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Forgot\nPassword?",
                                style: TextStyle(
                                  fontSize: 30.0,
                                  fontWeight: FontWeight.w600,
                                  color: ColorsConst.black,
                                ),
                              ),
                              const SizedBox(height: 12.0),
                              Text(
                                'A verification code\nhas been sent to\n${widget.mobileNo}.',
                                textAlign: TextAlign.start,
                                style: const TextStyle(
                                  fontSize: 20.0,
                                  color: ColorsConst.violet,
                                ),
                              ),
                              const SizedBox(height: 8.0),
                              Container(
                                height: 3,
                                width: 50,
                                color: ColorsConst.violet, // underline bar
                              ),
                            ],
                          ),

                          Image.asset(
                            AssetImages.otp,
                            height: 150,
                            width: 150,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                      const SizedBox(height: 50),
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment
                              .start, // 👈 this aligns to start
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(
                                left: 24.0,
                                top: 24.0,
                              ), // 👈 adjust values
                              child: Text(
                                "Enter OTP",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Center(
                              child: CustomOtpField(
                                controller: otpController,
                                onChanged: (value) {
                                  notifier.udateCanVerify(value.length == 4);
                                },
                              ),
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
                            const SizedBox(height: 8),
                            CustomButton(
                              name: "Back to login",
                              variant: ButtonVariant
                                  .outlined, // outlined style looks closer to your design
                              onTap: () => Head.offAll(AppPages.login),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 35.0,
                              ),
                              child: Center(
                                child: RichText(
                                  textAlign: TextAlign.center,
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
                                          color: ColorsConst.black,
                                          fontWeight: FontWeight.w600,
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
