import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_event.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_state.dart';
import 'package:housizy/features/profile/presentation/widgets/gst/gst_text_field.dart';
import 'package:housizy/features/profile/presentation/widgets/gst/gst_titles.dart';

class AddGstDetailsScreen extends StatelessWidget {
  const AddGstDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GstBloc>(),
      child: const _AddGstDetailsView(),
    );
  }
}

class _AddGstDetailsView extends StatefulWidget {
  const _AddGstDetailsView();

  @override
  State<_AddGstDetailsView> createState() => _AddGstDetailsViewState();
}

class _AddGstDetailsViewState extends State<_AddGstDetailsView> {
  final _formKey = GlobalKey<FormState>();

  final _legalNameController = TextEditingController();
  final _gstinController = TextEditingController();
  final _panController = TextEditingController();
  final _addressController = TextEditingController();

  String? _selectedState;

  String? _gstDocumentPath;
  String? _panDocumentPath;
  String? _tradeLicenseDocumentPath;

  final List<String> _states = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Tamil Nadu',
    'Telangana',
    'Uttar Pradesh',
    'West Bengal',
  ];

  @override
  void dispose() {
    _legalNameController.dispose();
    _gstinController.dispose();
    _panController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  Future<void> _pickDocument({required int documentType}) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result == null || result.files.single.path == null) {
      return;
    }

    final path = result.files.single.path!;

    setState(() {
      switch (documentType) {
        case 0:
          _gstDocumentPath = path;
          break;

        case 1:
          _panDocumentPath = path;
          break;

        case 2:
          _tradeLicenseDocumentPath = path;
          break;
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_gstDocumentPath == null || _gstDocumentPath!.trim().isEmpty) {
      _showMessage('Please upload GST certificate');
      return;
    }

    if (_panDocumentPath == null || _panDocumentPath!.trim().isEmpty) {
      _showMessage('Please upload PAN card');
      return;
    }

    context.read<GstBloc>().add(
      AddGstDetails(
        legalName: _legalNameController.text.trim(),
        gstin: _gstinController.text.trim().toUpperCase(),
        pan: _panController.text.trim().toUpperCase(),
        state: _selectedState!,
        billingAddress: _addressController.text.trim(),
        gstDocument: _gstDocumentPath!,
        panDocument: _panDocumentPath!,
        tradeDocument: _tradeLicenseDocumentPath,
      ),
    );
  }

  void _showMessage(String message) {
    AppToast.error(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GstBloc, GstState>(
      listener: (context, state) {
        if (state.isSuccess) {
          context.pop(true);
        }

        if (state.errorMessage.isNotEmpty) {
          _showMessage(state.errorMessage);
        }
      },
      child: Scaffold(
        backgroundColor: context.appTheme.background,

        appBar: const AppAppBar(title: 'Add GST Details'),

        bottomNavigationBar: _buildSubmitButton(context),

        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.wp(4)),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle(context, 'BUSINESS DETAILS'),

                  SizedBox(height: context.hp(1.5)),

                  _buildBusinessCard(context),

                  SizedBox(height: context.hp(3)),

                  sectionTitle(context, 'DOCUMENTS'),

                  SizedBox(height: context.hp(1.5)),

                  _buildDocumentsCard(context),

                  SizedBox(height: context.hp(3)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBusinessCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 2),
            blurRadius: 10,
            color: context.appTheme.shadow,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldTitle(context, "Legal Name", required: true),

          SizedBox(height: context.hp(1)),

          gstTextField(
            context,
            controller: _legalNameController,
            label: 'Legal Name',
            hint: 'Enter legal business name',
            validator: (value) {
              final text = value?.trim() ?? '';

              if (text.isEmpty) {
                return 'Legal name is required';
              }

              if (text.length < 2) {
                return 'Enter a valid legal name';
              }

              return null;
            },
          ),

          SizedBox(height: context.hp(1.8)),

          fieldTitle(context, "GSTIN", required: true),

          SizedBox(height: context.hp(1)),

          gstTextField(
            context,
            controller: _gstinController,
            label: 'GSTIN',
            hint: 'Enter GSTIN',
            textCapitalization: TextCapitalization.characters,
            validator: (value) {
              final gstin = value?.trim().toUpperCase() ?? '';

              if (gstin.isEmpty) {
                return 'GSTIN is required';
              }

              if (gstin.length != 15) {
                return 'GSTIN must be 15 characters';
              }

              // final gstinRegex = RegExp(
              //   r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
              // );

              // if (!gstinRegex.hasMatch(gstin)) {
              //   return 'Enter a valid GSTIN';
              // }

              return null;
            },
          ),
          SizedBox(height: context.hp(1.8)),

          fieldTitle(context, "PAN", required: true),

          SizedBox(height: context.hp(1)),

          gstTextField(
            context,
            controller: _panController,
            label: 'PAN',
            hint: 'Enter PAN',
            textCapitalization: TextCapitalization.characters,
            validator: (value) {
              final pan = value?.trim().toUpperCase() ?? '';

              if (pan.isEmpty) {
                return 'PAN is required';
              }

              if (pan.length != 10) {
                return 'PAN must be 10 characters';
              }

              final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');

              if (!panRegex.hasMatch(pan)) {
                return 'Enter a valid PAN';
              }

              return null;
            },
          ),

          SizedBox(height: context.hp(1.8)),
          fieldTitle(context, "State", required: true),

          SizedBox(height: context.hp(1)),

          DropdownButtonFormField<String>(
            initialValue: _selectedState,

            decoration: InputDecoration(
              hintText: 'Select state',
              hintStyle: TextStyle(color: context.appTheme.textSecondary),
              filled: true,
              fillColor: context.appTheme.background,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.radius(15)),
                borderSide: BorderSide.none,
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.radius(15)),
                borderSide: BorderSide(color: context.appTheme.border),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.radius(15)),
                borderSide: BorderSide(color: context.appTheme.primary),
              ),

              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.radius(15)),
                borderSide: BorderSide(color: context.appTheme.error),
              ),

              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.radius(15)),
                borderSide: BorderSide(color: context.appTheme.error),
              ),
            ),

            items: _states.map((state) {
              return DropdownMenuItem<String>(value: state, child: Text(state));
            }).toList(),

            onChanged: (value) {
              setState(() {
                _selectedState = value;
              });
            },

            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please select state';
              }

              return null;
            },
          ),

          SizedBox(height: context.hp(1.8)),

          fieldTitle(context, "Address", required: true),

          SizedBox(height: context.hp(1)),

          gstTextField(
            context,
            controller: _addressController,
            label: 'Billing Address',
            hint: 'Enter billing address',
            maxLines: 4,
            validator: (value) {
              final address = value?.trim() ?? '';

              if (address.isEmpty) {
                return 'Billing address is required';
              }

              if (address.length < 5) {
                return 'Enter a valid billing address';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 2),
            blurRadius: 10,
            color: context.appTheme.shadow,
          ),
        ],
      ),
      child: Column(
        children: [
          _documentTile(
            context,
            title: 'GST Certificate',
            subtitle: 'Upload GST registration certificate',
            path: _gstDocumentPath,
            required: true,
            onTap: () {
              _pickDocument(documentType: 0);
            },
          ),

          SizedBox(height: context.hp(1.5)),

          _documentTile(
            context,
            title: 'PAN Card',
            subtitle: 'Upload PAN card document',
            path: _panDocumentPath,
            required: true,
            onTap: () {
              _pickDocument(documentType: 1);
            },
          ),

          SizedBox(height: context.hp(1.5)),

          _documentTile(
            context,
            title: 'Trade License',
            subtitle: 'Upload trade license document',
            path: _tradeLicenseDocumentPath,
            required: false,
            onTap: () {
              _pickDocument(documentType: 2);
            },
          ),
        ],
      ),
    );
  }

  Widget _documentTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String? path,
    required VoidCallback onTap,
    required bool required,
  }) {
    final hasFile = path != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(16)),
      child: Container(
        padding: EdgeInsets.all(context.wp(3)),
        decoration: BoxDecoration(
          color: context.appTheme.background,
          borderRadius: BorderRadius.circular(context.radius(16)),
          border: Border.all(
            color: hasFile ? context.appTheme.success : context.appTheme.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: context.wp(12),
              height: context.wp(12),
              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.radius(12)),
              ),
              child: Icon(
                hasFile
                    ? Icons.check_circle_outline
                    : Icons.upload_file_outlined,
                color: hasFile
                    ? context.appTheme.success
                    : context.appTheme.primary,
              ),
            ),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  fieldTitle(context, title, required: required),

                  SizedBox(height: context.hp(0.4)),

                  Text(
                    hasFile ? File(path).path.split('/').last : subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: context.wp(2)),

            Icon(
              hasFile ? Icons.edit_outlined : Icons.arrow_forward_ios_rounded,
              size: context.sp(18),
              color: context.appTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return BlocBuilder<GstBloc, GstState>(
      builder: (context, state) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(1),
            ),
            child: SizedBox(
              height: context.hp(7),
              child: ElevatedButton(
                onPressed: state.isGSTAdding ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appTheme.primary,
                  disabledBackgroundColor: context.appTheme.primary.withValues(
                    alpha: 0.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(40)),
                  ),
                ),
                child: state.isGSTAdding
                    ? SizedBox(
                        height: context.sp(22),
                        width: context.sp(22),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: context.appTheme.white,
                        ),
                      )
                    : Text(
                        'Add GST Details',
                        style: TextStyle(
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w700,
                          color: context.appTheme.white,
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
