import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/core/widget/app_logo.dart';
import 'package:housizy/core/widget/app_page_scaffold.dart';
import 'package:housizy/core/widget/app_text_button.dart';
import 'package:housizy/core/widget/app_text_field.dart';
import 'package:housizy/features/auth/presentation/bloc/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isPhoneSelected = true;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: BlocConsumer<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));

            context.read<LoginBloc>().add(LoginMessagesCleared());
          }

          if (state.successMessage != null) {
            context.goNamed(AppRoutes.dashboardName);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                const Center(child: AppLogo(size: 85)),

                const SizedBox(height: 40),

                const Text(
                  'Sign In',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Welcome back to Housizy',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 32),

                Container(
                  height: 56,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F3F3),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _AuthTab(
                          title: 'Phone',
                          isSelected: _isPhoneSelected,
                          onTap: () {
                            setState(() {
                              _isPhoneSelected = true;
                            });
                          },
                        ),
                      ),

                      Expanded(
                        child: _AuthTab(
                          title: 'Email',
                          isSelected: !_isPhoneSelected,
                          onTap: () {
                            setState(() {
                              _isPhoneSelected = false;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                AppTextField(
                  hintText: _isPhoneSelected ? 'Phone Number' : 'Email Address',
                  keyboardType: _isPhoneSelected
                      ? TextInputType.phone
                      : TextInputType.emailAddress,
                  onChanged: (value) {
                    context.read<LoginBloc>().add(LoginPhoneChanged(value));
                  },
                ),

                const SizedBox(height: 18),

                AppTextField(
                  hintText: 'Password',
                  obscureText: true,
                  onChanged: (value) {
                    context.read<LoginBloc>().add(LoginPasswordChanged(value));
                  },
                ),

                const SizedBox(height: 14),

                Align(
                  alignment: Alignment.centerRight,
                  child: AppTextButton(
                    text: 'Forgot Password?',
                    onTap: () {
                      // TODO
                    },
                  ),
                ),

                const SizedBox(height: 24),

                AppButton(
                  text: 'Sign In',
                  isLoading: state.isLoading,
                  onTap: () {
                    context.read<LoginBloc>().add(LoginSubmitted());
                  },
                ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(color: AppColors.textSecondary),
                    ),

                    AppTextButton(
                      text: 'Create Account',
                      onTap: () {
                        context.goNamed(AppRoutes.signupName);
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AuthTab extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _AuthTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
