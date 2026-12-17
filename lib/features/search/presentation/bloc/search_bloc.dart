import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/models/rmc_pagination.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';
import 'package:housizy/features/search/domain/repository/search_repository.dart';
import 'package:housizy/features/search/presentation/bloc/search_event.dart';
import 'package:housizy/features/search/presentation/bloc/search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchRepository repository;

  SearchBloc(this.repository) : super(const SearchState()) {
    on<SearchInitialLoaded>(_onInitialLoaded);
    on<SearchProductsRequested>(_onSearchProductsRequested);
    on<ClearSearchHistoryRequested>(_onClearSearchHistoryRequested);
    on<SearchResultsLoadMore>(_onLoadMore);
  }

  Future<void> _onInitialLoaded(
    SearchInitialLoaded event,
    Emitter<SearchState> emit,
  ) async {
    if (!GuestAccess.isSignedIn) {
      emit(
        state.copyWith(
          loading: false,
          recentSearches: const [],
          products: const [],
          lastSearchProducts: const [],
          clearLastSearch: true,
          clearError: true,
        ),
      );
      return;
    }

    emit(state.copyWith(loading: true, clearError: true));

    try {
      final response = await repository.getSearchProducts(query: '');

      final data = response.data;

      emit(
        state.copyWith(
          loading: false,
          recentSearches: data?.recentSearches ?? const [],
          products: data?.products ?? const [],
          lastSearch: data?.lastSearch,
          lastSearchProducts: data?.lastSearchProducts ?? const [],
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onSearchProductsRequested(
    SearchProductsRequested event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(
        state.copyWith(
          searching: false,
          products: const [],
          activeQuery: '',
          productPagination: const RmcPagination(),
          isProductsLoadingMore: false,
          rmcListings: const [],
          rmcPagination: const RmcPagination(),
          isRmcLoadingMore: false,
          clearError: true,
        ),
      );

      return;
    }

    emit(
      state.copyWith(
        searching: true,
        activeQuery: query,
        productPagination: const RmcPagination(),
        isProductsLoadingMore: false,
        rmcListings: const [],
        rmcPagination: const RmcPagination(),
        isRmcLoadingMore: false,
        clearError: true,
      ),
    );

    try {
      final response = await repository.getSearchProducts(query: query);

      final data = response.data;

      emit(
        state.copyWith(
          searching: false,
          recentSearches: data?.recentSearches ?? const [],
          products: data?.products ?? const [],
          lastSearch: data?.lastSearch,
          lastSearchProducts: data?.lastSearchProducts ?? const [],
          activeQuery: query,
          productPagination: data?.pagination ?? const RmcPagination(),
          rmcListings: data?.rmcListings.listings ?? const [],
          rmcPagination: data?.rmcListings.pagination ?? const RmcPagination(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(searching: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadMore(
    SearchResultsLoadMore event,
    Emitter<SearchState> emit,
  ) async {
    final query = state.activeQuery.trim();
    final productsHaveMore = rmcHasMore(
      pagination: state.productPagination,
      itemCount: state.products.length,
    );
    final listingsHaveMore = rmcHasMore(
      pagination: state.rmcPagination,
      itemCount: state.rmcListings.length,
    );
    if (query.isEmpty ||
        state.searching ||
        state.isProductsLoadingMore ||
        state.isRmcLoadingMore ||
        (!productsHaveMore && !listingsHaveMore)) {
      return;
    }

    final requestedPage = _nextPage(
      productsHaveMore ? state.productPagination.page : 0,
      listingsHaveMore ? state.rmcPagination.page : 0,
    );
    final limit = state.productPagination.limit > 0
        ? state.productPagination.limit
        : state.rmcPagination.limit > 0
        ? state.rmcPagination.limit
        : 10;
    emit(
      state.copyWith(
        isProductsLoadingMore: true,
        isRmcLoadingMore: true,
        clearError: true,
      ),
    );

    try {
      final response = await repository.getSearchProducts(
        query: query,
        page: requestedPage,
        limit: limit,
      );
      if (state.activeQuery.trim() != query) {
        emit(
          state.copyWith(isProductsLoadingMore: false, isRmcLoadingMore: false),
        );
        return;
      }

      final data = response.data;
      final incomingProducts = data?.products ?? const <DiscoverProductModel>[];
      final seenProducts = state.products.map((item) => item.productId).toSet();
      final incomingListings =
          data?.rmcListings.listings ?? const <RmcListing>[];
      final seenListings = state.rmcListings.map((item) => item.id).toSet();
      emit(
        state.copyWith(
          isProductsLoadingMore: false,
          isRmcLoadingMore: false,
          products: [
            ...state.products,
            ...incomingProducts.where((item) => seenProducts.add(item.productId)),
          ],
          productPagination: _pageFor(
            data?.pagination ?? state.productPagination,
            requestedPage,
          ),
          rmcListings: [
            ...state.rmcListings,
            ...incomingListings.where((item) => seenListings.add(item.id)),
          ],
          rmcPagination: _pageFor(
            data?.rmcListings.pagination ?? state.rmcPagination,
            requestedPage,
          ),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isProductsLoadingMore: false,
          isRmcLoadingMore: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onClearSearchHistoryRequested(
    ClearSearchHistoryRequested event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(clearingHistory: true, clearError: true));

    try {
      await repository.clearSearchHistory();

      emit(
        state.copyWith(
          clearingHistory: false,
          recentSearches: const [],
          lastSearchProducts: const [],
          clearLastSearch: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(clearingHistory: false, errorMessage: e.toString()));
    }
  }
}

int _nextPage(int productPage, int rmcPage) {
  final current = productPage > rmcPage ? productPage : rmcPage;
  return current + 1;
}

RmcPagination _pageFor(RmcPagination incoming, int requestedPage) {
  if (incoming.page >= requestedPage) return incoming;
  return incoming.copyWith(page: requestedPage);
}
