import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/extensions/custom_extensions.dart';
import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/project_riverpod.dart';

class ProjectPage extends ConsumerStatefulWidget {
  const ProjectPage({super.key});

  @override
  ConsumerState<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends ConsumerState<ProjectPage> {
  final GlobalKey<FormState> loginKey = GlobalKey<FormState>();
  final TextEditingController credController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          height: screenHeight,
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: loginKey,
            child: Consumer(
              builder: (context, ref, _) {
                final state = ref.watch(projectProvider);
                final notifier = ref.read(projectProvider.notifier);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Welocme back',
                      style: TextStyle(
                        fontSize: 24.0,
                        fontWeight: FontWeight.w600,
                        color: ColorsConst.black,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    const Text(
                      'Welocme back! Please enter your details.',
                      style: TextStyle(
                        fontSize: 16.0,
                        color: ColorsConst.textGrey2,
                      ),
                    ),
                    const SizedBox(height: 45.0),
                    CustomTextField(
                      controller: credController,
                      label: 'Mobile number',
                      hint: "Enter your mobile number",
                      inputFormatter: [
                        LengthLimitingTextInputFormatter(10),
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      keyboardType: TextInputType.phone,
                      validator: (val) {
                        if (val == null) {
                          return 'Please enter Mobile Number';
                        }
                        if (!val.isValidMobileNum()) {
                          return 'Please enter valid mobile number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    CustomTextField(
                      controller: passwordController,
                      label: 'Password',
                      isPasswordField: true,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please enter password';
                        }
                        if (val.length < 8) {
                          return 'Please enter valid password';
                        }
                        return null;
                      },
                    ),
                    CustomButton(
                      disable: state.status == ApiStatus.loading,
                      name: 'Sign in',
                      onTap: () {
                        if (loginKey.currentState!.validate()) {
                          ref
                              .read(projectProvider.notifier)
                              .login(
                                cred: credController.text,
                                password: passwordController.text,
                              );
                        }
                        return;
                      },
                    ),
                    const SizedBox(height: 35.0),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(color: ColorsConst.textGrey2),
                        children: [
                          const TextSpan(text: 'Don\'t have an account? '),
                          TextSpan(
                            text: 'Sign up',
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Head.to(AppPages.signUp);
                              },
                            style: const TextStyle(
                              color: ColorsConst.primary,
                              fontWeight: FontWeight.w600,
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
    );
  }
}
