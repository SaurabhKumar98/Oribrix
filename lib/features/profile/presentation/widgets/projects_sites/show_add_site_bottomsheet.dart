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
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return BlocProvider.value(
        value: bloc,
        child: const _AddSiteBottomSheet(),
      );
    },
  );
}

class _AddSiteBottomSheet extends StatefulWidget {
  const _AddSiteBottomSheet();

  @override
  State<_AddSiteBottomSheet> createState() => _AddSiteBottomSheetState();
}

class _AddSiteBottomSheetState extends State<_AddSiteBottomSheet> {
  late final TextEditingController _siteController;
  late final TextEditingController _locationController;
  late final TextEditingController _pincodeController;
  late final TextEditingController _memberController;

  final List<String> _members = [];

  @override
  void initState() {
    super.initState();

    _siteController = TextEditingController();
    _locationController = TextEditingController();
    _pincodeController = TextEditingController();
    _memberController = TextEditingController();
  }

  @override
  void dispose() {
    _siteController.dispose();
    _locationController.dispose();
    _pincodeController.dispose();
    _memberController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProjectsBloc, ProjectsState>(
      listenWhen: (previous, current) =>
          previous.isSubmitting != current.isSubmitting ||
          previous.errorMessage != current.errorMessage ||
          previous.successMessage != current.successMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppToast.error(context, state.errorMessage!);

          context.read<ProjectsBloc>().add(const ClearProjectMessage());

          return;
        }

        if (state.successMessage != null) {
          Navigator.of(context).pop(true);

          context.read<ProjectsBloc>().add(const ClearProjectMessage());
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
                    fontSize: context.sp(20),
                    fontWeight: FontWeight.bold,
                    color: context.appTheme.textPrimary,
                  ),
                ),

                SizedBox(height: context.hp(3)),

                _inputField(
                  context,
                  title: 'Site Name',
                  hint: 'Enter site name',
                  controller: _siteController,
                ),

                SizedBox(height: context.hp(2)),

                _inputField(
                  context,
                  title: 'Location',
                  hint: 'Enter location',
                  controller: _locationController,
                ),

                SizedBox(height: context.hp(2)),

                _inputField(
                  context,
                  title: 'Pincode',
                  hint: 'Enter pincode',
                  controller: _pincodeController,
                  keyboardType: TextInputType.number,
                ),

                SizedBox(height: context.hp(2)),

                Text(
                  'Members',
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
                        controller: _memberController,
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
                          final member = _memberController.text.trim();

                          if (member.isEmpty) {
                            return;
                          }

                          setState(() {
                            _members.add(member);
                          });

                          _memberController.clear();
                        },
                        child: Text(
                          'Add',
                          style: TextStyle(color: context.appTheme.white),
                        ),
                      ),
                    ),
                  ],
                ),

                if (_members.isNotEmpty) ...[
                  SizedBox(height: context.hp(1)),

                  Wrap(
                    spacing: context.wp(2),
                    runSpacing: context.hp(1),
                    children: _members.asMap().entries.map((entry) {
                      final index = entry.key;
                      final member = entry.value;

                      return Chip(
                        backgroundColor: context.appTheme.primary.withValues(
                          alpha: .1,
                        ),
                        label: Text(member),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () {
                          setState(() {
                            _members.removeAt(index);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],

                SizedBox(height: context.hp(2)),

                BlocBuilder<ProjectsBloc, ProjectsState>(
                  builder: (context, state) {
                    final isLoading = state.isSubmitting;

                    return SizedBox(
                      width: double.infinity,
                      height: context.hp(6.8),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.appTheme.primary,
                          disabledBackgroundColor: context.appTheme.primary
                              .withValues(alpha: .5),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(40),
                            ),
                          ),
                        ),
                        onPressed: isLoading ? null : _submit,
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
  }

  void _submit() {
    final siteName = _siteController.text.trim();
    final location = _locationController.text.trim();
    final pincode = _pincodeController.text.trim();

    if (siteName.isEmpty || location.isEmpty || pincode.isEmpty) {
      AppToast.warning(context, 'Please fill all fields');
      return;
    }

    if (_members.isEmpty) {
      AppToast.warning(context, 'Please add at least one member');
      return;
    }

    context.read<ProjectsBloc>().add(
      AddProjectSite(
        siteName: siteName,
        siteAddress: location,
        pincode: pincode,
        members: List<String>.from(_members),
      ),
    );
  }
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
          hintStyle: TextStyle(
            fontSize: context.sp(12),
            color: context.appTheme.textSecondary,
          ),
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
