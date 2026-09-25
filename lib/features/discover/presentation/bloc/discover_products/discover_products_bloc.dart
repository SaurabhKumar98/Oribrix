import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';

class DiscoverProductsBloc
    extends Bloc<DiscoverProductsEvent, DiscoverProductsState> {
  final DiscoverProductsRepository repository;

  DiscoverProductsBloc(this.repository) : super(const DiscoverProductsState()) {
    on<DiscoverSubCategoriesLoaded>(_onSubCategoriesLoaded);
    on<DiscoverSubCategoriesLoadMore>(_onSubCategoriesLoadMore);
    on<DiscoverProductsLoaded>(_onProductsLoaded);
    on<DiscoverSubCategorySelected>(_onSubCategorySelected);
    on<DiscoverProductsLoadMore>(_onProductsLoadMore);
    on<DiscoverProductItemCountUpdated>(_onProductItemCountUpdated);
  }

  Future<void> _onSubCategoriesLoaded(
    DiscoverSubCategoriesLoaded event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    emit(
      state.copyWith(
        loadingSubCategories: true,
        errorMessage: null,
        subCategoriesPage: 1,
        subCategoriesHasMore: false,
      ),
    );

    try {
      final response = await repository.getSubCategories(
        categoryId: event.categoryId,
        page: 1,
      );

      final data = response.data.subCategories;
      final pagination = response.data.pagination;

      emit(
        state.copyWith(
          loadingSubCategories: false,
          subCategories: data,
          subCategoriesPage: pagination.page,
          subCategoriesHasMore: pagination.page < pagination.totalPages,
          subCategoriesPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loadingSubCategories: false,
          subCategoriesPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSubCategoriesLoadMore(
    DiscoverSubCategoriesLoadMore event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    if (state.subCategoriesPaginationLoading || !state.subCategoriesHasMore) {
      return;
    }

    final nextPage = state.subCategoriesPage + 1;

    emit(state.copyWith(subCategoriesPaginationLoading: true));

    try {
      final response = await repository.getSubCategories(
        categoryId: event.categoryId,
        page: nextPage,
      );

      final data = response.data.subCategories;
      final pagination = response.data.pagination;

      emit(
        state.copyWith(
          subCategories: [...state.subCategories, ...data],
          subCategoriesPage: pagination.page,
          subCategoriesHasMore: pagination.page < pagination.totalPages,
          subCategoriesPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          subCategoriesPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onProductsLoaded(
    DiscoverProductsLoaded event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    emit(
      state.copyWith(
        loadingProducts: true,
        products: [],
        brands: [],
        productsPage: 1,
        productsHasMore: true,
        productsPaginationLoading: false,
        errorMessage: null,
      ),
    );

    try {
      final response = await repository.getProducts(
        categoryId: event.categoryId,
        subCategoryId: event.subCategoryId,
        brands: event.brands,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        rating: event.rating,
        isExpressDelivery: event.expressDelivery,
        page: 1,
      );

      final data = response.data;
      final pagination = data.pagination;

      emit(
        state.copyWith(
          loadingProducts: false,
          products: data.products,
          brands: data.brands,
          productsPage: pagination.page,
          productsHasMore: pagination.page < pagination.totalPages,
          productsPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loadingProducts: false,
          productsPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSubCategorySelected(
    DiscoverSubCategorySelected event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    emit(state.copyWith(selectedSubCategoryIndex: event.selectedIndex));

    add(
      DiscoverProductsLoaded(
        subCategoryId: event.subCategoryId,
        categoryId: event.categoryId,
        brands: event.brands,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        rating: event.rating,
        expressDelivery: event.expressDelivery,
      ),
    );
  }

  Future<void> _onProductsLoadMore(
    DiscoverProductsLoadMore event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    if (state.productsPaginationLoading) {
      return;
    }

    if (!state.productsHasMore) {
      return;
    }

    final nextPage = state.productsPage + 1;

    emit(state.copyWith(productsPaginationLoading: true));

    try {
      final response = await repository.getProducts(
        categoryId: event.categoryId,
        subCategoryId: event.subCategoryId,
        brands: event.brands,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        rating: event.rating,
        isExpressDelivery: event.expressDelivery,
        page: nextPage,
      );

      final data = response.data;
      final pagination = data.pagination;

      emit(
        state.copyWith(
          products: [...state.products, ...data.products],
          brands: [...state.brands, ...data.brands],
          productsPage: pagination.page,
          productsHasMore: pagination.page < pagination.totalPages,
          productsPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          productsPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onProductItemCountUpdated(
    DiscoverProductItemCountUpdated event,
    Emitter<DiscoverProductsState> emit,
  ) {
    final updatedProducts = state.products.map((product) {
      if (product.productId != event.productId) {
        return product;
      }

      return product.copyWith(itemCount: event.itemCount);
    }).toList();

    emit(state.copyWith(products: updatedProducts));
  }
}
