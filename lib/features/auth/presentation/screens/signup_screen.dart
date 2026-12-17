import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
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
    final base = Theme.of(context);

    return Theme(
      data: base.copyWith(
        textTheme: GoogleFonts.dmSansTextTheme(base.textTheme),
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: BlocConsumer<SignupBloc, SignupState>(
            listener: _onStateChanged,
            builder: (context, state) {
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        children: [
                          _buildHero(context),
                          Transform.translate(
                            offset: Offset(0, -context.hp(4)),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(5),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFormCard(context, state),
                                  SizedBox(height: context.hp(2.2)),
                                  _TermsRow(accepted: state.acceptTerms),
                                  SizedBox(height: context.hp(1)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildBottomBar(context, state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, SignupState state) {
    if (state.errorMessage != null) {
      AppToast.error(context, state.errorMessage!);
      context.read<SignupBloc>().add(const SignupMessagesCleared());
    }

    if (state.successMessage != null) {
      final message = state.successMessage!;

      context.pushNamed<bool>(AppRoutes.otpName, extra: state.phone).then((
        verified,
      ) {
        if (verified != true || !context.mounted) return;
        if (context.canPop()) {
          context.pop(true);
        } else {
          context.go(AppRoutes.dashboard, extra: 0);
        }
      });

      Future.delayed(const Duration(milliseconds: 200), () {
        if (!context.mounted) return;
        AppToast.success(context, message);
      });

      context.read<SignupBloc>().add(const SignupMessagesCleared());
    }
  }

  // ───────────────────────── Hero ─────────────────────────

  Widget _buildHero(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.hardEdge,
      padding: EdgeInsets.fromLTRB(
        context.wp(6),
        MediaQuery.of(context).padding.top + context.hp(1.5),
        context.wp(6),
        context.hp(8),
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(context.radius(32)),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Positioned(
          //   right: -context.wp(10),
          //   top: context.hp(3),
          //   child: Icon(
          //     Icons.cement,
          //     size: context.wp(46),
          //     color: AppColors.primary.withValues(alpha: 0.12),
          //   ),
          // ),
          // Positioned(
          //   right: context.wp(22),
          //   top: -context.hp(1),
          //   child: Icon(
          //     Icons.construction_rounded,
          //     size: context.wp(18),
          //     color: AppColors.primary.withValues(alpha: 0.10),
          //   ),
          // ),
         
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                button: true,
                label: 'Go back',
                child: InkWell(
                  onTap: context.pop,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: context.wp(11),
                    height: context.wp(11),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.white,
                    ),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: context.sp(20),
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.hp(2.8)),
              Text(
                'Create your\naccount',
                style: TextStyle(
                  fontSize: context.sp(30),
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: context.hp(1.2)),
              Text(
                'Order construction materials in a few taps.',
                style: TextStyle(
                  fontSize: context.sp(13.5),
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Form card ─────────────────────────

  Widget _buildFormCard(BuildContext context, SignupState state) {
    final gap = SizedBox(height: context.hp(2));

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(5)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(context.radius(26)),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: _buildPhotoUploader(context, state)),
          SizedBox(height: context.hp(3)),
          signUpTextField(
            context,
            label: 'Full name',
            isRequired: true,
            icon: Icons.person_outline_rounded,
            hint: 'Enter your full name',
            textCapitalization: TextCapitalization.words,
            errorText: state.fullNameError,
            onChanged: (v) =>
                context.read<SignupBloc>().add(SignupFullNameChanged(v)),
          ),
          gap,
          signUpPhoneField(
            context,
            label: 'Mobile number',
            isRequired: true,
            errorText: state.phoneError,
          ),
          gap,
          signUpTextField(
            context,
            label: 'Email address',
            isRequired: true,
            icon: Icons.mail_outline_rounded,
            hint: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            errorText: state.emailError,
            onChanged: (v) =>
                context.read<SignupBloc>().add(SignupEmailChanged(v)),
          ),
          gap,
          signUpTextField(
            context,
            label: 'Pincode',
            isRequired: true,
            icon: Icons.location_on_outlined,
            hint: 'Enter 6-digit pincode',
            keyboardType: TextInputType.number,
            isPincode: true,
            errorText: state.pincodeError,
            onChanged: (v) =>
                context.read<SignupBloc>().add(SignupPincodeChanged(v)),
          ),
          SizedBox(height: context.hp(1.6)),
          const Divider(height: 1, color: AppColors.divider),
          const _ReferralSection(),
        ],
      ),
    );
  }

  // ───────────────────────── Photo uploader ─────────────────────────

  Widget _buildPhotoUploader(BuildContext context, SignupState state) {
    final size = context.wp(28);
    final hasImage = state.profileImage != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pickImage(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Stack(
              children: [
                // Outer ring
                Container(
                  width: size,
                  height: size,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: hasImage ? 1 : 0.4),
                      width: 2,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryContainer,
                      image: hasImage
                          ? DecorationImage(
                              image: FileImage(state.profileImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: hasImage
                        ? null
                        : Icon(
                            Icons.add_a_photo_outlined,
                            size: size * 0.34,
                            color: AppColors.primary,
                          ),
                  ),
                ),
                // Edit badge
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: size * 0.3,
                    height: size * 0.3,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 3),
                    ),
                    child: Icon(
                      hasImage ? Icons.edit_rounded : Icons.add_rounded,
                      size: size * 0.17,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.hp(1.2)),
          Text(
            hasImage ? 'Change photo' : 'Upload profile photo',
            style: TextStyle(
              fontSize: context.sp(13.5),
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: context.hp(0.2)),
          Text(
            'Optional',
            style: TextStyle(
              fontSize: context.sp(11.5),
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _PhotoSourceSheet(),
    );
    if (source == null || !context.mounted) return;

    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (file == null || !context.mounted) return;

    context.read<SignupBloc>().add(SignupProfileImageChanged(File(file.path)));
  }

  // ───────────────────────── Bottom bar ─────────────────────────

  Widget _buildBottomBar(BuildContext context, SignupState state) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        context.wp(5),
        context.hp(1.5),
        context.wp(5),
        context.hp(1),
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radius(24)),
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PrimaryButton(
              text: 'Create account',
              isLoading: state.isLoading,
              onTap: () =>
                  context.read<SignupBloc>().add(const SignupSubmitted()),
            ),
            SizedBox(height: context.hp(1.2)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: () => context.goNamed(AppRoutes.loginName),
                  child: Text(
                    'Sign in',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w800,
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
  }
}

// ───────────────────────── Photo source bottom sheet ─────────────────────────

class _PhotoSourceSheet extends StatelessWidget {
  const _PhotoSourceSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radius(28)),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        context.wp(5),
        context.hp(1.4),
        context.wp(5),
        context.hp(2),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: context.wp(11),
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            SizedBox(height: context.hp(2.2)),
            Text(
              'Profile photo',
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.5)),
            Text(
              'Choose how you want to add your photo.',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: context.hp(2.4)),
            Row(
              children: [
                Expanded(
                  child: _SourceTile(
                    icon: Icons.photo_camera_rounded,
                    label: 'Camera',
                    onTap: () => Navigator.pop(context, ImageSource.camera),
                  ),
                ),
                SizedBox(width: context.wp(3.5)),
                Expanded(
                  child: _SourceTile(
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.hp(1)),
          ],
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.radius(20));

    return Material(
      color: AppColors.primaryContainer,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: context.hp(2.6)),
          child: Column(
            children: [
              Container(
                width: context.wp(14),
                height: context.wp(14),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: context.sp(26), color: AppColors.primary),
              ),
              SizedBox(height: context.hp(1.2)),
              Text(
                label,
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Small widgets ─────────────────────────

class _PrimaryButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.text,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.radius(16));

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: AppColors.primary,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: isLoading ? null : onTap,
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
                  : Text(
                      text,
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: AppColors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReferralSection extends StatefulWidget {
  const _ReferralSection();

  @override
  State<_ReferralSection> createState() => _ReferralSectionState();
}

class _ReferralSectionState extends State<_ReferralSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: EdgeInsets.only(top: context.hp(1.6)),
            child: Row(
              children: [
                Icon(
                  Icons.card_giftcard_rounded,
                  size: context.sp(19),
                  color: AppColors.primary,
                ),
                SizedBox(width: context.wp(2.5)),
                Expanded(
                  child: Text(
                    'Have a referral code?',
                    style: TextStyle(
                      fontSize: context.sp(13.5),
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Padding(
                  padding: EdgeInsets.only(top: context.hp(1.4)),
                  child: signUpTextField(
                    context,
                    hint: 'Enter referral code',
                    icon: Icons.confirmation_number_outlined,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.characters,
                    onChanged: (v) => context
                        .read<SignupBloc>()
                        .add(SignupReferralCodeChanged(v)),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _TermsRow extends StatefulWidget {
  final bool accepted;

  const _TermsRow({required this.accepted});

  @override
  State<_TermsRow> createState() => _TermsRowState();
}

class _TermsRowState extends State<_TermsRow> {
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.termsAndConditions);
    _privacyTap = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.privacyPolicy);
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: context.sp(12.5),
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    );
    final link = base.copyWith(
      fontWeight: FontWeight.w800,
      color: AppColors.primary,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          checked: widget.accepted,
          label: 'Accept terms and privacy policy',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () =>
                context.read<SignupBloc>().add(const SignupTermsToggled()),
            child: Padding(
              padding: EdgeInsets.only(
                right: context.wp(3),
                bottom: context.hp(0.5),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: context.wp(5.8),
                height: context.wp(5.8),
                decoration: BoxDecoration(
                  color: widget.accepted ? AppColors.primary : AppColors.white,
                  borderRadius: BorderRadius.circular(context.radius(7)),
                  border: Border.all(
                    color: widget.accepted
                        ? AppColors.primary
                        : AppColors.disabledText,
                    width: 1.6,
                  ),
                ),
                child: widget.accepted
                    ? Icon(Icons.check_rounded,
                        size: context.sp(15), color: AppColors.white)
                    : null,
              ),
            ),
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: base,
              children: [
                const TextSpan(text: 'I agree to the '),
                TextSpan(
                  text: 'Terms & Conditions',
                  style: link,
                  recognizer: _termsTap,
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: link,
                  recognizer: _privacyTap,
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
} 