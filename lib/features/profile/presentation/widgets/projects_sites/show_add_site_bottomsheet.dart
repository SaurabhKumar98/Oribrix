import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_event.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_state.dart';

Future<bool?> showAddSiteBottomsheet(
  BuildContext context, {
  required ProjectsBloc bloc,
}) {
  final siteController = TextEditingController();
  final locationController = TextEditingController();
  final pincodeController = TextEditingController();
  final memberController = TextEditingController();

  final List<String> members = [];

  final navigator = Navigator.of(context);

  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return BlocProvider.value(
        value: bloc,
        child: SafeArea(
          top: false,
          child: StatefulBuilder(
            builder: (context, setState) {
              return BlocListener<ProjectsBloc, ProjectsState>(
                listenWhen: (previous, current) =>
                    previous.isLoading != current.isLoading ||
                    previous.errorMessage != current.errorMessage,
                listener: (context, state) {
                  if (state.isLoading) {
                    return;
                  }

                  if (state.errorMessage != null) {
                    AppToast.error(context, state.errorMessage!);
                    return;
                  }
                  if (navigator.mounted) {
                    navigator.pop(true);
                  }
                },
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(context.wp(5)),
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(context.radius(32)),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: context.wp(14),
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                          ),

                          SizedBox(height: context.hp(3)),

                          Text(
                            'Add new site',
                            style: TextStyle(
                              fontSize: context.sp(24),
                              fontWeight: FontWeight.w800,
                              color: context.appTheme.textPrimary,
                            ),
                          ),

                          SizedBox(height: context.hp(3)),

                          _inputField(
                            context,
                            title: 'SITE NAME',
                            hint: 'Enter site name',
                            controller: siteController,
                          ),

                          SizedBox(height: context.hp(2)),

                          _inputField(
                            context,
                            title: 'LOCATION',
                            hint: 'Enter location',
                            controller: locationController,
                          ),

                          SizedBox(height: context.hp(2)),

                          _inputField(
                            context,
                            title: 'PINCODE',
                            hint: 'Enter pincode',
                            controller: pincodeController,
                            keyboardType: TextInputType.number,
                          ),

                          SizedBox(height: context.hp(2)),

                          Text(
                            'MEMBERS',
                            style: TextStyle(
                              fontSize: context.sp(12),
                              fontWeight: FontWeight.w700,
                              color: context.appTheme.black,
                              letterSpacing: 1,
                            ),
                          ),

                          SizedBox(height: context.hp(1)),

                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: memberController,
                                  decoration: InputDecoration(
                                    hintText: 'Enter member name',
                                    filled: true,
                                    fillColor: const Color(0xFFF7F7F7),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: context.wp(4),
                                      vertical: context.hp(2),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        context.radius(18),
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        context.radius(18),
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        context.radius(18),
                                      ),
                                      borderSide: BorderSide(
                                        color: context.appTheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(width: context.wp(3)),

                              SizedBox(
                                height: context.hp(6),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: context.appTheme.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  onPressed: () {
                                    final member = memberController.text.trim();

                                    if (member.isEmpty) {
                                      return;
                                    }

                                    setState(() {
                                      members.add(member);
                                    });

                                    memberController.clear();
                                  },
                                  child: Text(
                                    'Add',
                                    style: TextStyle(
                                      color: context.appTheme.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (members.isNotEmpty) ...[
                            SizedBox(height: context.hp(1)),

                            Wrap(
                              spacing: context.wp(2),
                              runSpacing: context.hp(1),
                              children: members.asMap().entries.map((entry) {
                                final index = entry.key;
                                final member = entry.value;

                                return Chip(
                                  backgroundColor: context.appTheme.primary
                                      .withValues(alpha: .1),
                                  label: Text(member),
                                  deleteIcon: const Icon(Icons.close, size: 18),
                                  onDeleted: () {
                                    setState(() {
                                      members.removeAt(index);
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ],

                          SizedBox(height: context.hp(2)),

                          BlocBuilder<ProjectsBloc, ProjectsState>(
                            builder: (context, state) {
                              final isLoading = state.isLoading;

                              return SizedBox(
                                width: double.infinity,
                                height: context.hp(6.8),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: context.appTheme.primary,
                                    disabledBackgroundColor: context
                                        .appTheme
                                        .primary
                                        .withValues(alpha: .5),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        context.radius(40),
                                      ),
                                    ),
                                  ),
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                          if (siteController.text
                                                  .trim()
                                                  .isEmpty ||
                                              locationController.text
                                                  .trim()
                                                  .isEmpty ||
                                              pincodeController.text
                                                  .trim()
                                                  .isEmpty) {
                                            AppToast.warning(
                                              context,
                                              'Please fill all fields',
                                            );
                                            return;
                                          }

                                          if (members.isEmpty) {
                                            AppToast.warning(
                                              context,
                                              'Please add at least one member',
                                            );
                                            return;
                                          }

                                          bloc.add(
                                            AddProjectSite(
                                              siteName: siteController.text
                                                  .trim(),
                                              siteAddress: locationController
                                                  .text
                                                  .trim(),
                                              pincode: pincodeController.text
                                                  .trim(),
                                              members: List<String>.from(
                                                members,
                                              ),
                                            ),
                                          );
                                        },
                                  child: isLoading
                                      ? SizedBox(
                                          width: context.wp(5),
                                          height: context.wp(5),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: context.appTheme.white,
                                          ),
                                        )
                                      : Text(
                                          'Add Site',
                                          style: TextStyle(
                                            fontSize: context.sp(16),
                                            fontWeight: FontWeight.w700,
                                            color: context.appTheme.white,
                                          ),
                                        ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  ).whenComplete(() {
    siteController.dispose();
    locationController.dispose();
    pincodeController.dispose();
    memberController.dispose();
  });
}

Widget _inputField(
  BuildContext context, {
  required String title,
  required String hint,
  required TextEditingController controller,
  TextInputType? keyboardType,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.bold,
          color: context.appTheme.black,
        ),
      ),

      SizedBox(height: context.hp(1)),

      TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFF7F7F7),
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(2),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: BorderSide(color: context.appTheme.primary),
          ),
        ),
      ),
    ],
  );
}
