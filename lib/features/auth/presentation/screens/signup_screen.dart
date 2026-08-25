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
import 'package:housizy/features/auth/presentation/widgets/signup/signup_password_field.dart';
import 'package:housizy/features/auth/presentation/widgets/signup/signup_phone_field.dart';
import 'package:housizy/features/auth/presentation/widgets/signup/signup_textfield.dart';
import 'package:housizy/features/auth/presentation/widgets/signup/signup_title.dart';
import 'package:image_picker/image_picker.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  File? profileImage;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      backgroundColor: context.appTheme.background,
      child: BlocConsumer<SignupBloc, SignupState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppToast.error(context, state.errorMessage!);

            context.read<SignupBloc>().add(const SignupMessagesCleared());
          }

          if (state.successMessage != null) {
            final message = state.successMessage!;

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
                              child: Icon(
                                Icons.camera_alt,
                                color: context.appTheme.white,
                                size: context.radius(18),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  signUpTitle(context, 'FULL NAME'),

                  SizedBox(height: context.hp(1.2)),

                  signUpTextField(
                    context,
                    hint: 'Enter Name',
                    onChanged: (value) {
                      context.read<SignupBloc>().add(
                        SignupFullNameChanged(value),
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  signUpTitle(context, 'MOBILE NUMBER'),

                  SizedBox(height: context.hp(1.2)),

                  signUpPhoneField(context),

                  SizedBox(height: context.hp(2.5)),

                  signUpTitle(context, 'EMAIL'),

                  SizedBox(height: context.hp(1.2)),

                  signUpTextField(
                    context,
                    hint: 'Enter Email',
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (value) {
                      context.read<SignupBloc>().add(SignupEmailChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  signUpTitle(context, 'PASSWORD'),

                  SizedBox(height: context.hp(1.2)),

                  signUpPasswordField(context),

                  SizedBox(height: context.hp(2.5)),

                  signUpTitle(context, 'PINCODE (FOR SERVICEABILITY)'),

                  SizedBox(height: context.hp(1.2)),

                  signUpTextField(
                    context,
                    isPincode: true,
                    hint: 'Enter Pincode',
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      context.read<SignupBloc>().add(
                        SignupPincodeChanged(value),
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  signUpTitle(context, 'REFERRAL CODE (OPTIONAL)'),

                  SizedBox(height: context.hp(1.2)),

                  signUpTextField(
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
                                  color: context.appTheme.white,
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
}
