import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/navigator_key.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/core/widget/app_page_scaffold.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/auth/presentation/bloc/otp/otp_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/otp/otp_event.dart';
import 'package:housizy/features/auth/presentation/bloc/otp/otp_state.dart';
import 'package:housizy/features/auth/presentation/widgets/otp_box.dart';

class OtpScreen extends StatefulWidget {
  final String identifier;

  const OtpScreen({super.key, required this.identifier});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final node in _focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  void _onOtpChanged(BuildContext context, int index, String value) {
    if (value.isNotEmpty && index < _focusNodes.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    final otp = _controllers.map((e) => e.text).join();

    context.read<OtpBloc>().add(OtpChanged(otp));
  }

  void _clearOtpFields() {
    for (final controller in _controllers) {
      controller.clear();
    }

    _focusNodes.first.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OtpBloc(sl()),
      child: AppPageScaffold(
        backgroundColor: context.appTheme.background,

        child: BlocConsumer<OtpBloc, OtpState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              // ScaffoldMessenger.of(
              //   context,
              // ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));

              context.read<OtpBloc>().add(const OtpMessagesCleared());
            }

            if (state.successMessage != null) {
              // ScaffoldMessenger.of(
              //   context,
              // ).showSnackBar(SnackBar(content: Text(state.successMessage!)));

              context.read<OtpBloc>().add(const OtpMessagesCleared());
            }

            if (state.isVerified) {
              final message =
                  state.successMessage ?? 'OTP Verified SuccessFully';
              AppToast.success(context, message);

              context.go(AppRoutes.dashboard, extra: 0);

              WidgetsBinding.instance.addPostFrameCallback((_) {
                final currentContext = navigatorKey.currentContext;

                if (currentContext != null) {
                  AppToast.success(currentContext, message);
                }
              });

              context.read<OtpBloc>().add(const OtpMessagesCleared());
            }
          },
          builder: (context, state) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(6),
                  vertical: context.hp(2),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,

                  children: [
                    Align(
                      alignment: Alignment.centerLeft,

                      child: GestureDetector(
                        onTap: () {
                          context.pop();
                        },

                        child: Container(
                          width: context.wp(11),

                          height: context.wp(11),

                          decoration: BoxDecoration(
                            color: context.appTheme.white,

                            shape: BoxShape.circle,

                            border: Border.all(color: context.appTheme.border),
                          ),

                          child: Icon(
                            Icons.arrow_back_ios_new,

                            size: context.sp(18),

                            color: context.appTheme.black,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: context.hp(1)),

                    Text(
                      'Verify OTP',

                      style: TextStyle(
                        fontSize: context.sp(30),

                        fontWeight: FontWeight.w700,

                        color: context.appTheme.black,
                      ),
                    ),

                    SizedBox(height: context.hp(0.5)),

                    Text(
                      'Enter the 6-digit OTP sent to',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: context.sp(15),

                        fontWeight: FontWeight.w500,

                        color: context.appTheme.textSecondary,
                      ),
                    ),

                    SizedBox(height: context.hp(0.5)),

                    Text(
                      widget.identifier,

                      style: TextStyle(
                        fontSize: context.sp(16),

                        fontWeight: FontWeight.w700,

                        color: context.appTheme.black,
                      ),
                    ),

                    SizedBox(height: context.hp(3)),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: List.generate(6, (index) {
                        return OtpBox(
                          controller: _controllers[index],

                          focusNode: _focusNodes[index],

                          onChanged: (value) {
                            _onOtpChanged(context, index, value);
                          },
                        );
                      }),
                    ),

                    SizedBox(height: context.hp(3)),

                    AppButton(
                      text: 'Verify & Continue',

                      height: context.hp(6.5),

                      borderRadius: context.radius(40),

                      isLoading: state.isLoading,

                      onTap: () {
                        context.read<OtpBloc>().add(
                          OtpSubmitted(identifier: widget.identifier),
                        );
                      },
                    ),

                    SizedBox(height: context.hp(2.5)),

                    if (!state.canResendOtp)
                      RichText(
                        text: TextSpan(
                          text: 'Resend OTP in ',

                          style: TextStyle(
                            fontSize: context.sp(15),

                            fontWeight: FontWeight.w500,

                            color: context.appTheme.textSecondary,
                          ),

                          children: [
                            TextSpan(
                              text:
                                  '00:${state.secondsRemaining.toString().padLeft(2, '0')}',

                              style: TextStyle(
                                fontWeight: FontWeight.w700,

                                color: context.appTheme.black,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: () {
                          _clearOtpFields();

                          context.read<OtpBloc>().add(
                            OtpResendRequested(identifier: widget.identifier),
                          );
                        },

                        child: Text(
                          'Resend OTP',

                          style: TextStyle(
                            fontSize: context.sp(15),

                            fontWeight: FontWeight.w700,

                            color: context.appTheme.primary,
                          ),
                        ),
                      ),

                    SizedBox(height: context.hp(3)),

                    Text(
                      'By continuing you agree to Terms & Privacy',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: context.sp(13),

                        fontWeight: FontWeight.w500,

                        height: 1.5,

                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
