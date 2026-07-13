import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

void showEditProfileDialog(
  BuildContext context, {
  required String name,
  required String email,
}) {
  final nameController = TextEditingController(text: name);
  final emailController = TextEditingController(text: email);

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      return AnimatedPadding(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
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
                      onTap: () => context.pop(),
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: EdgeInsets.all(context.radius(3)),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, color: AppColors.white),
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
                      borderRadius: BorderRadius.circular(context.radius(16)),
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
                      borderRadius: BorderRadius.circular(context.radius(16)),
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
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.radius(40)),
                      ),
                    ),
                    onPressed: () {},
                    child: Text(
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
  );
}
