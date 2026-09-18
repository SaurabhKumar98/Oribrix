import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/cart/domain/models/cart_summary_model.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_cubit.dart';

class CartSummaryState {
  const CartSummaryState({this.isLoading = false, this.data});

  final bool isLoading;
  final CartSummaryModel? data;

  int get productCount => data?.productCount ?? 0;

  double get subTotal => data?.subTotal ?? 0;
}

class CartSummaryInitial extends CartSummaryState {
  const CartSummaryInitial();
}

class CartSummaryCubit extends Cubit<CartSummaryState> {
  CartSummaryCubit(this._repository, this._cartCubit)
    : super(const CartSummaryInitial());

  final CartRepository _repository;
  final CartCubit _cartCubit;

  Future<void> getCartSummary() async {
    try {
      emit(CartSummaryState(isLoading: true, data: state.data));

      final result = await _repository.getCartSummary();

      print(
        'CART SUMMARY RESULT => '
        'count: ${result.productCount}, '
        'subtotal: ${result.subTotal}',
      );

      _cartCubit.setCartCount(result.productCount);

      emit(CartSummaryState(isLoading: false, data: result));

      print(
        'CART SUMMARY STATE => '
        'count: ${state.productCount}, '
        'subtotal: ${state.subTotal}',
      );
    } catch (e) {
      print('CART SUMMARY ERROR => $e');

      emit(CartSummaryState(isLoading: false, data: state.data));
    }
  }

  Future<void> refresh() async {
    await getCartSummary();
  }
}
