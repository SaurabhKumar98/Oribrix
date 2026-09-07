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

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const ClaimVoucherState({
    this.selectedImage,
    this.isLoading = false,
    this.isSubmitting = false,
    this.approvedVouchers = const [],
    this.errorMessage,
    this.successMessage,
    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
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

    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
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

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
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
    page,
    hasMore,
    isPaginationLoading,
  ];
}
