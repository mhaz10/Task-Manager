import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:task_manager/core/utils/app_colors.dart';
import 'package:task_manager/core/utils/app_icons.dart';
import 'package:task_manager/core/utils/text_styles.dart';
import 'package:task_manager/core/widgets/custom_button.dart';
import 'package:task_manager/features/auth/cubit/register/register_cubit.dart';

import '../../../../core/helper/app_responsive.dart';
import '../../../../core/helper/app_router.dart';
import '../../../../core/utils/app_toast.dart';
import '../../../../core/widgets/custom_text_form_field.dart';

class RegisterViewBody extends StatefulWidget {
  const RegisterViewBody({super.key});

  @override
  State<RegisterViewBody> createState() => _RegisterViewBodyState();
}

class _RegisterViewBodyState extends State<RegisterViewBody> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listener: (context, state) {
        if (state is RegisterFailureState) {
          AppToast.showErrorToast(state.error);
        } else if (state is RegisterSuccessState) {
          if (state.needsVerification) {
            // No session/access token yet — the project has email
            // confirmation enabled, so send the user to Login instead of
            // Home (Home would otherwise fail every API call since
            // CacheData.accessToken is still null at this point).
            AppToast.showSuccessToast('Account created! Please verify your email, then log in.');
            GoRouter.of(context).pushReplacement(AppRouter.kLogin);
          } else {
            AppToast.showSuccessToast('Success');
            GoRouter.of(context).pushReplacement(AppRouter.kHome);
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is RegisterLoadingState;
        return Padding(
          padding: EdgeInsets.only(
            top: AppResponsive.height(context, value: 40),
            left: AppResponsive.width(context, value: 20),
            right: AppResponsive.width(context, value: 20),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: AppResponsive.height(context, value: 50)),
                  Text(
                    "Register",
                    style: TextStyles.textStyle30,
                  ),
                  SizedBox(height: AppResponsive.height(context, value: 8)),
                  Text(
                    "Create an account to continue! ",
                    style: TextStyles.textStyle14,
                  ),
                  SizedBox(height: AppResponsive.height(context, value: 40)),
                  CustomTextFormField(
                    controller: usernameController,
                    hintText: "User Name",
                  ),
                  SizedBox(height: AppResponsive.height(context, value: 20)),
                  CustomTextFormField(
                    controller: emailController,
                    hintText: "Email",
                  ),
                  SizedBox(height: AppResponsive.height(context, value: 20)),
                  CustomTextFormField(
                    controller: passwordController,
                    hintText: "Password",
                    isPassword: true,
                  ),
                  SizedBox(height: AppResponsive.height(context, value: 20)),
                  CustomTextFormField(
                    controller: confirmPasswordController,
                    hintText: "Confirm Password",
                    isPassword: true,
                    passwordToMatch: passwordController,
                  ),
                  SizedBox(height: AppResponsive.height(context, value: 40)),
                  CustomButton(
                    text: "Sign Up",
                    color: AppColors.primary,
                    isLoading: isLoading,
                    onTap: isLoading
                        ? null
                        : () {
                            if (formKey.currentState!.validate()) {
                              RegisterCubit.get(context).register(
                                name: usernameController.text.trim(),
                                email: emailController.text.trim(),
                                password: passwordController.text,
                              );
                            }
                          },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already Have An Account',
                        style: TextStyles.textStyle14.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          GoRouter.of(context).pop();
                        },
                        child: Text(
                          'Login',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
