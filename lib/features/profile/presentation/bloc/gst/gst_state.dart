import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_response_model.dart';

class GstState extends Equatable {
  final bool isLoading;
  final bool isGSTAdding;
  final GSTData? gstProfile;

  final String legalName;
  final String gstin;
  final String pan;
  final String state;
  final String address;

  final String? gstDocument;
  final String? panDocument;
  final String? tradeLicenseDocument;

  final String legalNameError;
  final String gstinError;
  final String panError;
  final String stateError;
  final String addressError;

  final String errorMessage;
  final String successMessage;
  final bool isSuccess;

  const GstState({
    this.isLoading = false,
    this.isGSTAdding = false,
    this.gstProfile,

    this.legalName = '',
    this.gstin = '',
    this.pan = '',
    this.state = '',
    this.address = '',

    this.gstDocument,
    this.panDocument,
    this.tradeLicenseDocument,

    this.legalNameError = '',
    this.gstinError = '',
    this.panError = '',
    this.stateError = '',
    this.addressError = '',

    this.errorMessage = '',
    this.successMessage = '',
    this.isSuccess = false,
  });

  GstState copyWith({
    bool? isLoading,
    bool? isGSTAdding,
    GSTData? gstProfile,

    String? legalName,
    String? gstin,
    String? pan,
    String? state,
    String? address,

    String? gstDocument,
    String? panDocument,
    String? tradeLicenseDocument,

    String? legalNameError,
    String? gstinError,
    String? panError,
    String? stateError,
    String? addressError,

    String? errorMessage,
    String? successMessage,
    bool? isSuccess,

    bool clearProfile = false,
  }) {
    return GstState(
      isLoading: isLoading ?? this.isLoading,
      isGSTAdding: isGSTAdding ?? this.isGSTAdding,

      gstProfile: clearProfile ? null : gstProfile ?? this.gstProfile,

      legalName: legalName ?? this.legalName,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      state: state ?? this.state,
      address: address ?? this.address,

      gstDocument: gstDocument ?? this.gstDocument,
      panDocument: panDocument ?? this.panDocument,
      tradeLicenseDocument: tradeLicenseDocument ?? this.tradeLicenseDocument,

      legalNameError: legalNameError ?? this.legalNameError,
      gstinError: gstinError ?? this.gstinError,
      panError: panError ?? this.panError,
      stateError: stateError ?? this.stateError,
      addressError: addressError ?? this.addressError,

      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isGSTAdding,
    gstProfile,

    legalName,
    gstin,
    pan,
    state,
    address,

    gstDocument,
    panDocument,
    tradeLicenseDocument,

    legalNameError,
    gstinError,
    panError,
    stateError,
    addressError,

    errorMessage,
    successMessage,
    isSuccess,
  ];

  static final RegExp nameRegex = RegExp(r'^[a-zA-Z ]+$');
  static final RegExp gstinRegex = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
  );
  static final RegExp panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
  static final RegExp pincodeRegex = RegExp(r'^[1-9][0-9]{5}$');
  static final RegExp addressRegex = RegExp(r'^[a-zA-Z0-9\s,./#()-]+$');

  String validateField({required String field, required String value}) {
    final input = value.trim();

    switch (field) {
      case 'legalName':
        if (input.isEmpty) {
          return 'Legal name is required';
        }

        if (input.length < 3) {
          return 'Enter a valid legal name';
        }

        if (!nameRegex.hasMatch(input)) {
          return 'Legal name can contain only letters and spaces';
        }

        return '';

      case 'gstin':
        final gstin = input.toUpperCase();

        if (gstin.isEmpty) {
          return 'GSTIN is required';
        }

        if (gstin.length != 15) {
          return 'GSTIN must be 15 characters';
        }

        if (!gstinRegex.hasMatch(gstin)) {
          return 'Enter a valid GSTIN';
        }

        return '';

      case 'pan':
        final pan = input.toUpperCase();

        if (pan.isEmpty) {
          return 'PAN is required';
        }

        if (pan.length != 10) {
          return 'PAN must be 10 characters';
        }

        if (!panRegex.hasMatch(pan)) {
          return 'Enter a valid PAN';
        }

        return '';

      case 'state':
        if (input.isEmpty) {
          return 'Please select state';
        }

        return '';

      case 'address':
        if (input.isEmpty) {
          return 'Billing address is required';
        }

        if (input.length < 5) {
          return 'Enter a valid billing address';
        }

        if (!addressRegex.hasMatch(input)) {
          return 'Enter a valid billing address';
        }

        return '';

      default:
        return '';
    }
  }
}
