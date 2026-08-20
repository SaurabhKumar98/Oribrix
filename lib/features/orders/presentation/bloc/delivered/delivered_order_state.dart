import 'package:equatable/equatable.dart';
import 'package:housizy/features/orders/domain/models/delivered/delivered_order_response_model.dart';

class DeliveredOrderState extends Equatable {
  final bool loading;
  final DeliveredOrderData? order;

  final bool isSubmitting;
  final bool isSubmitSuccess;
  final String errorMessage;

  final Map<String, int> ratings;

  final Map<String, String> comments;

  const DeliveredOrderState({
    this.loading = false,
    this.order,
    this.isSubmitting = false,
    this.isSubmitSuccess = false,
    this.errorMessage = '',

    this.ratings = const {},
    this.comments = const {},
  });

  DeliveredOrderState copyWith({
    bool? loading,
    DeliveredOrderData? order,
    bool? isSubmitting,
    bool? isSubmitSuccess,
    String? errorMessage,

    Map<String, int>? ratings,
    Map<String, String>? comments,
    bool clearError = false,
  }) {
    return DeliveredOrderState(
      loading: loading ?? this.loading,
      order: order ?? this.order,

      isSubmitSuccess: isSubmitSuccess ?? this.isSubmitSuccess,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      ratings: ratings ?? this.ratings,
      comments: comments ?? this.comments,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    order,
    isSubmitting,
    isSubmitSuccess,
    errorMessage,
    ratings,
    comments,
  ];
}
