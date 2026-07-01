import 'package:equatable/equatable.dart';
import 'package:housizy/features/cart/domain/models/cart_item_model.dart';
import 'package:housizy/features/cart/domain/models/delivery_slot_model.dart';

class CartState extends Equatable {
  final List<CartItemModel> cartItems;

  final List<DeliverySlotModel> deliverySlots;

  const CartState({this.cartItems = const [], this.deliverySlots = const []});

  CartState copyWith({
    List<CartItemModel>? cartItems,
    List<DeliverySlotModel>? deliverySlots,
  }) {
    return CartState(
      cartItems: cartItems ?? this.cartItems,
      deliverySlots: deliverySlots ?? this.deliverySlots,
    );
  }

  @override
  List<Object?> get props => [cartItems, deliverySlots];
}
