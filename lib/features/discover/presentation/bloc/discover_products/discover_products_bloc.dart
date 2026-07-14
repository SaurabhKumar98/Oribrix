import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';

class DiscoverProductsBloc
    extends Bloc<DiscoverProductsEvent, DiscoverProductsState> {
  final DiscoverProductsRepository repository;

  DiscoverProductsBloc(this.repository)
      : super(const DiscoverProductsState()) {
    on<DiscoverSubCategoriesLoaded>(_onSubCategoriesLoaded);
    on<DiscoverProductsLoaded>(_onProductsLoaded);
    on<DiscoverSubCategorySelected>(_onSubCategorySelected);
  }

  Future<void> _onSubCategoriesLoaded(
    DiscoverSubCategoriesLoaded event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    emit(
      state.copyWith(
        loadingSubCategories: true,
        errorMessage: null,
      ),
    );

    try {
      final response = await repository.getSubCategories(
        categoryId: event.categoryId,
      );

      emit(
        state.copyWith(
          loadingSubCategories: false,
          subCategories: response.data.subCategories,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loadingSubCategories: false,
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
        errorMessage: null,
      ),
    );

    try {
      final response = await repository.getProducts(
        subCategoryId: event.subCategoryId,
      );

      emit(
        state.copyWith(
          loadingProducts: false,
          products: response.data.products,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loadingProducts: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSubCategorySelected(
    DiscoverSubCategorySelected event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedSubCategoryIndex: event.selectedIndex,
      ),
    );

    add(
      DiscoverProductsLoaded(
        subCategoryId: event.subCategoryId,
      ),
    );
  }
}