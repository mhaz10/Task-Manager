import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:task_manager/core/helper/app_router.dart';
import 'package:task_manager/core/utils/app_colors.dart';
import 'package:task_manager/core/utils/app_icons.dart';
import 'package:task_manager/core/utils/text_styles.dart';
import 'package:task_manager/core/widgets/custom_button.dart';
import 'package:task_manager/features/auth/cubit/login/login_cubit.dart';

import '../../../../core/helper/app_responsive.dart';
import '../../../../core/utils/app_toast.dart';
import '../../../../core/widgets/custom_text_form_field.dart';


class LoginViewBody extends StatefulWidget {
  const LoginViewBody({super.key});

  @override
  State<LoginViewBody> createState() => _LoginViewBodyState();
}

class _LoginViewBodyState extends State<LoginViewBody> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginFailureState) {
          AppToast.showErrorToast(state.error);
        } else if (state is LoginSuccessState) {
          AppToast.showSuccessToast('Success');
          GoRouter.of(context).pushReplacement(AppRouter.kHome);
        }
      },
      builder: (context, state) {
        final isLoading = state is LoginLoadingState;
        return Padding(
        padding: EdgeInsets.only(top: AppResponsive.height(context, value: 40),
            left: AppResponsive.width(context, value: 20),
            right: AppResponsive.width(context, value: 20)),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset(AppIcons.logo),
                SizedBox(height: AppResponsive.height(context, value: 20)),
                Text(
                  "Sign in to your \nAccount",
                  style: TextStyles.textStyle30,
                ),
                SizedBox(height: AppResponsive.height(context, value: 8)),
                Text(
                  "Enter your email and password to log in ",
                  style: TextStyles.textStyle14,
                ),
                SizedBox(height: AppResponsive.height(context, value: 40)),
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
                SizedBox(height: AppResponsive.height(context, value: 40)),
                CustomButton(
                  text: "Login",
                  color: AppColors.primary,
                  isLoading: isLoading,
                  onTap: isLoading
                      ? null
                      : () {
                          if (formKey.currentState!.validate()) {
                            LoginCubit.get(context).login(
                              email: emailController.text,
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
                      'Don\'t have an account?',
                      style: TextStyles.textStyle14,
                    ),
                    TextButton(
                      onPressed: () {
                        GoRouter.of(context).push(AppRouter.kRegister);
                      },
                      child: Text(
                        'Sign Up',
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