import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  void _addMember() {
    final member = _memberController.text.trim();

    if (member.isEmpty) {
      return;
    }

    setState(() {
      _members.add(member);
    });

    _memberController.clear();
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

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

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
          decoration: BoxDecoration(
            color: theme.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(context.radius(28)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(1.2),
                context.wp(5),
                context.hp(2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: context.wp(12),
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  SizedBox(height: context.hp(2)),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Add new site',
                          style: TextStyle(
                            fontSize: context.sp(19),
                            fontWeight: FontWeight.w800,
                            color: theme.textPrimary,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        customBorder: const CircleBorder(),
                        child: Container(
                          padding: EdgeInsets.all(context.wp(1.5)),
                          decoration: BoxDecoration(
                            color: theme.background,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: context.sp(18),
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.hp(2.2)),
                  _inputField(
                    context,
                    title: 'SITE NAME',
                    hint: 'Enter site name',
                    icon: Icons.apartment_rounded,
                    controller: _siteController,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: context.hp(1.8)),
                  _inputField(
                    context,
                    title: 'LOCATION',
                    hint: 'Enter location',
                    icon: Icons.location_on_outlined,
                    controller: _locationController,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: context.hp(1.8)),
                  _inputField(
                    context,
                    title: 'PINCODE',
                    hint: 'Enter pincode',
                    icon: Icons.pin_drop_outlined,
                    controller: _pincodeController,
                    maxLength: 6,
  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: context.hp(1.8)),
                  _label(context, 'MEMBERS'),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _memberController,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.words,
                          onSubmitted: (_) => _addMember(),
                          decoration: _decoration(
                            context,
                            hint: 'Enter member name',
                            icon: Icons.person_outline_rounded,
                          ),
                        ),
                      ),
                      SizedBox(width: context.wp(2.5)),
                      SizedBox(
                        height: context.hp(6.2),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primary,
                            foregroundColor: theme.white,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(5),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.radius(14),
                              ),
                            ),
                          ),
                          onPressed: _addMember,
                          child: Text(
                            'Add',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_members.isNotEmpty) ...[
                    SizedBox(height: context.hp(1.2)),
                    Wrap(
                      spacing: context.wp(2),
                      runSpacing: context.hp(0.6),
                      children: _members.asMap().entries.map((entry) {
                        final index = entry.key;
                        final member = entry.value;

                        return Chip(
                          backgroundColor: theme.primary.withValues(alpha: 0.08),
                          side: BorderSide(
                            color: theme.primary.withValues(alpha: 0.25),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(20),
                            ),
                          ),
                          label: Text(
                            member,
                            style: TextStyle(
                              fontSize: context.sp(12.5),
                              fontWeight: FontWeight.w700,
                              color: theme.primary,
                            ),
                          ),
                          deleteIcon: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: theme.primary,
                          ),
                          onDeleted: () {
                            setState(() {
                              _members.removeAt(index);
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  SizedBox(height: context.hp(2.5)),
                  BlocBuilder<ProjectsBloc, ProjectsState>(
                    builder: (context, state) {
                      final isLoading = state.isSubmitting;

                      return SizedBox(
                        width: double.infinity,
                        height: context.hp(6.4),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primary,
                            foregroundColor: theme.white,
                            disabledBackgroundColor: theme.primary.withValues(
                              alpha: 0.5,
                            ),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.radius(14),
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
                                    color: theme.white,
                                  ),
                                )
                              : Text(
                                  'Add Site',
                                  style: TextStyle(
                                    fontSize: context.sp(16),
                                    fontWeight: FontWeight.w700,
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
      ),
    );
  }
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

InputDecoration _decoration(
  BuildContext context, {
  required String hint,
  required IconData icon,
}) {
  final theme = context.appTheme;

  OutlineInputBorder border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(14)),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      fontSize: context.sp(13),
      color: theme.textSecondary.withValues(alpha: 0.7),
    ),
    prefixIcon: Icon(icon, size: context.sp(20), color: theme.textSecondary),
    filled: true,
    fillColor: theme.background,
    contentPadding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(1.8),
    ),
    border: border(theme.border),
    enabledBorder: border(theme.border),
    focusedBorder: border(theme.primary, width: 1.5),
  );
}

Widget _inputField(
  BuildContext context, {
  required String title,
  required String hint,
  required IconData icon,
  required TextEditingController controller,
  TextInputType? keyboardType,
  TextCapitalization textCapitalization = TextCapitalization.none,
  int? maxLength,
  List<TextInputFormatter>? inputFormatters,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(context, title),
      TextField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        textInputAction: TextInputAction.next,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        style: TextStyle(
          fontSize: context.sp(14),
          color: context.appTheme.textPrimary,
        ),
        decoration: _decoration(
          context,
          hint: hint,
          icon: icon,
        ).copyWith(counterText: ''),
      ),
    ],
  );
}