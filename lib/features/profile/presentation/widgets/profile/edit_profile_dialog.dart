import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_event.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_state.dart';

void showEditProfileDialog(
  BuildContext context, {
  required String name,
  required String email,
}) {
  final profileBloc = context.read<ProfileBloc>();

  final nameController = TextEditingController(text: name);
  final emailController = TextEditingController(text: email);

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      return BlocProvider.value(
        value: profileBloc,
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state.updateSuccess) {
              AppToast.success(context, "Profile updated successfully");
              context.pop();
            }

            if (state.errorMessage != null) {
              AppToast.error(context, state.errorMessage!);
            }
          },
          builder: (context, state) {
            return AnimatedPadding(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: 10),
              child: Dialog(
                insetPadding: EdgeInsets.symmetric(horizontal: context.wp(6)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.radius(24)),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(context.wp(5)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Edit Profile",
                              style: TextStyle(
                                fontSize: context.sp(20),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: state.isUpdating
                                ? null
                                : () => context.pop(),
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: EdgeInsets.all(context.radius(3)),
                              decoration: BoxDecoration(
                                color: context.appTheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                color: context.appTheme.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: context.hp(3)),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "NAME",
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w700,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      SizedBox(height: context.hp(1)),

                      TextField(
                        controller: nameController,
                        enabled: !state.isUpdating,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: "Enter Name",
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: context.wp(4),
                            vertical: context.hp(1.8),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(16),
                            ),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      SizedBox(height: context.hp(2.5)),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "EMAIL",
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w700,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      SizedBox(height: context.hp(1)),

                      TextField(
                        controller: emailController,
                        enabled: !state.isUpdating,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: "Enter Email",
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: context.wp(4),
                            vertical: context.hp(1.8),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(16),
                            ),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      SizedBox(height: context.hp(4)),

                      SizedBox(
                        width: double.infinity,
                        height: context.hp(6.2),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.appTheme.primary,
                            foregroundColor: context.appTheme.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.radius(40),
                              ),
                            ),
                          ),
                          onPressed: state.isUpdating
                              ? null
                              : () {
                                  final name = nameController.text.trim();
                                  final email = emailController.text.trim();

                                  if (name.isEmpty) {
                                    AppToast.warning(
                                      context,
                                      "Please enter your name",
                                    );
                                    return;
                                  }

                                  if (email.isEmpty) {
                                    AppToast.warning(
                                      context,
                                      "Please enter your email",
                                    );
                                    return;
                                  }

                                  final emailRegex = RegExp(
                                    r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$',
                                  );

                                  if (!emailRegex.hasMatch(email)) {
                                    AppToast.warning(
                                      context,
                                      "Please enter a valid email",
                                    );
                                    return;
                                  }

                                  context.read<ProfileBloc>().add(
                                    UpdateProfileDetails(
                                      name: name,
                                      email: email,
                                    ),
                                  );
                                },
                          child: state.isUpdating
                              ? SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: context.appTheme.white,
                                  ),
                                )
                              : Text(
                                  "Update Profile",
                                  style: TextStyle(
                                    fontSize: context.sp(16),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
