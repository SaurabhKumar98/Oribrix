import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_event.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_state.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/picker_button.dart';
import 'package:image_picker/image_picker.dart';

void showProfileImageDialog(BuildContext context, String image) {
  final profileBloc = context.read<ProfileBloc>();

  File? selectedImage;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      return BlocProvider.value(
        value: profileBloc,
        child: StatefulBuilder(
          builder: (dialogContext, setState) {
            return BlocConsumer<ProfileBloc, ProfileState>(
              listener: (context, state) {
                if (state.updateSuccess) {
                  AppToast.success(
                    dialogContext,
                    "Profile picture updated successfully",
                  );
                  dialogContext.pop();
                }

                if (state.errorMessage != null) {
                  AppToast.error(dialogContext, state.errorMessage!);
                }
              },
              builder: (context, state) {
                return Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      dialogContext.radius(24),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(dialogContext.wp(5)),
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "Update Photo",
                                  style: TextStyle(
                                    fontSize: dialogContext.sp(19),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: state.isUpdating
                                    ? null
                                    : () => dialogContext.pop(),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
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

                          SizedBox(height: dialogContext.hp(2)),

                          CircleAvatar(
                            radius: dialogContext.wp(16),
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: selectedImage != null
                                ? FileImage(selectedImage!)
                                : image.isNotEmpty
                                ? NetworkImage(image)
                                : null,
                            child: selectedImage == null && image.isEmpty
                                ? Icon(
                                    Icons.person,
                                    size: dialogContext.sp(48),
                                    color: context.appTheme.textSecondary,
                                  )
                                : null,
                          ),

                          SizedBox(height: dialogContext.hp(3)),

                          Row(
                            children: [
                              Expanded(
                                child: pickerButton(
                                  dialogContext,
                                  icon: Icons.camera_alt,
                                  title: "Camera",
                                  onTap: state.isUpdating
                                      ? null
                                      : () async {
                                          final picked = await ImagePicker()
                                              .pickImage(
                                                source: ImageSource.camera,
                                                imageQuality: 80,
                                              );

                                          if (picked != null) {
                                            setState(() {
                                              selectedImage = File(picked.path);
                                            });
                                          }
                                        },
                                ),
                              ),

                              SizedBox(width: dialogContext.wp(3)),

                              Expanded(
                                child: pickerButton(
                                  dialogContext,
                                  icon: Icons.photo_library,
                                  title: "Gallery",
                                  onTap: state.isUpdating
                                      ? null
                                      : () async {
                                          final picked = await ImagePicker()
                                              .pickImage(
                                                source: ImageSource.gallery,
                                                imageQuality: 80,
                                              );

                                          if (picked != null) {
                                            setState(() {
                                              selectedImage = File(picked.path);
                                            });
                                          }
                                        },
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: dialogContext.hp(3)),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: state.isUpdating
                                  ? null
                                  : () {
                                      if (selectedImage == null) {
                                        AppToast.warning(
                                          dialogContext,
                                          "Please select an image",
                                        );
                                        return;
                                      }

                                      dialogContext.read<ProfileBloc>().add(
                                        UpdateProfilePicture(selectedImage!),
                                      );
                                    },
                              icon: state.isUpdating
                                  ? SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: context.appTheme.white,
                                      ),
                                    )
                                  : const Icon(Icons.cloud_upload),
                              label: Text(
                                state.isUpdating
                                    ? "Uploading..."
                                    : "Update Photo",
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: context.appTheme.primary,
                                foregroundColor: context.appTheme.white,
                                minimumSize: Size(
                                  double.infinity,
                                  dialogContext.hp(6),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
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
            );
          },
        ),
      );
    },
  );
}
