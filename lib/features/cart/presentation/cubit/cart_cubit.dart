import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<int> {
  CartCubit() : super(0);

  void setCartCount(int count) {
    emit(count);
  }

  void addToCart() {
    emit(state + 1);
  }

  void removeFromCart() {
    if (state > 0) {
      emit(state - 1);
    }
  }

  void clearCart() {
    emit(0);
  }
}
