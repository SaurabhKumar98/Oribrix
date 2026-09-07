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

    errorMessage,
    successMessage,
    isSuccess,
  ];
}
