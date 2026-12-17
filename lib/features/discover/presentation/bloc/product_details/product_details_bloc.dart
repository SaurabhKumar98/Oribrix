import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/navigator_key.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_cubit.dart';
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

    on<BrandWiseProductsInitialLoaded>(_onBrandWiseProductsLoaded);
    on<BrandWiseProductsLoadMore>(_onBrandWiseProductsLoadMore);
    on<ProductBrandWiseSearchChanged>(_onBrandWiseSearchChanged);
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

    if (!GuestAccess.isSignedIn) {
      PendingCart.remember(productId: state.productId, quantity: quantity);
      final ctx = navigatorKey.currentContext;
      final signedIn = ctx != null && await requireAccount(ctx);
      if (isClosed) return;
      if (!signedIn) {
        PendingCart.clear();
        emit(state.copyWith(cartLoading: false));
        return;
      }
      try {
        final response = await repository.getProductDetails(state.productId);
        emit(state.copyWith(cartLoading: false, product: response.data));
        cartCubit.setCartCount(response.data?.cartCount ?? 0);
      } catch (e) {
        emit(state.copyWith(cartLoading: false, errorMessage: e.toString()));
      }
      return;
    }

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

  Future<void> _onBrandWiseProductsLoaded(
    BrandWiseProductsInitialLoaded event,
    Emitter<ProductDetailsState> emit,
  ) async {
    final search = state.searchQuery.trim();

    emit(
      state.copyWith(
        brandWiseProductsLoading: true,
        clearBrandWiseProducts: true,
        brandWiseProductsPage: 1,
        hasbrandWiseProductsMore: true,
        isBrandWiseProductsPaginationLoading: false,
        errorMessage: null,
      ),
    );

    try {
      final response = await repository.getProductsByBrand(
        brandId: event.brandId,
        page: 1,
        search: search.isEmpty ? null : search,
      );

      final data = response.data;
      final pagination = data.pagination;

      emit(
        state.copyWith(
          brandWiseProductsLoading: false,
          brandWiseProductData: data.products,
          brandWiseProductsPage: pagination.page,
          hasbrandWiseProductsMore: pagination.page < pagination.totalPages,
          isBrandWiseProductsPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          brandWiseProductsLoading: false,
          isBrandWiseProductsPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onBrandWiseProductsLoadMore(
    BrandWiseProductsLoadMore event,
    Emitter<ProductDetailsState> emit,
  ) async {
    if (state.isBrandWiseProductsPaginationLoading) {
      return;
    }

    if (!state.hasbrandWiseProductsMore) {
      return;
    }

    final nextPage = state.brandWiseProductsPage + 1;

    final search = state.searchQuery.trim();

    emit(state.copyWith(isBrandWiseProductsPaginationLoading: true));

    try {
      final response = await repository.getProductsByBrand(
        brandId: event.brandId,
        page: nextPage,
        search: search.isEmpty ? null : search,
      );

      final data = response.data;
      final pagination = data.pagination;

      emit(
        state.copyWith(
          brandWiseProductData: [
            ...state.brandWiseProductsData,
            ...data.products,
          ],
          brandWiseProductsPage: pagination.page,
          hasbrandWiseProductsMore: pagination.page < pagination.totalPages,
          isBrandWiseProductsPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isBrandWiseProductsPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onBrandWiseSearchChanged(
    ProductBrandWiseSearchChanged event,
    Emitter<ProductDetailsState> emit,
  ) async {
    final search = event.query.trim();

    emit(
      state.copyWith(
        searchQuery: search,
        brandWiseProductsLoading: true,
        clearBrandWiseProducts: true,
        brandWiseProductsPage: 1,
        hasbrandWiseProductsMore: true,
        isBrandWiseProductsPaginationLoading: false,
        errorMessage: null,
      ),
    );

    try {
      final response = await repository.getProductsByBrand(
        brandId: event.brandId,
        page: 1,
        search: search.isEmpty ? null : search,
      );

      final data = response.data;
      final pagination = data.pagination;

      emit(
        state.copyWith(
          searchQuery: search,
          brandWiseProductsLoading: false,
          brandWiseProductData: data.products,
          brandWiseProductsPage: pagination.page,
          hasbrandWiseProductsMore: pagination.page < pagination.totalPages,
          isBrandWiseProductsPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          searchQuery: search,
          brandWiseProductsLoading: false,
          isBrandWiseProductsPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
