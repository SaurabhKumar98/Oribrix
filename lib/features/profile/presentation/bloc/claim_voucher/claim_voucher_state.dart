import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_vouchers_response_model.dart';

class ClaimVoucherState extends Equatable {
  final File? selectedImage;

  final bool isLoading;

  final bool isSubmitting;

  final List<ApprovedVoucherModel> approvedVouchers;

  final String? errorMessage;

  final String? successMessage;

  const ClaimVoucherState({
    this.selectedImage,
    this.isLoading = false,
    this.isSubmitting = false,
    this.approvedVouchers = const [],
    this.errorMessage,
    this.successMessage,
  });

  bool get canSubmit => selectedImage != null && !isSubmitting;

  ClaimVoucherState copyWith({
    File? selectedImage,
    bool removeImage = false,
    bool? isLoading,
    bool? isSubmitting,
    List<ApprovedVoucherModel>? approvedVouchers,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ClaimVoucherState(
      selectedImage: removeImage ? null : selectedImage ?? this.selectedImage,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      approvedVouchers: approvedVouchers ?? this.approvedVouchers,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    selectedImage,
    isLoading,
    isSubmitting,
    approvedVouchers,
    errorMessage,
    successMessage,
  ];
}
