import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/core/widget/app_page_scaffold.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_state.dart';
import 'package:housizy/features/auth/presentation/widgets/auth_tab.dart';
import 'package:housizy/features/auth/presentation/widgets/build_email_field.dart';
import 'package:housizy/features/auth/presentation/widgets/build_phone_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isPhoneSelected = true;
  bool obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      child: BlocConsumer<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));

            context.read<LoginBloc>().add(LoginMessagesCleared());
          }

          if (state.successMessage != null) {
            context.goNamed(AppRoutes.dashboardName, extra: 0);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(6),
                vertical: context.hp(2.5),
              ),
              child: Column(
                children: [
                  SizedBox(height: context.hp(2)),

                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.sp(30),
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: const Color(0xFF1D1D1D),
                    ),
                  ),

                  SizedBox(height: context.hp(0.8)),

                  Text(
                    'Sign in to your ORIBRIX account',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF767676),
                    ),
                  ),

                  SizedBox(height: context.hp(2.8)),

                  AuthTabSwitcher(
                    isPhoneSelected: isPhoneSelected,
                    onChanged: (value) {
                      setState(() {
                        isPhoneSelected = value;
                      });
                    },
                  ),

                  SizedBox(height: context.hp(3)),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      isPhoneSelected ? 'MOBILE NUMBER' : 'EMAIL ADDRESS',
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: const Color(0xFFA0A0A0),
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(1.1)),

                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeInOut,
                    switchOutCurve: Curves.easeInOut,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.03, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: isPhoneSelected
                        ? buildPhoneField(context)
                        : buildEmailField(context),
                  ),

                  SizedBox(height: context.hp(2.2)),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'PASSWORD',
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: const Color(0xFFA0A0A0),
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(1.1)),

                  _buildPasswordField(context),

                  SizedBox(height: context.hp(1.8)),

                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {},
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(2.8)),

                  AppButton(
                    text: 'Sign In',
                    height: context.hp(6.6),
                    borderRadius: context.radius(40),
                    isLoading: state.isLoading,
                    onTap: () {
                      context.read<LoginBloc>().add(LoginSubmitted());
                    },
                  ),

                  SizedBox(height: context.hp(2.8)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'New to ORIBRIX? ',
                        style: TextStyle(
                          fontSize: context.sp(15),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF8A8A8A),
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          context.pushNamed(AppRoutes.signupName);
                        },
                        child: Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    return Container(
      height: context.hp(6.6),
      padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(40)),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              obscureText: obscurePassword,
              cursorColor: AppColors.primary,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1D1D1D),
              ),
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w500,
                  color: AppColors.hintText,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (value) {
                context.read<LoginBloc>().add(LoginPasswordChanged(value));
              },
            ),
          ),

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                obscurePassword = !obscurePassword;
              });
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                key: ValueKey(obscurePassword),
                size: context.sp(21),
                color: const Color(0xFFA3A3A3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
