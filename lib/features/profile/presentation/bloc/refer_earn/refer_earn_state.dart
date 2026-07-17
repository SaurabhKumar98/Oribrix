import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';

class ReferEarnState extends Equatable {
  final bool isLoading;

  final ReferralResponseModel? data;

  final bool copied;

  final String? errorMessage;

  final String? successMessage;

  const ReferEarnState({
    this.isLoading = false,
    this.data,
    this.copied = false,
    this.errorMessage,
    this.successMessage,
  });

  ReferralData? get referral => data?.data;

  ReferEarnState copyWith({
    bool? isLoading,
    ReferralResponseModel? data,
    bool? copied,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ReferEarnState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      copied: copied ?? this.copied,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    data,
    copied,
    errorMessage,
    successMessage,
  ];
}
