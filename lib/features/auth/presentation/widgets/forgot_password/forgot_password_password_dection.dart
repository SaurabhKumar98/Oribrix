import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_event.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_state.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_button.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_decorartion.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_label.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_verification_section.dart';

class ForgotPasswordPasswordSection extends StatefulWidget {
  final ForgotPasswordState state;

  const ForgotPasswordPasswordSection({super.key, required this.state});

  @override
  State<ForgotPasswordPasswordSection> createState() =>
      _ForgotPasswordPasswordSectionState();
}

class _ForgotPasswordPasswordSectionState
    extends State<ForgotPasswordPasswordSection> {
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        forgotPasswordVerifiedSection(context),

        SizedBox(height: context.hp(2)),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(context.wp(4)),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(16)),
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 4),
                color: context.appTheme.border.withValues(alpha: 0.5),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create New Password',
                style: TextStyle(
                  fontSize: context.sp(20),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.primary,
                ),
              ),

              SizedBox(height: context.hp(0.25)),

              Text(
                'Set a strong password',
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.textSecondary,
                ),
              ),

              SizedBox(height: context.hp(0.5)),

              Divider(color: context.appTheme.border),

              SizedBox(height: context.hp(0.5)),

              forgotPasswordLabel(context, 'New Password'),

              SizedBox(height: context.hp(0.5)),

              TextField(
                obscureText: !_isNewPasswordVisible,
                textInputAction: TextInputAction.next,
                onChanged: (value) {
                  context.read<ForgotPasswordBloc>().add(
                    ForgotPasswordNewPasswordChanged(value),
                  );
                },
                decoration:
                    forgotPasswordDecoration(
                      context,
                      hint: 'Enter new password',
                      errorText: state.newPasswordError,
                    ).copyWith(
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isNewPasswordVisible = !_isNewPasswordVisible;
                          });
                        },
                        icon: Icon(
                          _isNewPasswordVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: context.appTheme.textSecondary,
                        ),
                      ),
                    ),
              ),

              SizedBox(height: context.hp(1.5)),

              forgotPasswordLabel(context, 'Confirm Password'),

              SizedBox(height: context.hp(0.5)),

              TextField(
                obscureText: !_isConfirmPasswordVisible,
                textInputAction: TextInputAction.done,
                onChanged: (value) {
                  context.read<ForgotPasswordBloc>().add(
                    ForgotPasswordConfirmPasswordChanged(value),
                  );
                },
                decoration:
                    forgotPasswordDecoration(
                      context,
                      hint: 'Confirm new password',
                      errorText: state.confirmPasswordError,
                    ).copyWith(
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isConfirmPasswordVisible =
                                !_isConfirmPasswordVisible;
                          });
                        },
                        icon: Icon(
                          _isConfirmPasswordVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: context.appTheme.textSecondary,
                        ),
                      ),
                    ),
              ),
            ],
          ),
        ),

        SizedBox(height: context.hp(2)),

        forgotPasswordButton(
          context,
          text: 'Update Password',
          loading: state.loading,
          onPressed: () {
            context.read<ForgotPasswordBloc>().add(
              const ForgotPasswordUpdatePasswordPressed(),
            );
          },
        ),
      ],
    );
  }
}
