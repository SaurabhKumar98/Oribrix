import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_event.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_state.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/profile_image_picker_dialog.dart';

/// Opens the Edit Profile screen using the SAME ProfileBloc instance.
Future<void> openEditProfileScreen(
  BuildContext context, {
  required String name,
  required String email,
  required String mobile,
  required String photo,
}) {
  final profileBloc = context.read<ProfileBloc>();

  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: profileBloc,
        child: EditProfileScreen(
          name: name,
          email: email,
          mobile: mobile,
          photo: photo,
        ),
      ),
    ),
  );
}

class EditProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String mobile;
  final String photo;

  const EditProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.mobile,
    required this.photo,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  static final RegExp _emailRegex = RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$');

  @override
  void initState() {
    super.initState();
    // "Not Found" is the placeholder used when profile data is missing.
    final name = widget.name == 'Not found' ? '' : widget.name;
    final email = widget.email == 'Not Found' ? '' : widget.email;

    _nameController = TextEditingController(text: name);
    _emailController = TextEditingController(text: email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    context.read<ProfileBloc>().add(
      UpdateProfileDetails(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
      ),
    );
  }

  InputDecoration _decoration(
    BuildContext context, {
    required String hint,
    required IconData icon,
  }) {
    final theme = context.appTheme;

    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(16)),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: theme.textSecondary.withValues(alpha: 0.6),
        fontSize: context.sp(14),
      ),
      prefixIcon: Icon(icon, color: theme.primary, size: context.sp(20)),
      filled: true,
      fillColor: theme.white,
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.8),
      ),
      enabledBorder: border(theme.border),
      disabledBorder: border(theme.border),
      focusedBorder: border(theme.primary, width: 1.5),
      errorBorder: border(Colors.red.shade400),
      focusedErrorBorder: border(Colors.red.shade400, width: 1.5),
    );
  }

  Widget _label(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.only(left: context.wp(1), bottom: context.hp(0.8)),
      child: Text(
        text,
        style: TextStyle(
          fontSize: context.sp(11),
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: context.appTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _avatar(BuildContext context) {
    final theme = context.appTheme;
    final size = context.wp(28);

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(context.wp(0.9)),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [theme.primary, theme.primary.withValues(alpha: 0.35)],
              ),
            ),
            child: Container(
              padding: EdgeInsets.all(context.wp(0.8)),
              decoration: BoxDecoration(
                color: theme.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: SizedBox.expand(
                  child: widget.photo.isNotEmpty
                      ? AppCachedImage(imageUrl: widget.photo, fit: BoxFit.cover)
                      : Container(
                          color: theme.primary.withValues(alpha: 0.08),
                          child: Icon(
                            Icons.person_rounded,
                            size: context.sp(44),
                            color: theme.primary,
                          ),
                        ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () => showProfileImageDialog(context, widget.photo),
              child: Container(
                padding: EdgeInsets.all(context.wp(2)),
                decoration: BoxDecoration(
                  color: theme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.white, width: 2.5),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: theme.white,
                  size: context.sp(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) =>
          (previous.updateSuccess != current.updateSuccess &&
              current.updateSuccess) ||
          (previous.errorMessage != current.errorMessage &&
              current.errorMessage != null),
      listener: (context, state) {
        if (state.updateSuccess) {
          AppToast.success(context, 'Profile updated successfully');
          Navigator.of(context).pop();
          return;
        }

        if (state.errorMessage != null) {
          AppToast.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        final isUpdating = state.isUpdating;

        return Scaffold(
          backgroundColor: theme.background,
          appBar: AppBar(
            backgroundColor: theme.background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            leading: IconButton(
              onPressed: isUpdating ? null : () => Navigator.of(context).pop(),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: theme.textPrimary,
                size: context.sp(20),
              ),
            ),
            title: Text(
              'Edit Profile',
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
          ),
          body: SafeArea(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: context.hp(2)),
                      _avatar(context),
                      SizedBox(height: context.hp(3.5)),

                      _label(context, 'FULL NAME'),
                      TextFormField(
                        controller: _nameController,
                        enabled: !isUpdating,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: _decoration(
                          context,
                          hint: 'Enter your name',
                          icon: Icons.person_outline_rounded,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: context.hp(2.5)),

                      _label(context, 'EMAIL ADDRESS'),
                      TextFormField(
                        controller: _emailController,
                        enabled: !isUpdating,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: _decoration(
                          context,
                          hint: 'Enter your email',
                          icon: Icons.email_outlined,
                        ),
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          if (email.isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!_emailRegex.hasMatch(email)) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: context.hp(2.5)),

                      _label(context, 'MOBILE NUMBER'),
                      TextFormField(
                        initialValue: widget.mobile,
                        enabled: false,
                        style: TextStyle(color: theme.textSecondary),
                        decoration: _decoration(
                          context,
                          hint: 'Mobile number',
                          icon: Icons.phone_outlined,
                        ).copyWith(
                          fillColor: theme.border.withValues(alpha: 0.35),
                          suffixIcon: Icon(
                            Icons.lock_outline_rounded,
                            size: context.sp(18),
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          left: context.wp(1),
                          top: context.hp(0.8),
                        ),
                        child: Text(
                          'Mobile number cannot be changed.',
                          style: TextStyle(
                            fontSize: context.sp(11),
                            color: theme.textSecondary,
                          ),
                        ),
                      ),

                      SizedBox(height: context.hp(4)),

                      SizedBox(
                        width: double.infinity,
                        height: context.hp(6.2),
                        child: ElevatedButton(
                          onPressed: isUpdating ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primary,
                            foregroundColor: theme.white,
                            disabledBackgroundColor:
                                theme.primary.withValues(alpha: 0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(context.radius(40)),
                            ),
                          ),
                          child: isUpdating
                              ? SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: theme.white,
                                  ),
                                )
                              : Text(
                                  'Save Changes',
                                  style: TextStyle(
                                    fontSize: context.sp(16),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: context.hp(3)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}