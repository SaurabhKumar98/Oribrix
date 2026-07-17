import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_image_picker.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/core/widget/app_page_scaffold.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_event.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_state.dart';
import 'package:image_picker/image_picker.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool obscurePassword = true;
  File? profileImage;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      backgroundColor: context.appTheme.background,
      child: BlocConsumer<SignupBloc, SignupState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppToast.error(context, state.errorMessage ?? "Signup Failed");

            context.read<SignupBloc>().add(const SignupMessagesCleared());
          }

          if (state.successMessage != null) {
            final message = state.successMessage ?? '';

            context.pushNamed(AppRoutes.otpName, extra: state.phone);

            Future.delayed(const Duration(milliseconds: 200), () {
              AppToast.success(context, message);
            });

            context.read<SignupBloc>().add(const SignupMessagesCleared());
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
                crossAxisAlignment: CrossAxisAlignment.start,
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

                  SizedBox(height: context.hp(2)),

                  Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: context.sp(30),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.black,
                    ),
                  ),

                  SizedBox(height: context.hp(0.5)),

                  Text(
                    'Order construction materials online',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  Center(
                    child: GestureDetector(
                      onTap: () async {
                        final source = await showPicker(context);

                        if (source == null) return;

                        final picker = ImagePicker();

                        final file = await picker.pickImage(
                          source: source,
                          imageQuality: 80,
                        );

                        if (file != null && context.mounted) {
                          context.read<SignupBloc>().add(
                            SignupProfileImageChanged(File(file.path)),
                          );
                        }
                      },
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: context.wp(14),
                            backgroundColor: context.appTheme.white,
                            backgroundImage: state.profileImage != null
                                ? FileImage(state.profileImage!)
                                : null,
                            child: state.profileImage == null
                                ? Icon(
                                    Icons.person,
                                    size: context.sp(40),
                                    color: context.appTheme.primary,
                                  )
                                : null,
                          ),

                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: context.appTheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  _title(context, 'FULL NAME'),

                  SizedBox(height: context.hp(1.2)),

                  _field(
                    context,
                    hint: 'Ramesh Kumar',
                    onChanged: (value) {
                      context.read<SignupBloc>().add(
                        SignupFullNameChanged(value),
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  _title(context, 'MOBILE NUMBER'),

                  SizedBox(height: context.hp(1.2)),

                  _phoneField(context),

                  SizedBox(height: context.hp(2.5)),

                  _title(context, 'EMAIL'),

                  SizedBox(height: context.hp(1.2)),

                  _field(
                    context,
                    hint: 'ramesh@acme.in',
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (value) {
                      context.read<SignupBloc>().add(SignupEmailChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  _title(context, 'PASSWORD'),

                  SizedBox(height: context.hp(1.2)),

                  _passwordField(context),

                  SizedBox(height: context.hp(2.5)),

                  _title(context, 'PINCODE (FOR SERVICEABILITY)'),

                  SizedBox(height: context.hp(1.2)),

                  _field(
                    context,
                    isPincode: true,
                    hint: '560066',
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      context.read<SignupBloc>().add(
                        SignupPincodeChanged(value),
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  _title(context, 'REFERRAL CODE (OPTIONAL)'),

                  SizedBox(height: context.hp(1.2)),

                  _field(
                    context,
                    hint: 'Enter referral code',
                    onChanged: (value) {
                      context.read<SignupBloc>().add(
                        SignupReferralCodeChanged(value),
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2)),

                  GestureDetector(
                    onTap: () {
                      context.read<SignupBloc>().add(
                        const SignupTermsToggled(),
                      );
                    },
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: context.wp(5),
                          height: context.wp(5),
                          decoration: BoxDecoration(
                            color: state.acceptTerms
                                ? context.appTheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              context.radius(4),
                            ),
                            border: Border.all(color: context.appTheme.primary),
                          ),
                          child: state.acceptTerms
                              ? Icon(
                                  Icons.check,
                                  size: context.sp(12),
                                  color: Colors.white,
                                )
                              : null,
                        ),

                        SizedBox(width: context.wp(3)),

                        Expanded(
                          child: Text(
                            'I agree to the Terms & Privacy Policy',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.w500,
                              color: context.appTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.hp(2)),

                  AppButton(
                    text: 'Send OTP & Create Account',
                    height: context.hp(6.6),
                    borderRadius: context.radius(40),
                    isLoading: state.isLoading,
                    onTap: () {
                      context.read<SignupBloc>().add(const SignupSubmitted());
                    },
                  ),

                  SizedBox(height: context.hp(2)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(
                          fontSize: context.sp(15),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.textSecondary,
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          context.goNamed(AppRoutes.loginName);
                        },
                        child: Text(
                          'Sign in',
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.w700,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(3)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _title(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: context.sp(13),
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
        color: context.appTheme.black,
      ),
    );
  }

  Widget _field(
    BuildContext context, {
    bool isPincode = false,
    required String hint,
    required Function(String value) onChanged,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: context.hp(6.6),
      padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(40)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Center(
        child: TextField(
          maxLength: isPincode ? 6 : null,
          keyboardType: isPincode ? TextInputType.number : keyboardType,
          cursorColor: context.appTheme.primary,
          style: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            counterText: "",
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w500,
              color: context.appTheme.hintText,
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
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _phoneField(BuildContext context) {
    return Container(
      height: context.hp(6.6),
      padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(40)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Row(
        children: [
          Text(
            '+91',
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w600,
              color: context.appTheme.textSecondary,
            ),
          ),

          SizedBox(width: context.wp(3)),

          Container(
            width: 1,
            height: context.hp(2.4),
            color: context.appTheme.textSecondary,
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: TextField(
              maxLength: 10,
              keyboardType: TextInputType.phone,
              cursorColor: context.appTheme.primary,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                counterText: "",
                hintText: '98765 43210',
                hintStyle: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.hintText,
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
                context.read<SignupBloc>().add(SignupPhoneChanged(value));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordField(BuildContext context) {
    return Container(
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
              obscureText: obscurePassword,
              cursorColor: context.appTheme.primary,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: '••••••••',
                hintStyle: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: context.appTheme.hintText,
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
                context.read<SignupBloc>().add(SignupPasswordChanged(value));
              },
            ),
          ),

          GestureDetector(
            onTap: () {
              setState(() {
                obscurePassword = !obscurePassword;
              });
            },
            child: Icon(
              obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: context.sp(21),
              color: context.appTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
