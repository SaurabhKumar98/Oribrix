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
import 'package:housizy/features/auth/presentation/widgets/signup/signup_phone_field.dart';
import 'package:housizy/features/auth/presentation/widgets/signup/signup_textfield.dart';
import 'package:image_picker/image_picker.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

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
              if (!context.mounted) return;

              AppToast.success(context, message);
            });

            context.read<SignupBloc>().add(const SignupMessagesCleared());
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(5),
              vertical: context.hp(2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: context.hp(1)),

                _buildHeader(context),

                SizedBox(height: context.hp(3)),

                _buildMainCard(context, state),

                SizedBox(height: context.hp(2)),

                _buildReferralCard(context, state),

                SizedBox(height: context.hp(2)),

                _buildTerms(context, state),

                SizedBox(height: context.hp(2.5)),

                AppButton(
                  text: 'Send OTP & Create Account',
                  height: context.hp(6.5),
                  borderRadius: context.radius(40),
                  isLoading: state.isLoading,
                  onTap: () {
                    context.read<SignupBloc>().add(const SignupSubmitted());
                  },
                ),

                SizedBox(height: context.hp(2.5)),

                _buildLoginPrompt(context),

                SizedBox(height: context.hp(3)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: context.pop,
          child: Container(
            width: context.wp(11),
            height: context.wp(11),
            decoration: BoxDecoration(
              color: context.appTheme.white,
              shape: BoxShape.circle,
              border: Border.all(color: context.appTheme.border),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: context.sp(17),
              color: context.appTheme.black,
            ),
          ),
        ),

        SizedBox(width: context.wp(3)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create Account',
                style: TextStyle(
                  fontSize: context.sp(20),
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                  letterSpacing: -0.5,
                  color: context.appTheme.textPrimary,
                ),
              ),

              SizedBox(height: context.hp(0.5)),

              Text(
                'Create your account and start ordering\n'
                'construction materials with ease.',
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                  color: context.appTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMainCard(BuildContext context, SignupState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(5)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        border: Border.all(color: context.appTheme.border),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.black.withValues(alpha: 0.035),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: _buildProfilePicker(context, state)),

          SizedBox(height: context.hp(2.8)),

          _buildRequiredLabel(context, 'Full Name'),

          SizedBox(height: context.hp(1)),

          signUpTextField(
            context,
            hint: 'Enter your full name',
            errorText: state.fullNameError,
            onChanged: (value) {
              context.read<SignupBloc>().add(SignupFullNameChanged(value));
            },
          ),

          SizedBox(height: context.hp(2.2)),

          _buildRequiredLabel(context, 'Mobile Number'),

          SizedBox(height: context.hp(1)),

          signUpPhoneField(context, errorText: state.phoneError),

          SizedBox(height: context.hp(2.2)),

          _buildRequiredLabel(context, 'Email Address'),

          SizedBox(height: context.hp(1)),

          signUpTextField(
            context,
            hint: 'Enter your email address',
            keyboardType: TextInputType.emailAddress,
            errorText: state.emailError,
            onChanged: (value) {
              context.read<SignupBloc>().add(SignupEmailChanged(value));
            },
          ),

          SizedBox(height: context.hp(2.2)),

          _buildRequiredLabel(context, 'Pincode'),

          SizedBox(height: context.hp(1)),

          signUpTextField(
            context,
            isPincode: true,
            hint: 'Enter 6-digit pincode',
            keyboardType: TextInputType.number,
            errorText: state.pincodeError,
            onChanged: (value) {
              context.read<SignupBloc>().add(SignupPincodeChanged(value));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePicker(BuildContext context, SignupState state) {
    return GestureDetector(
      onTap: () async {
        final source = await showPicker(context);

        if (source == null) return;

        final picker = ImagePicker();

        final file = await picker.pickImage(source: source, imageQuality: 80);

        if (file == null || !context.mounted) return;

        context.read<SignupBloc>().add(
          SignupProfileImageChanged(File(file.path)),
        );
      },
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: context.wp(28),
                height: context.wp(28),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appTheme.background,
                  border: Border.all(
                    color: context.appTheme.border,
                    width: 1.5,
                  ),
                  image: state.profileImage != null
                      ? DecorationImage(
                          image: FileImage(state.profileImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: state.profileImage == null
                    ? Icon(
                        Icons.person_outline_rounded,
                        size: context.sp(42),
                        color: context.appTheme.primary,
                      )
                    : null,
              ),

              Positioned(
                right: -2,
                bottom: 2,
                child: Container(
                  width: context.wp(9),
                  height: context.wp(9),
                  decoration: BoxDecoration(
                    color: context.appTheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.appTheme.white, width: 3),
                  ),
                  child: Icon(
                    Icons.camera_alt_outlined,
                    color: context.appTheme.white,
                    size: context.sp(15),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: context.hp(1.2)),

          Text(
            state.profileImage == null
                ? 'Add Profile Photo'
                : 'Change Profile Photo',
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w600,
              color: context.appTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferralCard(BuildContext context, SignupState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(5)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            context,
            icon: Icons.card_giftcard_outlined,
            title: 'Referral Code',
            subtitle: 'Have a referral code? Add it here',
          ),

          SizedBox(height: context.hp(2)),

          signUpTextField(
            context,
            hint: 'Enter referral code',
            onChanged: (value) {
              context.read<SignupBloc>().add(SignupReferralCodeChanged(value));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: context.wp(11),
          height: context.wp(11),
          decoration: BoxDecoration(
            color: context.appTheme.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(context.radius(12)),
          ),
          child: Icon(
            icon,
            color: context.appTheme.primary,
            size: context.sp(20),
          ),
        ),

        SizedBox(width: context.wp(3.5)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.black,
                ),
              ),

              SizedBox(height: context.hp(0.3)),

              Text(
                subtitle,
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequiredLabel(BuildContext context, String title) {
    return RichText(
      text: TextSpan(
        text: title,
        style: TextStyle(
          fontSize: context.sp(11.5),
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: context.appTheme.textSecondary,
        ),
        children: [
          TextSpan(
            text: ' *',
            style: TextStyle(
              color: Colors.red.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerms(BuildContext context, SignupState state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            context.read<SignupBloc>().add(const SignupTermsToggled());
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: context.wp(5.5),
            height: context.wp(5.5),
            margin: EdgeInsets.only(top: context.hp(0.1)),
            decoration: BoxDecoration(
              color: state.acceptTerms
                  ? context.appTheme.primary
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(context.radius(7)),
              border: Border.all(
                color: state.acceptTerms
                    ? context.appTheme.primary
                    : context.appTheme.border,
                width: 1.5,
              ),
            ),
            child: state.acceptTerms
                ? Icon(
                    Icons.check_rounded,
                    size: context.sp(13),
                    color: context.appTheme.white,
                  )
                : null,
          ),
        ),

        SizedBox(width: context.wp(3)),

        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: context.sp(12.5),
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
              children: [
                const TextSpan(text: 'I agree to the '),

                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: GestureDetector(
                    onTap: () {
                      context.push(AppRoutes.termsAndConditions);
                    },
                    child: Text(
                      'Terms & Conditions',
                      style: TextStyle(
                        fontSize: context.sp(12.5),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.primary,
                      ),
                    ),
                  ),
                ),

                const TextSpan(text: ' and '),

                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: GestureDetector(
                    onTap: () {
                      context.push(AppRoutes.privacyPolicy);
                    },
                    child: Text(
                      'Privacy Policy',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: context.sp(12.5),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: TextStyle(
            fontSize: context.sp(13),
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
              fontSize: context.sp(14),
              fontWeight: FontWeight.bold,
              color: context.appTheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
