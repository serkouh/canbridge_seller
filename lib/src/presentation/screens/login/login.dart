import 'package:canbridge_seller/src/core/initilize.dart';
import 'package:canbridge_seller/src/presentation/screens/home/home.dart';
import 'package:canbridge_seller/src/presentation/screens/login/forgot_password.dart';
import 'package:flutter/foundation.dart';

import '/src/presentation/widgets/cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../controllers/user_controller.dart';
import '../../provider/screen_provider.dart';
import '../../widgets/overlay_loading.dart';
import '../../widgets/svg_icon.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';
import '../signup_flow/signup_flow.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  static const routeName = "/Login-Screen";
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController(
    text: kDebugMode ? 'serkouh.abderrahman@gmail.com' : '',
  );

  final TextEditingController passwordController = TextEditingController(
    text: kDebugMode ? 'Serkouh_2002' : '',
  );
  final UserController _userController = GetIt.I<UserController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorConstants().screenColor,
      body: OverlayLoadingWidget(
        child: CoverWidget(
          child: Column(
            children: [
              const Spacer(
                flex: 2,
              ),
              SizedBox(
                  width: MediaQuery.of(context).size.width * 0.5,
                  child: Image.asset("assets/images/logo.png")),
              const Spacer(
                flex: 1,
              ),
              Text(
                "We help you bridge your way in Canada",
                style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 16),
              ),
              const Spacer(
                flex: 2,
              ),
              Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextFieldWidget(
                      hintText: "Email",
                      controller: emailController,
                      isPassword: false,
                      validationFunction: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Email is required';
                        } else if (value.length < 8) {
                          return 'Email must have 8 characters';
                        } else if (!value.contains("@") ||
                            !value.contains(".com")) {
                          return 'Please enter correct email';
                        }
                        return null;
                      },
                      textInputType: TextInputType.emailAddress,
                      textFieldWidth: MediaQuery.of(context).size.width,
                      onValueChange: (value) {},
                      maxLines: 1,
                      borderCircular: 10,
                      icon: Icon(
                        Icons.email_outlined,
                        color: ColorConstants().primaryColor,
                      ),
                      showIcon: false,
                      isEnabled: true,
                      filledColor: ColorConstants().thirdColor,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFieldWidget(
                      hintText: "Password",
                      controller: passwordController,
                      isPassword: true,
                      validationFunction: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
                        } else if (value.length < 8) {
                          return 'Password must have 8 characters';
                        }
                        return null;
                      },
                      textInputType: TextInputType.text,
                      textFieldWidth: MediaQuery.of(context).size.width,
                      onValueChange: (value) {},
                      maxLines: 1,
                      borderCircular: 10,
                      icon: const Icon(Icons.password),
                      showIcon: false,
                      isEnabled: true,
                      filledColor: ColorConstants().thirdColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 15,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ForgotPasswordScreen()),
                      );
                    },
                    child: Text(
                      "Forgot password",
                      style: TextStyle(
                        color: ColorConstants().primaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),

              // const SizedBox(
              //   height: 30,
              // ),
              // Align(
              //   alignment: Alignment.centerRight,
              //   child: Text(
              //     "Forget your password",
              //     style: TextStyle(
              //         color: ColorConstants().primaryColor,
              //         fontWeight: FontWeight.w500,
              //         fontSize: responsiveFontSize13),
              //   ),
              // ),
              const SizedBox(
                height: 30,
              ),
              Consumer(builder: (context, ref, child) {
                return TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  function: () async {
                    FocusScope.of(context).unfocus();
                    final screenNotifier =
                        ref.watch(screenNotifierProvider.notifier);
                    screenNotifier.updateLoading(isLoading: true);
                    if (_formKey.currentState!.validate()) {
                      await _userController.handleLogin(
                          context: context,
                          email: emailController.text,
                          password: passwordController.text);
                    }

                    screenNotifier.updateLoading(isLoading: false);
                  },
                  text: 'Login',
                  fontSize: constants.responsiveFontSize20,
                  padding: constants.responsivePadding15,
                  hasShadow: true,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                );
              }),
              const SizedBox(
                height: 30,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      navigatorKey.currentState
                          ?.pushReplacementNamed(SignUpFlowScreen.routeName);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(0),
                      child: Text(
                        "You don’t have an account yet?",
                        style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 14),
                      ),
                    ),
                  ),
                  InkWell(
                      onTap: () {
                        navigatorKey.currentState
                            ?.pushReplacementNamed(SignUpFlowScreen.routeName);
                      },
                      child: Text(
                        " Click-here",
                        style: TextStyle(
                            color: ColorConstants().primaryColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 14),
                      )),
                ],
              ),
              const SizedBox(
                height: 30,
              ),
              Text(
                "Or continue with",
                style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: constants.responsiveFontSize14),
              ),
              const SizedBox(
                height: 20,
              ),
              Consumer(builder: (context, ref, _) {
                return ImageIconWidget(
                  onPressedFunction: () async {
                    final screenNotifier =
                        ref.watch(screenNotifierProvider.notifier);
                    screenNotifier.updateLoading(isLoading: true);
                    await _userController.handleGoogleSignIn();
                    screenNotifier.updateLoading(isLoading: false);
                  },
                  imagePath:
                      "assets/images/9baefbe8f8feffab0fe67682e140e1b1.png",
                  text: "Sign-In with Google",
                );
              }),
              const Spacer(
                flex: 2,
              ),
              const Spacer(
                flex: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
