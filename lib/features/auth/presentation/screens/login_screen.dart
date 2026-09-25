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

  void _sendOtp(BuildContext context, LoginState state) {
    FocusScope.of(context).unfocus();

    if (!state.canRequestOtp) {
      return;
    }

    context.read<LoginBloc>().add(const LoginWithOtpSubmitted());

    context.read<LoginUiCubit>().startResendTimer();
  }

  void _resendOtp(BuildContext context, LoginState state) {
    FocusScope.of(context).unfocus();

    final uiState = context.read<LoginUiCubit>().state;

    if (state.isLoading || !state.isValidIdentifier || !uiState.canResend) {
      return;
    }

    otpController.clear();

    context.read<LoginBloc>().add(const LoginOtpChanged(''));

    context.read<LoginBloc>().add(const LoginWithOtpSubmitted());

    context.read<LoginUiCubit>().startResendTimer();
  }

  void _signIn(BuildContext context, LoginState state) {
    FocusScope.of(context).unfocus();

    if (!state.canVerifyOtp) {
      return;
    }

    context.read<LoginBloc>().add(const VerifyLoginOtpSubmitted());
  }

  void _changeAuthMode(BuildContext context, bool isPhoneSelected) {
    otpController.clear();

    context.read<LoginUiCubit>().toggleAuthMode(isPhoneSelected);

    context.read<LoginBloc>().add(
      LoginAuthModeChanged(isPhone: isPhoneSelected),
    );
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      backgroundColor: context.appTheme.background,
      child: SafeArea(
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

            if (state.isAuthenticated) {
              context.goNamed(AppRoutes.dashboardName, extra: 0);
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(6),
                vertical: context.hp(2.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: context.hp(1)),

                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.sp(25),
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                      letterSpacing: -0.5,
                      color: context.appTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: context.hp(0.9)),

                  Text(
                    'Sign in to your ORIBRIX account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  BlocBuilder<LoginUiCubit, LoginUiState>(
                    buildWhen: (previous, current) =>
                        previous.isPhoneSelected != current.isPhoneSelected,
                    builder: (context, uiState) {
                      return AuthTabSwitcher(
                        isPhoneSelected: uiState.isPhoneSelected,
                        onChanged: (value) {
                          _changeAuthMode(context, value);
                        },
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2.2)),

                  Container(
                    padding: EdgeInsets.all(context.wp(4.5)),
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(24)),
                      border: Border.all(color: context.appTheme.border),
                      boxShadow: [
                        BoxShadow(
                          color: context.appTheme.black.withValues(
                            alpha: 0.035,
                          ),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BlocBuilder<LoginUiCubit, LoginUiState>(
                          buildWhen: (previous, current) =>
                              previous.isPhoneSelected !=
                              current.isPhoneSelected,
                          builder: (context, uiState) {
                            final isPhone = uiState.isPhoneSelected;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isPhone ? 'Mobile Number' : 'Email Address',
                                  style: TextStyle(
                                    fontSize: context.sp(13),
                                    fontWeight: FontWeight.w600,
                                    color: context.appTheme.textSecondary,
                                  ),
                                ),

                                SizedBox(height: context.hp(0.9)),

                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: isPhone
                                      ? loginPhoneField(
                                          context,
                                          key: const ValueKey('phone_field'),
                                        )
                                      : loginEmailField(
                                          context,
                                          key: const ValueKey('email_field'),
                                        ),
                                ),

                                if (state.identifierError != null) ...[
                                  SizedBox(height: context.hp(0.7)),
                                  Text(
                                    state.identifierError!,
                                    style: TextStyle(
                                      fontSize: context.sp(12),
                                      fontWeight: FontWeight.w500,
                                      color: Colors.red.shade600,
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),

                        if (state.isOtpSent) ...[
                          SizedBox(height: context.hp(2.2)),

                          Divider(height: 1, color: context.appTheme.border),

                          SizedBox(height: context.hp(2.2)),

                          Text(
                            'Enter OTP',
                            style: TextStyle(
                              fontSize: context.sp(13),
                              fontWeight: FontWeight.w600,
                              color: context.appTheme.textPrimary,
                            ),
                          ),

                          SizedBox(height: context.hp(0.9)),

                          _buildOtpField(context),

                          SizedBox(height: context.hp(1.1)),

                          BlocBuilder<LoginUiCubit, LoginUiState>(
                            builder: (context, uiState) {
                              final seconds = uiState.resendSeconds;

                              return Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: seconds == 0 && !state.isLoading
                                      ? () => _resendOtp(context, state)
                                      : null,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: context.hp(0.6),
                                      horizontal: context.wp(1),
                                    ),
                                    child: Text(
                                      seconds > 0
                                          ? 'Resend OTP in ${seconds}s'
                                          : 'Resend OTP',
                                      style: TextStyle(
                                        fontSize: context.sp(13),
                                        fontWeight: FontWeight.w600,
                                        color: seconds > 0 || state.isLoading
                                            ? context.appTheme.textSecondary
                                            : context.appTheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: context.hp(1.8)),

                  if (!state.isOtpSent)
                    AppButton(
                      text: 'Send OTP',
                      height: context.hp(6.4),
                      borderRadius: context.radius(40),
                      isLoading: state.isLoading,
                      onTap: state.canRequestOtp
                          ? () => _sendOtp(context, state)
                          : null,
                    ),

                  if (state.isOtpSent)
                    AppButton(
                      text: 'Sign In',
                      height: context.hp(6.4),
                      borderRadius: context.radius(40),
                      isLoading: state.isLoading,
                      onTap: state.canVerifyOtp
                          ? () => _signIn(context, state)
                          : null,
                    ),

                  SizedBox(height: context.hp(2.8)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'New to ORIBRIX? ',
                        style: TextStyle(
                          fontSize: context.sp(13),
                          fontWeight: FontWeight.w400,
                          color: context.appTheme.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          context.pushNamed(AppRoutes.signupName);
                        },
                        child: Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: context.sp(13),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(2)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOtpField(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: context.wp(11.5),
      height: context.wp(13),
      textStyle: TextStyle(
        fontSize: context.sp(19),
        fontWeight: FontWeight.w600,
        color: context.appTheme.textPrimary,
      ),
      decoration: BoxDecoration(
        color: context.appTheme.background,
        borderRadius: BorderRadius.circular(context.radius(15)),
        border: Border.all(color: context.appTheme.border),
      ),
    );

    return Pinput(
      controller: otpController,
      length: 6,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: defaultPinTheme.copyWith(
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(15)),
          border: Border.all(color: context.appTheme.primary, width: 1.5),
        ),
      ),
      submittedPinTheme: defaultPinTheme.copyWith(
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(15)),
          border: Border.all(color: context.appTheme.primary),
        ),
      ),
      separatorBuilder: (index) => SizedBox(width: context.wp(1.5)),
      keyboardType: TextInputType.number,
      cursor: Container(
        width: 2,
        height: context.hp(2.5),
        color: context.appTheme.primary,
      ),
      onChanged: (value) {
        context.read<LoginBloc>().add(LoginOtpChanged(value));
      },
    );
  }
}
