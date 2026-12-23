import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/domain/utils/cart_quantity_map.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository homeRepository;
  final CartRepository cartRepository;

  HomeBloc(this.homeRepository, this.cartRepository)
    : super(const HomeState()) {
    on<HomeInitialLoaded>(_load);
    on<HomeRefreshed>(_load);
    on<HomeFeedLoadMore>((event, emit) => _loadMoreFeed(event, emit));
    on<HomeRmcLoadMore>((event, emit) => _loadMoreFeed(event, emit));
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

  Future<void> _load(HomeEvent event, Emitter<HomeState> emit) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(
        isLoading: true,
        isPaginationLoading: false,
        hasMore: false,
        page: 1,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final result = await homeRepository.getHomeData();
      if (!result.success) {
        emit(state.copyWith(isLoading: false, errorMessage: result.message));
        return;
      }

      HomeData data = result.data;
      try {
        final sections = await homeRepository.getHomeSections();
        if (sections.success) {
          data = _mergeSections(data, sections.data);
        }
      } catch (_) {}

      final pagination = data.feedPagination;
      emit(
        state.copyWith(
          isLoading: false,
          page: pagination.page,
          hasMore: pagination.hasNextPage,
          homeResponse: HomeResponseModel(
            success: result.success,
            message: result.message,
            data: data,
          ),
          bestSellers: data.bestSellers,
          categoryWiseData: data.categoryWise,
        ),
      );

      await _syncCartQuantities(emit);
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e is Exception ? e.toString() : '$e',
        ),
      );
    }
  }

  HomeData _mergeSections(HomeData feed, HomeData sections) {
    return feed.copyWith(
      latestOrder: feed.latestOrder ?? sections.latestOrder,
      banners: feed.banners.isNotEmpty ? feed.banners : sections.banners,
      categories: feed.categories.isNotEmpty
          ? feed.categories
          : sections.categories,
      categoryWise: sections.categoryWise,
      trending: sections.trending,
      bestSellers: sections.bestSellers.isNotEmpty
          ? sections.bestSellers
          : feed.bestSellers,
      smallPrices: sections.smallPrices,
      recommended: sections.recommended,
      newArrivals: sections.newArrivals,
    );
  }

  Future<void> _loadMoreFeed(HomeEvent event, Emitter<HomeState> emit) async {
    final existing = state.homeResponse;
    final pagination = existing?.data.feedPagination;
    if (existing == null || pagination == null) return;
    if (state.isLoading ||
        state.isPaginationLoading ||
        state.isRmcLoadingMore) {
      return;
    }
    if (!pagination.hasNextPage) return;

    final nextPage = pagination.nextPage ?? pagination.page + 1;
    emit(
      state.copyWith(
        isPaginationLoading: true,
        isRmcLoadingMore: true,
        clearError: true,
      ),
    );

    try {
      final result = await homeRepository.getHomeFeed(
        page: nextPage,
        limit: pagination.limit > 0 ? pagination.limit : 12,
        rmcLimit: pagination.rmcLimit > 0 ? pagination.rmcLimit : 4,
      );
      final current = state.homeResponse ?? existing;
      final seenProducts = current.data.products
          .map((item) => item.productId)
          .toSet();
      final products = [
        ...current.data.products,
        ...result.data.products.where(
          (item) => seenProducts.add(item.productId),
        ),
      ];
      final seenListings = current.data.rmcListings.listings
          .map((item) => item.id)
          .toSet();
      final listings = [
        ...current.data.rmcListings.listings,
        ...result.data.rmcListings.listings.where(
          (item) => seenListings.add(item.id),
        ),
      ];
      final next = result.data.feedPagination;

      emit(
        state.copyWith(
          isPaginationLoading: false,
          isRmcLoadingMore: false,
          page: next.page,
          hasMore: next.hasNextPage,
          homeResponse: HomeResponseModel(
            success: current.success,
            message: current.message,
            data: current.data.copyWith(
              products: products,
              feedPagination: next,
              rmcListings: current.data.rmcListings.copyWith(
                listings: listings,
                categories: result.data.rmcListings.categories.isNotEmpty
                    ? result.data.rmcListings.categories
                    : current.data.rmcListings.categories,
                pagination: result.data.rmcListings.pagination,
              ),
            ),
          ),
        ),
      );
      await _syncCartQuantities(emit);
    } catch (e) {
      emit(
        state.copyWith(
          isPaginationLoading: false,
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
          .map((p) => p.copyWith(itemCount: counts[p.productId] ?? 0))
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
            products: mapMini(data.products),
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
          products: _mapMini(data.products, productId, itemCount),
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
