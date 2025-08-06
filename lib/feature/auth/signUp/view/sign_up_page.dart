import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/sign_up_riverpod.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final GlobalKey<FormState> _signUpKey = GlobalKey<FormState>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController mobileNoController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          height: screenHeight,
          padding: const EdgeInsets.all(16.0),
          child: Consumer(
            builder: (context, ref, _) {
              final state = ref.watch(signUpProvider);
              final notifier = ref.read(signUpProvider.notifier);
              return Form(
                key: _signUpKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Create an account',
                      style: TextStyle(
                        fontSize: 24.0,
                        fontWeight: FontWeight.w600,
                        color: ColorsConst.black,
                      ),
                    ),
                    const SizedBox(height: 45.0),
                    CustomTextField(
                      controller: firstNameController,
                      label: 'First name',
                      hint: "Enter your first name",
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please enter first name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    CustomTextField(
                      controller: lastNameController,
                      label: 'Last name',
                      hint: "Enter your last name",
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please enter last name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    CustomTextField(
                      controller: mobileNoController,
                      label: 'Mobile number',
                      hint: "Enter your mobile number",
                      inputFormatter: [
                        LengthLimitingTextInputFormatter(10),
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      keyboardType: TextInputType.phone,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please enter Mobile Number';
                        }
                        if (!val.isValidMobileNum()) {
                          return 'Please enter valid Mobile Number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    CustomTextField(
                      controller: passwordController,
                      label: 'Password',
                      isPasswordField: true,
                      hint: "Create a password",
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please enter Password';
                        }
                        if (val.length < 8) {
                          return '';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 5.0),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Must be at least 8 characters.',
                        style: TextStyle(color: ColorsConst.textGrey2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 35.0),
                      child: CustomButton(
                        disable: state.status == ApiStatus.loading,
                        name: 'Get started',
                        onTap: () {
                          if (_signUpKey.currentState?.validate() ?? false) {
                            notifier.signUp(
                              firstName: firstNameController.text,
                              lastName: lastNameController.text,
                              mobileNumber: mobileNoController.text,
                              password: passwordController.text,
                            );
                          }
                        },
                      ),
                    ),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(color: ColorsConst.textGrey2),
                        children: [
                          const TextSpan(text: 'Already have an account? '),
                          TextSpan(
                            text: 'Log in',
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Head.offAll(AppPages.login);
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
