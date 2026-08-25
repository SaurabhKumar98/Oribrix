import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/core/widget/app_page_scaffold.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_state.dart';
import 'package:housizy/features/auth/presentation/cubit/login_ui_cubit.dart';
import 'package:housizy/features/auth/presentation/widgets/login/auth_tab.dart';
import 'package:housizy/features/auth/presentation/widgets/login/login_email_field.dart';
import 'package:housizy/features/auth/presentation/widgets/login/login_phone_field.dart';
import 'package:pinput/pinput.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginUiCubit(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final TextEditingController otpController = TextEditingController();

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      backgroundColor: context.appTheme.background,

      child: BlocConsumer<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppToast.error(context, state.errorMessage!);

            context.read<LoginBloc>().add(const LoginMessagesCleared());
          }

          if (state.successMessage != null) {
            AppToast.success(context, state.successMessage!);

            context.read<LoginBloc>().add(const LoginMessagesCleared());
          }

          if (state.isOtpSent) {}

          if (state.isAuthenticated) {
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
                      color: context.appTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: context.hp(0.8)),

                  Text(
                    'Sign in to your ORIBRIX account',

                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  SizedBox(height: context.hp(2.8)),

                  BlocBuilder<LoginUiCubit, LoginUiState>(
                    buildWhen: (previous, current) =>
                        previous.isPhoneSelected != current.isPhoneSelected,

                    builder: (context, uiState) {
                      return AuthTabSwitcher(
                        isPhoneSelected: uiState.isPhoneSelected,

                        onChanged: (value) {
                          context.read<LoginUiCubit>().toggleAuthMode(value);
                        },
                      );
                    },
                  ),

                  SizedBox(height: context.hp(3)),

                  BlocBuilder<LoginUiCubit, LoginUiState>(
                    buildWhen: (previous, current) =>
                        previous.isPhoneSelected != current.isPhoneSelected ||
                        previous.isOtpMode != current.isOtpMode,

                    builder: (context, uiState) {
                      return Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,

                            child: Text(
                              uiState.isPhoneSelected
                                  ? 'MOBILE NUMBER'
                                  : 'EMAIL ADDRESS',

                              style: TextStyle(
                                fontSize: context.sp(13),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: context.appTheme.textPrimary,
                              ),
                            ),
                          ),

                          SizedBox(height: context.hp(1.1)),

                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),

                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,

                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.05, 0),
                                    end: Offset.zero,
                                  ).animate(animation),

                                  child: child,
                                ),
                              );
                            },

                            child: uiState.isPhoneSelected
                                ? loginPhoneField(
                                    context,
                                    key: ValueKey("phone_${uiState.isOtpMode}"),
                                    showSendOtp: uiState.isOtpMode,
                                  )
                                : loginEmailField(
                                    context,
                                    key: ValueKey("email_${uiState.isOtpMode}"),
                                    showSendOtp: uiState.isOtpMode,
                                  ),
                          ),
                        ],
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2.2)),

                  BlocBuilder<LoginUiCubit, LoginUiState>(
                    buildWhen: (previous, current) =>
                        previous.isOtpMode != current.isOtpMode,

                    builder: (context, uiState) {
                      return Column(
                        children: [
                          if (!uiState.isOtpMode || state.isOtpSent) ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                uiState.isOtpMode ? 'ENTER OTP' : 'PASSWORD',
                                style: TextStyle(
                                  fontSize: context.sp(13),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: context.appTheme.textPrimary,
                                ),
                              ),
                            ),

                            SizedBox(height: context.hp(1.1)),
                          ],

                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),

                            switchInCurve: Curves.easeInOut,
                            switchOutCurve: Curves.easeInOut,

                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,

                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.08),
                                    end: Offset.zero,
                                  ).animate(animation),

                                  child: child,
                                ),
                              );
                            },

                            child: uiState.isOtpMode
                                ? (state.isOtpSent
                                      ? _buildOtpField(context)
                                      : const SizedBox())
                                : _buildPasswordField(context),
                          ),
                        ],
                      );
                    },
                  ),

                  SizedBox(height: context.hp(1.8)),

                  BlocBuilder<LoginUiCubit, LoginUiState>(
                    buildWhen: (previous, current) =>
                        previous.isOtpMode != current.isOtpMode,

                    builder: (context, uiState) {
                      if (uiState.isOtpMode) {
                        return const SizedBox();
                      }

                      return Align(
                        alignment: Alignment.centerRight,

                        child: GestureDetector(
                          onTap: () {
                            context.push(AppRoutes.forgotPassword);
                          },

                          child: Text(
                            'Forgot Password?',

                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.w600,
                              color: context.appTheme.primary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2)),

                  AppButton(
                    text: 'Sign In',

                    height: context.hp(6.6),

                    borderRadius: context.radius(40),

                    isLoading: state.isLoading,

                    onTap: () {
                      final uiState = context.read<LoginUiCubit>().state;

                      if (uiState.isOtpMode) {
                        if (state.isOtpSent) {
                          context.read<LoginBloc>().add(
                            const VerifyLoginOtpSubmitted(),
                          );
                        } else {
                          context.read<LoginBloc>().add(
                            const LoginWithOtpSubmitted(),
                          );
                        }
                      } else {
                        context.read<LoginBloc>().add(const LoginSubmitted());
                      }
                    },
                  ),

                  SizedBox(height: context.hp(2.8)),

                  BlocBuilder<LoginUiCubit, LoginUiState>(
                    buildWhen: (previous, current) =>
                        previous.isOtpMode != current.isOtpMode,

                    builder: (context, uiState) {
                      return GestureDetector(
                        onTap: () {
                          context.read<LoginUiCubit>().toggleOtpMode();

                          context.read<LoginBloc>().add(
                            const LoginMessagesCleared(),
                          );

                          otpController.clear();
                        },

                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(3.5),
                            vertical: context.hp(1),
                          ),

                          decoration: BoxDecoration(
                            color: context.appTheme.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                offset: const Offset(0, 4),
                                color: context.appTheme.primary.withValues(
                                  alpha: 0.2,
                                ),
                                blurRadius: 10,
                              ),
                            ],
                          ),

                          child: Text(
                            uiState.isOtpMode
                                ? 'Continue with Password'
                                : 'Continue with OTP',

                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.w700,
                              color: context.appTheme.primary,
                            ),
                          ),
                        ),
                      );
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
                            color: context.appTheme.primary,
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
    return BlocBuilder<LoginUiCubit, LoginUiState>(
      buildWhen: (previous, current) =>
          previous.obscurePassword != current.obscurePassword,

      builder: (context, uiState) {
        return Container(
          key: const ValueKey("password"),

          height: context.hp(6.6),

          padding: EdgeInsets.symmetric(horizontal: context.wp(5)),

          decoration: BoxDecoration(
            color: context.appTheme.white,

            borderRadius: BorderRadius.circular(context.radius(40)),

            border: Border.all(color: context.appTheme.border),
          ),

          child: Row(
            children: [
              Expanded(
                child: TextField(
                  obscureText: uiState.obscurePassword,
                  cursorColor: context.appTheme.primary,
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    hintStyle: TextStyle(color: context.appTheme.hintText),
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
                  context.read<LoginUiCubit>().togglePasswordVisibility();
                },

                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),

                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },

                  child: Icon(
                    uiState.obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,

                    key: ValueKey(uiState.obscurePassword),

                    size: context.sp(21),

                    color: const Color(0xFFA3A3A3),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOtpField(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: context.wp(12),
      height: context.wp(14),

      textStyle: TextStyle(
        fontSize: context.sp(20),
        fontWeight: FontWeight.w700,
        color: context.appTheme.textPrimary,
      ),

      decoration: BoxDecoration(
        color: context.appTheme.white,

        borderRadius: BorderRadius.circular(context.radius(18)),

        border: Border.all(color: context.appTheme.border),
      ),
    );

    return Container(
      key: const ValueKey("otp"),

      alignment: Alignment.centerLeft,

      child: Pinput(
        controller: otpController,

        length: 6,

        defaultPinTheme: defaultPinTheme,

        focusedPinTheme: defaultPinTheme.copyWith(
          decoration: BoxDecoration(
            color: context.appTheme.white,

            borderRadius: BorderRadius.circular(context.radius(18)),

            border: Border.all(color: context.appTheme.primary, width: 1.5),
          ),
        ),

        submittedPinTheme: defaultPinTheme,

        separatorBuilder: (index) => SizedBox(width: context.wp(2)),

        keyboardType: TextInputType.number,

        cursor: Container(
          width: 2,
          height: context.hp(2.5),
          color: context.appTheme.primary,
        ),

        onChanged: (value) {
          context.read<LoginBloc>().add(LoginOtpChanged(value));
        },
      ),
    );
  }
}
