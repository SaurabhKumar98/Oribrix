import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductDetailsBloc
    extends Bloc<ProductDetailsEvent, ProductDetailsState> {
  final ProductDetailsRepository repository;

  ProductDetailsBloc(this.repository) : super(const ProductDetailsState()) {
    on<ProductDetailsLoaded>(_onLoaded);
    on<ProductQuantityChanged>(_onQuantityChanged);
    on<ProductImageChanged>(_onImageChanged);
    on<ProductTabChanged>(_onTabChanged);
    on<ProductAddToCartPressed>(_onAddToCart);
  }

  Future<void> _onLoaded(
    ProductDetailsLoaded event,
    Emitter<ProductDetailsState> emit,
  ) async {
    emit(state.copyWith(loading: true, errorMessage: null));

    try {
      final product = await repository.getProductDetails(event.productName);

      emit(state.copyWith(loading: false, product: product.data));
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _updateCart(
    int quantity,
    Emitter<ProductDetailsState> emit,
  ) async {
    emit(state.copyWith(cartLoading: true, errorMessage: null));
    try {
      final response = await repository.updateCart(
        request: UpdateCartRequestModel(
          vendorProductId: state.product!.listingId,
          quantity: quantity,
        ),
      );

      emit(
        state.copyWith(
          cartLoading: false,
          product: state.product!.copyWith(
            cartCount: response.data!.items
                .firstWhere(
                  (item) => item.cartItemId == state.product!.listingId,
                )
                .quantity,
          ),
        ),
      );
    } catch (e) {
      emit(state.copyWith(cartLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onAddToCart(
    ProductAddToCartPressed event,
    Emitter<ProductDetailsState> emit,
  ) async {
    await _updateCart(1, emit);
  }

  Future<void> _onQuantityChanged(
    ProductQuantityChanged event,
    Emitter<ProductDetailsState> emit,
  ) async {
    await _updateCart(event.quantity, emit);
  }

  void _onImageChanged(
    ProductImageChanged event,
    Emitter<ProductDetailsState> emit,
  ) {
    emit(state.copyWith(selectedImage: event.index));
  }

  void _onTabChanged(
    ProductTabChanged event,
    Emitter<ProductDetailsState> emit,
  ) {
    emit(state.copyWith(selectedTab: event.index));
  }
}
