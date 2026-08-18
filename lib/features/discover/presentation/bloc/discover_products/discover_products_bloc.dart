import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';

class DiscoverProductsBloc
    extends Bloc<DiscoverProductsEvent, DiscoverProductsState> {
  final DiscoverProductsRepository repository;

  DiscoverProductsBloc(this.repository) : super(const DiscoverProductsState()) {
    on<DiscoverSubCategoriesLoaded>(_onSubCategoriesLoaded);
    on<DiscoverProductsLoaded>(_onProductsLoaded);
    on<DiscoverSubCategorySelected>(_onSubCategorySelected);
    on<DiscoverProductsLoadMore>(_onProductsLoadMore);
  }

  Future<void> _onSubCategoriesLoaded(
    DiscoverSubCategoriesLoaded event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    emit(state.copyWith(loadingSubCategories: true, errorMessage: null));

    try {
      final response = await repository.getSubCategories(
        categoryId: event.categoryId,
        page: 1,
      );

      emit(
        state.copyWith(
          loadingSubCategories: false,
          subCategories: response.data.subCategories,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(loadingSubCategories: false, errorMessage: e.toString()),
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
        page: 1,
        hasMore: true,
        isPaginationLoading: false,
        errorMessage: null,
      ),
    );

    try {
      final response = await repository.getProducts(
        categoryId: event.categoryId,
        subCategoryId: event.subCategoryId,
        page: 1,
      );

      final data = response.data;
      final pagination = data.pagination;

      emit(
        state.copyWith(
          loadingProducts: false,
          products: data.products,
          page: pagination.page,
          hasMore: pagination.page < pagination.totalPages,
          isPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loadingProducts: false,
          isPaginationLoading: false,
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
      ),
    );
  }

  Future<void> _onProductsLoadMore(
    DiscoverProductsLoadMore event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    // Prevent duplicate API calls
    if (state.isPaginationLoading) {
      return;
    }

    // No more pages
    if (!state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    emit(state.copyWith(isPaginationLoading: true));

    try {
      final response = await repository.getProducts(
        categoryId: event.categoryId,
        subCategoryId: event.subCategoryId,
        page: nextPage,
      );

      final data = response.data;
      final pagination = data.pagination;

      emit(
        state.copyWith(
          products: [...state.products, ...data.products],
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
