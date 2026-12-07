import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/domain/utils/cart_quantity_map.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  final DiscoverRepository discoverRepository;
  final CartRepository cartRepository;

  static const int _limit = 20;

  DiscoverBloc(this.discoverRepository, this.cartRepository)
      : super(const DiscoverState()) {
    on<DiscoverInitialLoaded>(_onInitialLoaded);
    on<DiscoverCategorySelected>(_onCategorySelected);
    on<DiscoverRightLoaded>(_onRightLoaded);
    on<DiscoverRightItemSelected>(_onRightItemSelected);
    on<DiscoverLoadMoreLeft>(_onLoadMoreLeft);
    on<DiscoverLoadMoreRight>(_onLoadMoreRight);
    on<DiscoverRightItemCountUpdated>(_onRightItemCountUpdated);
    on<DiscoverCartQuantitiesSynced>(_onCartQuantitiesSynced);
  }

  String _categoryName(String categoryId) {
    for (final c in state.categories) {
      if (c.id == categoryId) {
        return c.name;
      }
    }
    return '';
  }

List<String> _brandNames(List<String>? selected) {
  final names = <String>[];
  for (final value in selected ?? const <String>[]) {
    var name = value;
    for (final b in state.brands) {
      if (b.brandId == value) {
        name = b.brandName;
        break;
      }
    }
    names.add(name);
  }
  return names;
}
  bool _hasFilters({
    List<String>? brands,
    int? minPrice,
    int? maxPrice,
    int? rating,
    bool? express,
    String? search,
    String? sortBy,
  }) {
    return (brands?.isNotEmpty ?? false) ||
        minPrice != null ||
        maxPrice != null ||
        rating != null ||
        express == true ||
        (search?.trim().isNotEmpty ?? false) ||
        (sortBy?.isNotEmpty ?? false);
  }

  Future<void> _onInitialLoaded(
    DiscoverInitialLoaded event,
    Emitter<DiscoverState> emit,
  ) async {
    if (!event.isRefresh) {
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
    } else {
      emit(state.copyWith(errorMessage: null));
    }

    try {
      final response = await discoverRepository.getDiscoverData(page: 1);

      final categories = response.data.categories;
      final pagination = response.data.pagination;

      // Keep current category on refresh when it still exists.
      int selectedIndex = 0;
      if (event.isRefresh &&
          state.rightCategoryId != null &&
          categories.isNotEmpty) {
        final existing = categories.indexWhere(
          (c) => c.id == state.rightCategoryId,
        );
        selectedIndex = existing >= 0 ? existing : 0;
      } else {
        selectedIndex = categories.isEmpty ? -1 : 0;
      }

      final selectedCategory =
          selectedIndex >= 0 && selectedIndex < categories.length
          ? categories[selectedIndex]
          : null;

      emit(
        state.copyWith(
          status: DiscoverStatus.success,
          categories: categories,
          selectedIndex: selectedIndex,
          leftPage: pagination.page,
          leftHasMore: _computeLeftHasMore(
            pagination: pagination,
            loadedCount: categories.length,
            pageItemCount: categories.length,
          ),
          leftPaginationLoading: false,
          rightCategoryId: selectedCategory?.id,
          errorMessage: null,
          revision: state.revision + 1,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.failure,
          errorMessage: e.toString(),
          leftPaginationLoading: false,
          rightLoading: false,
          revision: state.revision + 1,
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
  }

  Future<void> _onRightLoaded(
    DiscoverRightLoaded event,
    Emitter<DiscoverState> emit,
  ) async {
    // Pull-to-refresh keeps current products so only RefreshIndicator shows —
    // don't blank the list into a full-page CircularProgressIndicator.
    emit(
      state.copyWith(
        rightLoading: true,
        rightItems: event.isRefresh ? state.rightItems : const [],
        rightSelectedIndex: event.isRefresh ? state.rightSelectedIndex : -1,
        rightCategoryId: event.categoryId,
        rightPage: 1,
        rightHasMore: true,
        rightPaginationLoading: false,
        errorMessage: null,
      ),
    );

    final hasFilters = _hasFilters(
      brands: event.brands,
      minPrice: event.minPrice,
      maxPrice: event.maxPrice,
      rating: event.rating,
      express: event.expressDelivery,
      search: event.search,
      sortBy: event.sortBy,
    );

    try {
      final response = await discoverRepository.filterProducts(
        category: _categoryName(event.categoryId),
        categoryId: event.categoryId,
        brands: _brandNames(event.brands),
        brandIds: event.brands,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        rating: event.rating,
        express: event.expressDelivery,
        latitude: AppPreferences.getSelectedLatitude(),
        longitude: AppPreferences.getSelectedLongitude(),
        search: event.search,
        sortBy: event.sortBy,
        page: 1,
        limit: _limit,
      );

      final items = await _applyCartCounts(response.items);

      emit(
        state.copyWith(
          rightLoading: false,
          rightItems: items,
          rightSelectedIndex: items.isEmpty ? -1 : 0,
          rightCategoryId: event.categoryId,
          rightPage: 1,
          rightHasMore:
              response.items.length >= _limit &&
              response.items.length < response.total,
          rightPaginationLoading: false,
          brands: hasFilters ? state.brands : response.brands,
          errorMessage: null,
          revision: state.revision + 1,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          rightLoading: false,
          rightPaginationLoading: false,
          errorMessage: e.toString(),
          revision: state.revision + 1,
        ),
      );
    }
  }

  Future<List<DiscoverProductModel>> _applyCartCounts(
    List<DiscoverProductModel> items,
  ) async {
    if (items.isEmpty) return items;
    final counts = await fetchCartQuantityMap(cartRepository);
    if (counts == null) return items;
    return items
        .map((p) => p.copyWith(itemCount: counts[p.productId] ?? 0))
        .toList();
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
  bool _computeLeftHasMore({
    required PaginationModel pagination,
    required int loadedCount,
    required int pageItemCount,
  }) {
    if (pagination.totalPages > 0) {
      return pagination.page < pagination.totalPages;
    }
    if (pagination.total > 0) {
      return loadedCount < pagination.total;
    }
    // Fallback when API omits totals: a full page usually means more exists.
    return pageItemCount > 0 && pageItemCount >= pagination.limit;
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
      );

      final newCategories = response.data.categories;
      final pagination = response.data.pagination;

      final seen = state.categories.map((c) => c.id).toSet();
      final uniqueNew =
          newCategories.where((c) => seen.add(c.id)).toList(growable: false);
      final merged = [...state.categories, ...uniqueNew];

      emit(
        state.copyWith(
          categories: merged,
          leftPage: pagination.page > 0 ? pagination.page : nextPage,
          leftHasMore: uniqueNew.isEmpty
              ? false
              : _computeLeftHasMore(
                  pagination: pagination,
                  loadedCount: merged.length,
                  pageItemCount: newCategories.length,
                ),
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
    if (state.rightLoading ||
        state.rightPaginationLoading ||
        !state.rightHasMore) {
      return;
    }

    final nextPage = state.rightPage + 1;

    emit(state.copyWith(rightPaginationLoading: true));

    try {
      final response = await discoverRepository.filterProducts(
        category: _categoryName(event.categoryId),
        categoryId: event.categoryId,
        brands: _brandNames(event.brands),
        brandIds: event.brands,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        rating: event.rating,
        express: event.expressDelivery,
        latitude: AppPreferences.getSelectedLatitude(),
        longitude: AppPreferences.getSelectedLongitude(),
        search: event.search,
        sortBy: event.sortBy,
        page: nextPage,
        limit: _limit,
      );

      final pageItems = await _applyCartCounts(response.items);
      final merged = [...state.rightItems, ...pageItems];

      emit(
        state.copyWith(
          rightItems: merged,
          rightPage: nextPage,
          rightHasMore:
              response.items.length >= _limit && merged.length < response.total,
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

  Future<void> _onCartQuantitiesSynced(
    DiscoverCartQuantitiesSynced event,
    Emitter<DiscoverState> emit,
  ) async {
    if (state.rightItems.isEmpty) return;
    final items = await _applyCartCounts(state.rightItems);
    emit(state.copyWith(rightItems: items, revision: state.revision + 1));
  }
}