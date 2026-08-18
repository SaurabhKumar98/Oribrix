import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/widget/app_cart_button.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductDetailsBloc
    extends Bloc<ProductDetailsEvent, ProductDetailsState> {
  final ProductDetailsRepository repository;
  final CartCubit cartCubit;

  ProductDetailsBloc(this.repository, this.cartCubit)
    : super(const ProductDetailsState()) {
    on<ProductDetailsLoaded>(_onLoaded);
    on<ProductAddToCartPressed>(_onAddToCart);
    on<ProductQuantityChanged>(_onQuantityChanged);
    on<ProductImageChanged>(_onImageChanged);
    on<ProductTabChanged>(_onTabChanged);

    on<ProductReviewsLoaded>(_onProductReviewsLoaded);
    on<ProductReviewsLoadMore>(_onProductReviewsLoadMore);
  }

  Future<void> _onLoaded(
    ProductDetailsLoaded event,
    Emitter<ProductDetailsState> emit,
  ) async {
    emit(state.copyWith(loading: true, productId: event.productId));

    try {
      final response = await repository.getProductDetails(event.productId);

      emit(
        state.copyWith(
          loading: false,
          product: response.data,
          productId: event.productId,
        ),
      );
      cartCubit.setCartCount(response.data?.cartCount ?? 0);
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _updateCart(
    int quantity,
    Emitter<ProductDetailsState> emit,
  ) async {
    if (state.cartLoading) return;

    emit(state.copyWith(cartLoading: true));

    try {
      await repository.updateCart(
        request: UpdateCartRequestModel(
          productId: state.productId,
          quantity: quantity,
        ),
      );

      final response = await repository.getProductDetails(state.productId);

      emit(state.copyWith(cartLoading: false, product: response.data));
      cartCubit.setCartCount(response.data?.cartCount ?? 0);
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
    final qty = event.quantity < 0 ? 0 : event.quantity;
    await _updateCart(qty, emit);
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

  Future<void> _onProductReviewsLoaded(
    ProductReviewsLoaded event,
    Emitter<ProductDetailsState> emit,
  ) async {
    emit(
      state.copyWith(
        reviewsLoading: true,
        reviews: [],
        page: 1,
        hasMore: true,
        isPaginationLoading: false,
        errorMessage: null,
      ),
    );

    try {
      final response = await repository.getProductReviews(
        productId: event.productId,
        page: 1,
      );

      final data = response.data;

      if (data == null) {
        emit(
          state.copyWith(
            reviewsLoading: false,
            reviews: [],
            hasMore: false,
            isPaginationLoading: false,
          ),
        );

        return;
      }

      final pagination = data.pagination;

      emit(
        state.copyWith(
          reviewsLoading: false,
          reviews: data.reviews,
          page: pagination.page,
          hasMore: pagination.page < pagination.totalPages,
          isPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          reviewsLoading: false,
          isPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onProductReviewsLoadMore(
    ProductReviewsLoadMore event,
    Emitter<ProductDetailsState> emit,
  ) async {
    if (state.isPaginationLoading) {
      return;
    }

    if (!state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    emit(state.copyWith(isPaginationLoading: true));

    try {
      final response = await repository.getProductReviews(
        productId: event.productId,
        page: nextPage,
      );

      final data = response.data;

      if (data == null) {
        emit(state.copyWith(isPaginationLoading: false, hasMore: false));

        return;
      }

      final pagination = data.pagination;

      emit(
        state.copyWith(
          reviews: [...state.reviews, ...data.reviews],
          page: pagination.page,
          hasMore: pagination.page < pagination.totalPages,
          isPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(isPaginationLoading: false, errorMessage: e.toString()),
      );
    }
  }
}
