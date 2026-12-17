import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/domain/utils/cart_quantity_map.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository homeRepository;
  final CartRepository cartRepository;

  HomeBloc(this.homeRepository, this.cartRepository) : super(const HomeState()) {
    on<HomeInitialLoaded>(_load);
    on<HomeRefreshed>(_load);
    on<HomeRmcLoadMore>(_loadMoreRmc);
    on<HomeCartQuantitiesSynced>((e, emit) => _syncCartQuantities(emit));
    on<HomeMessagesCleared>(
      (e, emit) => emit(state.copyWith(clearError: true, clearSuccess: true)),
    );
    on<BestSellersLoadMore>((e, emit) {});
    on<HomeProductItemCountUpdated>(
      (e, emit) => _updateCount(e.productId, e.itemCount, emit),
    );
    on<BestSellerItemCountUpdated>(
      (e, emit) => _updateCount(e.productId, e.itemCount, emit),
    );
  }

  /// The ONE and only API call of the home screen.
  Future<void> _load(HomeEvent event, Emitter<HomeState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final result = await homeRepository.getHomeData();

      if (result.success) {
        emit(
          state.copyWith(
            isLoading: false,
            homeResponse: result,
            bestSellers: result.data.bestSellers,
            categoryWiseData: result.data.categoryWise,
          ),
        );

        // Home API often omits cart qty — merge from cart so cards match cart.
        await _syncCartQuantities(emit);
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: result.message));
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e is Exception ? e.toString() : '$e',
        ),
      );
    }
  }

  Future<void> _loadMoreRmc(
    HomeRmcLoadMore event,
    Emitter<HomeState> emit,
  ) async {
    final current = state.data?.rmcListings;
    if (current == null || state.isLoading || state.isRmcLoadingMore) return;
    if (!rmcHasMore(
      pagination: current.pagination,
      itemCount: current.listings.length,
    )) {
      return;
    }

    emit(state.copyWith(isRmcLoadingMore: true, clearError: true));

    try {
      final limit = current.pagination.limit > 0 ? current.pagination.limit : 10;
      final result = await homeRepository.getHomeData(
        rmcPage: current.pagination.page + 1,
        rmcLimit: limit,
      );
      final existing = state.homeResponse;
      if (existing == null) {
        emit(state.copyWith(isRmcLoadingMore: false));
        return;
      }

      final incoming = result.data.rmcListings;
      final seen = existing.data.rmcListings.listings.map((item) => item.id).toSet();
      final merged = [
        ...existing.data.rmcListings.listings,
        ...incoming.listings.where((item) => seen.add(item.id)),
      ];

      emit(
        state.copyWith(
          isRmcLoadingMore: false,
          homeResponse: HomeResponseModel(
            success: existing.success,
            message: existing.message,
            data: existing.data.copyWith(
              rmcListings: existing.data.rmcListings.copyWith(
                listings: merged,
                categories: incoming.categories.isNotEmpty
                    ? incoming.categories
                    : existing.data.rmcListings.categories,
                pagination: incoming.pagination,
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isRmcLoadingMore: false,
          errorMessage: e is Exception ? e.toString() : '$e',
        ),
      );
    }
  }

  Future<void> _syncCartQuantities(Emitter<HomeState> emit) async {
    final counts = await fetchCartQuantityMap(cartRepository);
    final response = state.homeResponse;
    if (response == null || counts == null) return;

    final data = response.data;

    List<HomeMiniProduct> mapMini(List<HomeMiniProduct> list) {
      return list
          .map(
            (p) => p.copyWith(itemCount: counts[p.productId] ?? 0),
          )
          .toList();
    }

    final updatedBest = (state.bestSellers ?? data.bestSellers)
        .map((p) => p.copyWith(itemCount: counts[p.productId] ?? 0))
        .toList();

    final updatedCats = (state.categoryWiseData ?? data.categoryWise).map((c) {
      final products = c.products
          .map((p) => p.copyWith(itemCount: counts[p.productId] ?? 0))
          .toList();
      return c.copyWith(products: products);
    }).toList();

    emit(
      state.copyWith(
        bestSellers: updatedBest,
        categoryWiseData: updatedCats,
        homeResponse: HomeResponseModel(
          success: response.success,
          message: response.message,
          data: data.copyWith(
            bestSellers: updatedBest,
            categoryWise: updatedCats,
            smallPrices: mapMini(data.smallPrices),
            recommended: mapMini(data.recommended),
            newArrivals: mapMini(data.newArrivals),
          ),
        ),
      ),
    );
  }

  /// Keep best sellers, category products, and home rails in sync.
  void _updateCount(String productId, int itemCount, Emitter<HomeState> emit) {
    final best = state.bestSellers;
    final cats = state.categoryWiseData;
    final response = state.homeResponse;

    final updatedBest = best?.map((p) {
      return p.productId == productId ? p.copyWith(itemCount: itemCount) : p;
    }).toList();

    final updatedCats = cats?.map((c) {
      final products = c.products.map((p) {
        return p.productId == productId ? p.copyWith(itemCount: itemCount) : p;
      }).toList();
      return c.copyWith(products: products);
    }).toList();

    HomeResponseModel? updatedResponse;
    if (response != null) {
      final data = response.data;
      updatedResponse = HomeResponseModel(
        success: response.success,
        message: response.message,
        data: data.copyWith(
          bestSellers: updatedBest ?? data.bestSellers,
          categoryWise: updatedCats ?? data.categoryWise,
          smallPrices: _mapMini(data.smallPrices, productId, itemCount),
          recommended: _mapMini(data.recommended, productId, itemCount),
          newArrivals: _mapMini(data.newArrivals, productId, itemCount),
        ),
      );
    }

    emit(
      state.copyWith(
        bestSellers: updatedBest,
        categoryWiseData: updatedCats,
        homeResponse: updatedResponse,
      ),
    );
  }

  List<HomeMiniProduct> _mapMini(
    List<HomeMiniProduct> products,
    String productId,
    int itemCount,
  ) {
    return products
        .map(
          (p) =>
              p.productId == productId ? p.copyWith(itemCount: itemCount) : p,
        )
        .toList();
  }
}
