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

  static const int _totalRequired = 7;

  @override
  void initState() {
    super.initState();

    _legalNameController.addListener(_onLegalNameChanged);
    _gstinController.addListener(_onGstinChanged);
    _panController.addListener(_onPanChanged);
    _addressController.addListener(_onAddressChanged);
  }

  @override
  void dispose() {
    _legalNameController.removeListener(_onLegalNameChanged);
    _gstinController.removeListener(_onGstinChanged);
    _panController.removeListener(_onPanChanged);
    _addressController.removeListener(_onAddressChanged);

    _legalNameController.dispose();
    _gstinController.dispose();
    _panController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  void _onLegalNameChanged() {
    context.read<GstBloc>().add(
      GstFieldChanged(field: 'legalName', value: _legalNameController.text),
    );
  }

  void _onGstinChanged() {
    context.read<GstBloc>().add(
      GstFieldChanged(field: 'gstin', value: _gstinController.text),
    );
  }

  void _onPanChanged() {
    context.read<GstBloc>().add(
      GstFieldChanged(field: 'pan', value: _panController.text),
    );
  }

  void _onAddressChanged() {
    context.read<GstBloc>().add(
      GstFieldChanged(field: 'address', value: _addressController.text),
    );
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

  void _clearDocument(int documentType) {
    setState(() {
      switch (documentType) {
        case 0:
          _gstDocumentPath = null;
          break;

        case 1:
          _panDocumentPath = null;
          break;

        case 2:
          _tradeLicenseDocumentPath = null;
          break;
      }
    });
  }

  bool _isFormValid(GstState state) {
    return state.legalName.isNotEmpty &&
        state.gstin.isNotEmpty &&
        state.pan.isNotEmpty &&
        state.state.isNotEmpty &&
        state.address.isNotEmpty &&
        state.legalNameError.isEmpty &&
        state.gstinError.isEmpty &&
        state.panError.isEmpty &&
        state.stateError.isEmpty &&
        state.addressError.isEmpty &&
        _gstDocumentPath != null &&
        _gstDocumentPath!.trim().isNotEmpty &&
        _panDocumentPath != null &&
        _panDocumentPath!.trim().isNotEmpty;
  }

  int _completedCount(GstState state) {
    final checks = <bool>[
      state.legalName.isNotEmpty && state.legalNameError.isEmpty,
      state.gstin.isNotEmpty && state.gstinError.isEmpty,
      state.pan.isNotEmpty && state.panError.isEmpty,
      state.state.isNotEmpty && state.stateError.isEmpty,
      state.address.isNotEmpty && state.addressError.isEmpty,
      _gstDocumentPath != null && _gstDocumentPath!.trim().isNotEmpty,
      _panDocumentPath != null && _panDocumentPath!.trim().isNotEmpty,
    ];

    return checks.where((e) => e).length;
  }

  void _submit() {
    final state = context.read<GstBloc>().state;

    if (!_isFormValid(state)) {
      return;
    }

    context.read<GstBloc>().add(
      AddGstDetails(
        legalName: state.legalName.trim(),
        gstin: state.gstin.trim().toUpperCase(),
        pan: state.pan.trim().toUpperCase(),
        state: state.state,
        billingAddress: state.address.trim(),
        gstDocument: _gstDocumentPath!,
        panDocument: _panDocumentPath!,
        tradeDocument: _tradeLicenseDocumentPath,
      ),
    );
  }

  void _showMessage(String message) {
    AppToast.error(context, message);
  }

  // ---------------------------------------------------------------------------
  // Shared building blocks
  // ---------------------------------------------------------------------------
  Widget _card(BuildContext context, {required Widget child}) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(color: theme.border, width: 0.8),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 14,
            color: theme.black.withValues(alpha: 0.04),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = context.appTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
      child: Row(
        children: [
          Container(
            width: context.wp(9.5),
            height: context.wp(9.5),
            decoration: BoxDecoration(
              color: theme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(context.radius(10)),
            ),
            child: Icon(icon, color: theme.primary, size: context.sp(19)),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: context.sp(15.5),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: context.sp(11.5),
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hint(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.only(top: context.hp(0.6), left: context.wp(1)),
      child: Text(
        text,
        style: TextStyle(
          fontSize: context.sp(11),
          color: context.appTheme.textSecondary,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Progress banner
  // ---------------------------------------------------------------------------
  Widget _progressBanner(BuildContext context, GstState state) {
    final theme = context.appTheme;
    final done = _completedCount(state);
    final progress = done / _totalRequired;
    final complete = done == _totalRequired;
    final color = complete ? theme.success : theme.primary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                complete
                    ? Icons.check_circle_rounded
                    : Icons.receipt_long_rounded,
                color: color,
                size: context.sp(22),
              ),
              SizedBox(width: context.wp(2.5)),
              Expanded(
                child: Text(
                  complete
                      ? "All set! You're ready to submit."
                      : "Add your GST details to get tax invoices on your orders.",
                  style: TextStyle(
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.hp(1.4)),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          SizedBox(height: context.hp(0.8)),
          Text(
            "$done of $_totalRequired required items completed",
            style: TextStyle(
              fontSize: context.sp(11.5),
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return BlocListener<GstBloc, GstState>(
      listener: (context, state) {
        if (state.isSuccess) {
          context.pop(true);
          return;
        }

        if (state.errorMessage.isNotEmpty) {
          _showMessage(state.errorMessage);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: const AppAppBar(title: 'Add GST Details'),
          bottomNavigationBar: _buildSubmitButton(context),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              context.wp(4),
              context.hp(1.5),
              context.wp(4),
              context.hp(3),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<GstBloc, GstState>(
                  builder: (context, state) => _progressBanner(context, state),
                ),
                SizedBox(height: context.hp(2.8)),
                _sectionHeader(
                  context,
                  icon: Icons.business_rounded,
                  title: 'Business details',
                  subtitle: 'As mentioned on your GST certificate',
                ),
                SizedBox(height: context.hp(1.4)),
                _buildBusinessCard(context),
                SizedBox(height: context.hp(2.8)),
                _sectionHeader(
                  context,
                  icon: Icons.folder_copy_rounded,
                  title: 'Documents',
                  subtitle: 'PDF, JPG or PNG files are accepted',
                ),
                SizedBox(height: context.hp(1.4)),
                _buildDocumentsCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBusinessCard(BuildContext context) {
    return BlocBuilder<GstBloc, GstState>(
      builder: (context, state) {
        return _card(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              fieldTitle(context, 'Legal Name', required: true),
              SizedBox(height: context.hp(1)),
              gstTextField(
                context,
                controller: _legalNameController,
                hint: 'Enter legal business name',
                errorText: state.legalNameError,
              ),

              SizedBox(height: context.hp(2)),

              fieldTitle(context, 'GSTIN', required: true),
              SizedBox(height: context.hp(1)),
              gstTextField(
                context,
                controller: _gstinController,
                hint: 'Enter GSTIN',
                textCapitalization: TextCapitalization.characters,
                errorText: state.gstinError,
              ),
              if (state.gstinError.isEmpty)
                _hint(context, '15 characters, e.g. 29ABCDE1234F1Z5'),

              SizedBox(height: context.hp(2)),

              fieldTitle(context, 'PAN', required: true),
              SizedBox(height: context.hp(1)),
              gstTextField(
                context,
                controller: _panController,
                hint: 'Enter PAN',
                textCapitalization: TextCapitalization.characters,
                errorText: state.panError,
              ),
              if (state.panError.isEmpty)
                _hint(context, '10 characters, e.g. ABCDE1234F'),

              SizedBox(height: context.hp(2)),

              fieldTitle(context, 'State', required: true),
              SizedBox(height: context.hp(1)),
              _buildStateDropdown(context, state),

              SizedBox(height: context.hp(2)),

              fieldTitle(context, 'Billing Address', required: true),
              SizedBox(height: context.hp(1)),
              gstTextField(
                context,
                controller: _addressController,
                hint: 'Enter billing address',
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                errorText: state.addressError,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStateDropdown(BuildContext context, GstState state) {
    final theme = context.appTheme;
    final hasError = state.stateError.trim().isNotEmpty;

    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(15)),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _selectedState,
          isExpanded: true,
          menuMaxHeight: context.hp(40),
          borderRadius: BorderRadius.circular(context.radius(15)),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: theme.textSecondary,
          ),
          decoration: InputDecoration(
            hintText: 'Select state',
            hintStyle: TextStyle(
              color: theme.textSecondary,
              fontSize: context.sp(12.5),
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: theme.background,
            contentPadding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(1.6),
            ),
            border: border(theme.border),
            enabledBorder: border(hasError ? theme.error : theme.border),
            focusedBorder: border(
              hasError ? theme.error : theme.primary,
              width: 1.4,
            ),
          ),
          items: _states.map((s) {
            return DropdownMenuItem<String>(
              value: s,
              child: Text(
                s,
                style: TextStyle(
                  fontSize: context.sp(13.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedState = value;
            });

            context.read<GstBloc>().add(
              GstFieldChanged(field: 'state', value: value ?? ''),
            );
          },
        ),
        if (hasError) ...[
          SizedBox(height: context.hp(0.7)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
            child: Text(
              state.stateError,
              style: TextStyle(
                fontSize: context.sp(11),
                fontWeight: FontWeight.w500,
                color: theme.error,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDocumentsCard(BuildContext context) {
    return _card(
      context,
      child: Column(
        children: [
          _documentTile(
            context,
            title: 'GST Certificate',
            subtitle: 'Upload GST registration certificate',
            path: _gstDocumentPath,
            required: true,
            onTap: () => _pickDocument(documentType: 0),
            onClear: () => _clearDocument(0),
          ),
          SizedBox(height: context.hp(1.4)),
          _documentTile(
            context,
            title: 'PAN Card',
            subtitle: 'Upload PAN card document',
            path: _panDocumentPath,
            required: true,
            onTap: () => _pickDocument(documentType: 1),
            onClear: () => _clearDocument(1),
          ),
          SizedBox(height: context.hp(1.4)),
          _documentTile(
            context,
            title: 'Trade License',
            subtitle: 'Upload trade license document',
            path: _tradeLicenseDocumentPath,
            required: false,
            onTap: () => _pickDocument(documentType: 2),
            onClear: () => _clearDocument(2),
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
    required VoidCallback onClear,
    required bool required,
  }) {
    final theme = context.appTheme;
    final hasFile = path != null && path.trim().isNotEmpty;
    final fileName = hasFile ? path.split(RegExp(r'[\\/]')).last : '';
    final isPdf = fileName.toLowerCase().endsWith('.pdf');
    final accent = hasFile ? theme.success : theme.primary;

    return Material(
      color: hasFile ? theme.success.withValues(alpha: 0.06) : theme.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radius(16)),
        side: BorderSide(
          color: hasFile ? theme.success.withValues(alpha: 0.6) : theme.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(context.wp(3)),
          child: Row(
            children: [
              Container(
                width: context.wp(12),
                height: context.wp(12),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(context.radius(12)),
                ),
                child: Icon(
                  hasFile
                      ? (isPdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.image_rounded)
                      : Icons.cloud_upload_outlined,
                  color: accent,
                  size: context.sp(23),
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
                      hasFile ? fileName : subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(12),
                        fontWeight: hasFile ? FontWeight.w600 : FontWeight.w500,
                        color: hasFile
                            ? theme.success
                            : theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.wp(2)),
              if (hasFile)
                InkWell(
                  onTap: onClear,
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: EdgeInsets.all(context.wp(1.5)),
                    child: Icon(
                      Icons.close_rounded,
                      size: context.sp(20),
                      color: theme.textSecondary,
                    ),
                  ),
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3),
                    vertical: context.hp(0.7),
                  ),
                  decoration: BoxDecoration(
                    color: theme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(context.radius(20)),
                  ),
                  child: Text(
                    'Upload',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w700,
                      color: theme.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    final theme = context.appTheme;

    return BlocBuilder<GstBloc, GstState>(
      builder: (context, state) {
        final canSubmit = _isFormValid(state) && !state.isGSTAdding;

        return Container(
          decoration: BoxDecoration(
            color: theme.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(context.radius(22)),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.black.withValues(alpha: 0.07),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1.4),
              ),
              child: SizedBox(
                width: double.infinity,
                height: context.hp(6.2),
                child: ElevatedButton(
                  onPressed: canSubmit ? _submit : null,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: theme.primary,
                    disabledBackgroundColor: theme.primary.withValues(
                      alpha: 0.35,
                    ),
                    disabledForegroundColor: theme.white.withValues(alpha: 0.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(15)),
                    ),
                  ),
                  child: state.isGSTAdding
                      ? SizedBox(
                          height: context.sp(22),
                          width: context.sp(22),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: theme.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              color: theme.white,
                              size: context.sp(20),
                            ),
                            SizedBox(width: context.wp(2)),
                            Text(
                              'Add GST Details',
                              style: TextStyle(
                                fontSize: context.sp(15.5),
                                fontWeight: FontWeight.w700,
                                color: theme.white,
                              ),
                            ),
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