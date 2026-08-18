import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_history_response_model.dart';

class ReturnClaimState extends Equatable {
  final String selectedClaimType;
  final String description;
  final int returnQuantity;

  final List<File> selectedImages;

  final bool isSubmitting;
  final bool isSubmitted;
  final String? errorMessage;

  final List<ReturnHistoryModel> returnHistory;

  final bool isHistoryLoading;

  final String? historyErrorMessage;

  const ReturnClaimState({
    this.selectedClaimType = 'Return',
    this.description = '',
    this.returnQuantity = 1,
    this.selectedImages = const [],
    this.isSubmitting = false,
    this.isSubmitted = false,
    this.returnHistory = const [],
    this.isHistoryLoading = false,
    this.historyErrorMessage,
    this.errorMessage,
  });

  ReturnClaimState copyWith({
    String? selectedClaimType,
    String? description,
    int? returnQuantity,
    List<File>? selectedImages,
    bool? isSubmitting,
    bool? isSubmitted,
    List<ReturnHistoryModel>? returnHistory,
    bool? isHistoryLoading,
    String? historyErrorMessage,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReturnClaimState(
      selectedClaimType: selectedClaimType ?? this.selectedClaimType,
      description: description ?? this.description,
      returnQuantity: returnQuantity ?? this.returnQuantity,
      selectedImages: selectedImages ?? this.selectedImages,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      returnHistory: returnHistory ?? this.returnHistory,
      isHistoryLoading: isHistoryLoading ?? this.isHistoryLoading,
      historyErrorMessage: historyErrorMessage ?? this.historyErrorMessage,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    selectedClaimType,
    description,
    returnQuantity,
    selectedImages,
    isSubmitting,
    isSubmitted,
    returnHistory,
    isHistoryLoading,
    historyErrorMessage,
    errorMessage,
  ];
}
