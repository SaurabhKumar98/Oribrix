import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/widget/app_logo.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_state.dart';
import 'package:housizy/features/auth/presentation/cubit/login_ui_cubit.dart';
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

  // ───────────── Logic (unchanged) ─────────────

  void _sendOtp(BuildContext context, LoginState state) {
    FocusScope.of(context).unfocus();

    if (!state.canRequestOtp) return;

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

    if (!state.canVerifyOtp) return;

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

  // ───────────── UI ─────────────

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final dark = Color.lerp(AppColors.primary, Colors.black, 0.4)!;

    return Theme(
      data: base.copyWith(
        textTheme: GoogleFonts.dmSansTextTheme(base.textTheme),
      ),
      child: PopScope(
        canPop: false,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),
          child: Scaffold(
            backgroundColor: dark,
            body: BlocConsumer<LoginBloc, LoginState>(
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
                  finishSignIn(context);
                }
              },
              builder: (context, state) {
                return Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primary, dark],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -context.wp(14),
                        top: -context.wp(10),
                        child: _circle(context.wp(58), 0.08),
                      ),
                      Positioned(
                        left: -context.wp(18),
                        top: context.hp(14),
                        child: _circle(context.wp(42), 0.05),
                      ),
                      Column(
                        children: [
                          SafeArea(
                            bottom: false,
                            child: AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                              alignment: Alignment.topCenter,
                              child: _buildHero(context, keyboardOpen),
                            ),
                          ),
                          Expanded(child: _buildSheet(context, state)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _circle(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white.withValues(alpha: alpha),
      ),
    );
  }

  // ───────────── Hero (centered, brand colour) ─────────────

  Widget _buildHero(BuildContext context, bool compact) {
    final logoSize = compact ? context.wp(12) : context.wp(18);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.wp(6),
        context.hp(compact ? 1 : 3),
        context.wp(6),
        context.hp(compact ? 2 : 4),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
                Container(
                  width: logoSize,
                  height: logoSize,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(context.radius(22)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.22),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: AppLogo(
                      size: compact ? context.wp(7.5) : context.wp(11),
                    ),
                  ),
                ),
                SizedBox(height: context.hp(compact ? 1 : 2.2)),
                Text(
                  'Welcome back',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(compact ? 22 : 28),
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    color: AppColors.white,
                  ),
                ),
                if (!compact) ...[
                  SizedBox(height: context.hp(0.9)),
                  Text(
                    'Everything your site needs, delivered fast.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w500,
                      color: AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
          ],
        ),
      ),
    );
  }

  // ───────────── Bottom sheet panel (form + actions live here) ─────────────

  Widget _buildSheet(BuildContext context, LoginState state) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radius(32)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            context.wp(6),
            context.hp(3),
            context.wp(6),
            context.hp(2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.isOtpSent ? 'Verify your account' : 'Sign in',
                style: TextStyle(
                  fontSize: context.sp(22),
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: context.hp(0.6)),
              Text(
                state.isOtpSent
                    ? 'Enter the 6-digit code we just sent you.'
                    : 'Use your mobile number or email to get a one-time password.',
                style: TextStyle(
                  fontSize: context.sp(12.5),
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: context.hp(2.6)),
              BlocBuilder<LoginUiCubit, LoginUiState>(
                buildWhen: (previous, current) =>
                    previous.isPhoneSelected != current.isPhoneSelected,
                builder: (context, uiState) {
                  return _ModeSwitcher(
                    isPhoneSelected: uiState.isPhoneSelected,
                    onChanged: (value) => _changeAuthMode(context, value),
                  );
                },
              ),
              SizedBox(height: context.hp(2.4)),
              _buildIdentifierSection(context, state),
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: state.isOtpSent
                    ? _buildOtpSection(context, state)
                    : const SizedBox(width: double.infinity),
              ),
              SizedBox(height: context.hp(3)),
              if (!state.isOtpSent)
                _PrimaryButton(
                  text: 'Send OTP',
                  icon: Icons.sms_outlined,
                  isLoading: state.isLoading,
                  onTap: state.canRequestOtp
                      ? () => _sendOtp(context, state)
                      : null,
                )
              else
                _PrimaryButton(
                  text: 'Verify & sign in',
                  icon: Icons.verified_user_outlined,
                  isLoading: state.isLoading,
                  onTap: state.canVerifyOtp
                      ? () => _signIn(context, state)
                      : null,
                ),
              SizedBox(height: context.hp(2.8)),
              _buildSignupPrompt(context),
              SizedBox(height: context.hp(1)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignupPrompt(BuildContext context) {
    final radius = BorderRadius.circular(context.radius(16));

    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.divider)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.wp(3)),
              child: Text(
                'New to ORIBRIX?',
                style: TextStyle(
                  fontSize: context.sp(12.5),
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.divider)),
          ],
        ),
        SizedBox(height: context.hp(1.8)),
        Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: const BorderSide(color: AppColors.primary, width: 1.4),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: () async {
              final created = await context.pushNamed<bool>(
                AppRoutes.signupName,
              );
              if (created == true && context.mounted) {
                if (context.canPop()) {
                  context.pop(true);
                } else {
                  context.go(AppRoutes.dashboard, extra: 0);
                }
              }
            },
            child: SizedBox(
              width: double.infinity,
              height: context.hp(6.2),
              child: Center(
                child: Text(
                  'Create a new account',
                  style: TextStyle(
                    fontSize: context.sp(14.5),
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: context.hp(0.6)),
        TextButton(
          onPressed: () {
            PendingCart.clear();
            if (context.canPop()) {
              context.pop(false);
              return;
            }
            context.go(AppRoutes.dashboard, extra: 0);
          },
          child: Text(
            'Continue as guest',
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdentifierSection(BuildContext context, LoginState state) {
    return BlocBuilder<LoginUiCubit, LoginUiState>(
      buildWhen: (previous, current) =>
          previous.isPhoneSelected != current.isPhoneSelected,
      builder: (context, uiState) {
        final isPhone = uiState.isPhoneSelected;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isPhone ? 'Mobile number' : 'Email address',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(1)),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: isPhone
                  ? loginPhoneField(context, key: const ValueKey('phone_field'))
                  : loginEmailField(
                      context,
                      key: const ValueKey('email_field'),
                    ),
            ),
            if (state.identifierError != null) ...[
              SizedBox(height: context.hp(1)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: context.sp(15),
                    color: AppColors.error,
                  ),
                  SizedBox(width: context.wp(1.5)),
                  Expanded(
                    child: Text(
                      state.identifierError!,
                      style: TextStyle(
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildOtpSection(BuildContext context, LoginState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: context.hp(2.4)),
        Text(
          'One-time password',
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        Center(child: _buildOtpField(context)),
        SizedBox(height: context.hp(1.8)),
        BlocBuilder<LoginUiCubit, LoginUiState>(
          builder: (context, uiState) {
            final seconds = uiState.resendSeconds;
            final canTap = seconds == 0 && !state.isLoading;

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Didn't get the code?",
                  style: TextStyle(
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: canTap ? () => _resendOtp(context, state) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(3),
                      vertical: context.hp(0.7),
                    ),
                    decoration: BoxDecoration(
                      color: canTap
                          ? AppColors.primaryContainer
                          : AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(context.radius(20)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          canTap ? Icons.refresh_rounded : Icons.timer_outlined,
                          size: context.sp(14),
                          color: canTap
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        SizedBox(width: context.wp(1.2)),
                        Text(
                          seconds > 0 ? 'Resend in ${seconds}s' : 'Resend OTP',
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w800,
                            color: canTap
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildOtpField(BuildContext context) {
    final radius = BorderRadius.circular(context.radius(14));

    final defaultPinTheme = PinTheme(
      width: context.wp(11.4),
      height: context.wp(13.5),
      textStyle: TextStyle(
        fontSize: context.sp(20),
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: radius,
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
    );

    return Pinput(
      controller: otpController,
      length: 6,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: defaultPinTheme.copyWith(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: radius,
          border: Border.all(color: AppColors.primary, width: 1.6),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
      submittedPinTheme: defaultPinTheme.copyWith(
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: radius,
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
        ),
      ),
      separatorBuilder: (index) => SizedBox(width: context.wp(1.6)),
      keyboardType: TextInputType.number,
      hapticFeedbackType: HapticFeedbackType.lightImpact,
      cursor: Container(
        width: 2,
        height: context.hp(2.5),
        color: AppColors.primary,
      ),
      onChanged: (value) {
        context.read<LoginBloc>().add(LoginOtpChanged(value));
      },
    );
  }
}

// ───────────── Small widgets ─────────────

class _ModeSwitcher extends StatelessWidget {
  final bool isPhoneSelected;
  final ValueChanged<bool> onChanged;

  const _ModeSwitcher({required this.isPhoneSelected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.hp(5.8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(context.radius(40)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            alignment: isPhoneSelected
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(context.radius(40)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _ModeItem(
                  icon: Icons.phone_iphone_rounded,
                  label: 'Mobile',
                  selected: isPhoneSelected,
                  onTap: () => onChanged(true),
                ),
              ),
              Expanded(
                child: _ModeItem(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  selected: !isPhoneSelected,
                  onTap: () => onChanged(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.white : AppColors.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: context.sp(17), color: color),
            SizedBox(width: context.wp(1.8)),
            Text(
              label,
              style: TextStyle(
                fontSize: context.sp(13.5),
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onTap;

  const _PrimaryButton({
    required this.text,
    required this.icon,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    final enabled = active && !isLoading;
    final radius = BorderRadius.circular(context.radius(16));
    final fg = active ? AppColors.white : AppColors.disabledText;

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ]
            : null,
      ),
      child: Material(
        color: active ? AppColors.primary : AppColors.surfaceSecondary,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: enabled
              ? () {
                  HapticFeedback.lightImpact();
                  onTap!();
                }
              : null,
          child: SizedBox(
            width: double.infinity,
            height: context.hp(6.8),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: context.sp(19), color: fg),
                        SizedBox(width: context.wp(2.2)),
                        Text(
                          text,
                          style: TextStyle(
                            fontSize: context.sp(15.5),
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                            color: fg,
                          ),
                        ),
                        SizedBox(width: context.wp(1.5)),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: context.sp(18),
                          color: fg,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
