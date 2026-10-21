import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  final DiscoverRepository discoverRepository;

  DiscoverBloc(this.discoverRepository) : super(const DiscoverState()) {
    on<DiscoverInitialLoaded>(_onInitialLoaded);
    on<DiscoverCategorySelected>(_onCategorySelected);
    on<DiscoverRightLoaded>(_onRightLoaded);
    on<DiscoverRightItemSelected>(_onRightItemSelected);
    on<DiscoverSearchChanged>(_onSearchChanged);
    on<DiscoverLoadMoreLeft>(_onLoadMoreLeft);
    on<DiscoverLoadMoreRight>(_onLoadMoreRight);
    on<DiscoverRightItemCountUpdated>(_onRightItemCountUpdated);
  }

  Future<void> _onInitialLoaded(
    DiscoverInitialLoaded event,
    Emitter<DiscoverState> emit,
  ) async {
    emit(
      state.copyWith(
        status: DiscoverStatus.loading,
        categories: const [],
        selectedIndex: -1,
        leftPage: 1,
        leftHasMore: true,
        leftPaginationLoading: false,

        rightItems: const [],
        rightSelectedIndex: -1,
        rightCategoryId: null,
        rightPage: 1,
        rightHasMore: true,
        rightLoading: false,

        errorMessage: null,
      ),
    );

    try {
      final response = await discoverRepository.getDiscoverData(page: 1);

      final categories = response.data.categories;
      final pagination = response.data.pagination;

      final firstCategory = categories.isNotEmpty ? categories.first : null;

      emit(
        state.copyWith(
          status: DiscoverStatus.success,
          categories: categories,
          selectedIndex: categories.isEmpty ? -1 : 0,

          leftPage: pagination.page,
          leftHasMore: pagination.page < pagination.totalPages,
          leftPaginationLoading: false,

          rightCategoryId: firstCategory?.id,
          errorMessage: null,
        ),
      );

      if (firstCategory != null) {
        add(DiscoverRightLoaded(categoryId: firstCategory.id));
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.failure,
          errorMessage: e.toString(),
          leftPaginationLoading: false,
          rightLoading: false,
        ),
      );
    }
  }

  void _onCategorySelected(
    DiscoverCategorySelected event,
    Emitter<DiscoverState> emit,
  ) {
    if (event.index < 0 || event.index >= state.categories.length) {
      return;
    }

    final category = state.categories[event.index];

    emit(
      state.copyWith(
        selectedIndex: event.index,
        rightItems: const [],
        rightSelectedIndex: -1,
        rightCategoryId: category.id,
        rightPage: 1,
        rightHasMore: true,
        rightPaginationLoading: false,
        rightLoading: true,

        errorMessage: null,
      ),
    );

    add(DiscoverRightLoaded(categoryId: category.id));
  }

 Future<void> _onRightLoaded(
  DiscoverRightLoaded event,
  Emitter<DiscoverState> emit,
) async {
  emit(
    state.copyWith(
      rightLoading: true,
      rightItems: const [],
      rightSelectedIndex: -1,
      rightCategoryId: event.categoryId,
      rightPage: 1,
      rightHasMore: true,
      rightPaginationLoading: false,
      errorMessage: null,
    ),
  );

  final hasFilters =
      (event.brands?.isNotEmpty ?? false) ||
      event.minPrice != null ||
      event.maxPrice != null ||
      event.rating != null ||
      event.expressDelivery == true;

  try {
    final response = await discoverRepository.getProducts(
      categoryId: event.categoryId,
      brands: event.brands,
      minPrice: event.minPrice,
      maxPrice: event.maxPrice,
      rating: event.rating,
      isExpressDelivery: event.expressDelivery,
      page: 1,
    );

    final items = response.data.products;
    final pagination = response.data.pagination;

    emit(
      state.copyWith(
        rightLoading: false,
        rightItems: items,
        rightSelectedIndex: items.isEmpty ? -1 : 0,
        rightCategoryId: event.categoryId,
        rightPage: pagination.page,
        rightHasMore: pagination.page < pagination.totalPages,
        rightPaginationLoading: false,
        // Keep the full brand list while filtering, so the sheet doesn't
        // shrink to only the brands that matched the current filters.
        brands: hasFilters ? state.brands : response.data.brands,
        errorMessage: null,
      ),
    );
  } catch (e) {
    emit(
      state.copyWith(
        rightLoading: false,
        rightPaginationLoading: false,
        errorMessage: e.toString(),
      ),
    );
  }
}
  void _onRightItemSelected(
    DiscoverRightItemSelected event,
    Emitter<DiscoverState> emit,
  ) {
    if (event.index < 0 || event.index >= state.rightItems.length) {
      return;
    }

    emit(state.copyWith(rightSelectedIndex: event.index, errorMessage: null));
  }

  Future<void> _onSearchChanged(
    DiscoverSearchChanged event,
    Emitter<DiscoverState> emit,
  ) async {
    final query = event.query.trim();

    emit(
      state.copyWith(
        searchQuery: query,
        searchStatus: DiscoverSearchStatus.searching,

        categories: const [],
        selectedIndex: -1,

        leftPage: 1,
        leftHasMore: true,
        leftPaginationLoading: false,

        rightItems: const [],
        rightSelectedIndex: -1,
        rightCategoryId: null,
        rightPage: 1,
        rightHasMore: true,
        rightLoading: false,
        rightPaginationLoading: false,

        errorMessage: null,
      ),
    );

    try {
      final response = await discoverRepository.getDiscoverData(
        name: query.isNotEmpty ? query : null,
        page: 1,
      );

      final categories = response.data.categories;
      final pagination = response.data.pagination;

      final firstCategory = categories.isNotEmpty ? categories.first : null;

      emit(
        state.copyWith(
          status: DiscoverStatus.success,
          searchStatus: DiscoverSearchStatus.idle,

          categories: categories,
          selectedIndex: categories.isEmpty ? -1 : 0,

          leftPage: pagination.page,
          leftHasMore: pagination.page < pagination.totalPages,
          leftPaginationLoading: false,

          rightCategoryId: firstCategory?.id,
          errorMessage: null,
        ),
      );

      if (firstCategory != null) {
        add(DiscoverRightLoaded(categoryId: firstCategory.id));
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.failure,
          searchStatus: DiscoverSearchStatus.idle,
          leftPaginationLoading: false,
          rightLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMoreLeft(
    DiscoverLoadMoreLeft event,
    Emitter<DiscoverState> emit,
  ) async {
    if (state.leftPaginationLoading || !state.leftHasMore) {
      return;
    }

    final nextPage = state.leftPage + 1;

    emit(state.copyWith(leftPaginationLoading: true));

    try {
      final response = await discoverRepository.getDiscoverData(
        page: nextPage,
        name: state.searchQuery.trim().isNotEmpty
            ? state.searchQuery.trim()
            : null,
      );

      final newCategories = response.data.categories;
      final pagination = response.data.pagination;

      emit(
        state.copyWith(
          categories: [...state.categories, ...newCategories],
          leftPage: pagination.page,
          leftHasMore: pagination.page < pagination.totalPages,
          leftPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          leftPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMoreRight(
    DiscoverLoadMoreRight event,
    Emitter<DiscoverState> emit,
  ) async {
    if (state.rightPaginationLoading || !state.rightHasMore) {
      return;
    }

    final nextPage = state.rightPage + 1;

    emit(state.copyWith(rightPaginationLoading: true));

    try {
   final response = await discoverRepository.getProducts(
  categoryId: event.categoryId,
  brands: event.brands,
  minPrice: event.minPrice,
  maxPrice: event.maxPrice,
  rating: event.rating,
  isExpressDelivery: event.expressDelivery,
  page: nextPage,
);

      final newItems = response.data.products;
      final pagination = response.data.pagination;

      emit(
        state.copyWith(
          rightItems: [...state.rightItems, ...newItems],
          rightPage: pagination.page,
          rightHasMore: pagination.page < pagination.totalPages,
          rightPaginationLoading: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          rightPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onRightItemCountUpdated(
    DiscoverRightItemCountUpdated event,
    Emitter<DiscoverState> emit,
  ) {
    final updatedItems = state.rightItems.map((product) {
      if (product.productId != event.productId) {
        return product;
      }

      return product.copyWith(itemCount: event.itemCount);
    }).toList();

    emit(state.copyWith(rightItems: updatedItems));
  }
}
