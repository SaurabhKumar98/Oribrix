import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/cart/domain/models/cart_item_model.dart';
import 'package:housizy/features/cart/domain/models/delivery_slot_model.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository repository;
  CartBloc(this.repository) : super(const CartState()) {
    on<CartInitialLoaded>(_onInitialLoaded);
    on<CartQuantityIncreased>(_onQuantityIncreased);
    on<CartQuantityDecreased>(_onQuantityDecreased);
    on<DeliverySlotChanged>(_onDeliverySlotChanged);
  }

  void _onInitialLoaded(CartInitialLoaded event, Emitter<CartState> emit) {
    emit(
      state.copyWith(
        cartItems: [
          const CartItemModel(
            id: 1,
            title: 'UltraTech PPC',
            subtitle: '43 Grade · 50kg',
            image: 'assets/images/cement.png',
            site: 'Site B-12',
            quantity: 50,
            price: '385',
          ),

          const CartItemModel(
            id: 2,
            title: 'TMT Steel Bar',
            subtitle: '12mm · 10m',
            image: 'assets/images/steel.png',
            site: 'Site B-12',
            quantity: 1,
            price: '56,200',
          ),

          const CartItemModel(
            id: 3,
            title: 'Red Bricks',
            subtitle: 'First Class · 500pcs',
            image: 'assets/images/bricks.png',
            site: 'Site A-04',
            quantity: 2,
            price: '6,550',
          ),
        ],
        deliverySlots: const [
          DeliverySlotModel(
            title: 'Express 60\nmin',
            subtitle: '+₹350',
            selected: true,
          ),

          DeliverySlotModel(title: 'Today 4–6 PM', subtitle: ''),

          DeliverySlotModel(title: 'Tomorrow', subtitle: ''),
        ],
      ),
    );
  }

  void _onQuantityIncreased(
    CartQuantityIncreased event,
    Emitter<CartState> emit,
  ) {
    final updated = state.cartItems.map((item) {
      if (item.id == event.id) {
        return item.copyWith(quantity: item.quantity + 1);
      }
      return item;
    }).toList();

    emit(state.copyWith(cartItems: updated));
  }

  void _onQuantityDecreased(
    CartQuantityDecreased event,
    Emitter<CartState> emit,
  ) {
    final updated = state.cartItems.map((item) {
      if (item.id == event.id && item.quantity > 1) {
        return item.copyWith(quantity: item.quantity - 1);
      }
      return item;
    }).toList();

    emit(state.copyWith(cartItems: updated));
  }

  void _onDeliverySlotChanged(
    DeliverySlotChanged event,
    Emitter<CartState> emit,
  ) {
    final updatedSlots = List.generate(state.deliverySlots.length, (index) {
      final slot = state.deliverySlots[index];

      return slot.copyWith(selected: index == event.index);
    });

    emit(state.copyWith(deliverySlots: updatedSlots));
  }
}
