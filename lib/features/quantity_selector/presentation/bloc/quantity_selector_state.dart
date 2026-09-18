import 'package:equatable/equatable.dart';

class QuantitySelectorState extends Equatable {
  final bool isLoading;
  final String? errorMessage;

  final String? productId;

  final int quantity;

  final int itemCount;

  const QuantitySelectorState({
    this.isLoading = false,
    this.errorMessage,
    this.productId,
    this.quantity = 0,
    this.itemCount = 0,
  });

  QuantitySelectorState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? productId,
    int? quantity,
    int? itemCount,
    bool clearError = false,
  }) {
    return QuantitySelectorState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      itemCount: itemCount ?? this.itemCount,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    errorMessage,
    productId,
    quantity,
    itemCount,
  ];
}
