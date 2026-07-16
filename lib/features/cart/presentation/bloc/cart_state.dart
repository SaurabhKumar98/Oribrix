import 'package:equatable/equatable.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/domain/models/delivery_slot_model.dart';

class CartState extends Equatable {
  final bool loading;
final String? updatingCartItemId;  final CartDataModel? cart;
  final List<DeliverySlotModel> deliverySlots;
  final String? errorMessage;

const CartState({
  this.loading = false,
  this.updatingCartItemId,
  this.cart,
  this.deliverySlots = const [],
  this.errorMessage,
});

  CartState copyWith({
  bool? loading,
  String? updatingCartItemId,
  bool clearUpdatingCartItem = false,
  CartDataModel? cart,
  List<DeliverySlotModel>? deliverySlots,
  String? errorMessage,
  bool clearError = false,
}) {
  return CartState(
    loading: loading ?? this.loading,
    updatingCartItemId: clearUpdatingCartItem
        ? null
        : (updatingCartItemId ?? this.updatingCartItemId),
    cart: cart ?? this.cart,
    deliverySlots: deliverySlots ?? this.deliverySlots,
    errorMessage: clearError
        ? null
        : (errorMessage ?? this.errorMessage),
  );
}

@override
List<Object?> get props => [
  loading,
  updatingCartItemId,
  cart,
  deliverySlots,
  errorMessage,
];
}