import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository homeRepository;

  static const int _trendingLimit = 10;
  static const int _categoriesLimit = 8;

  HomeBloc(this.homeRepository) : super(const HomeState()) {
    on<HomeInitialLoaded>(_onInitialLoaded);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeMessagesCleared>(_onMessagesCleared);
    on<BestSellersInitialLoaded>(_onBestSellersInitialLoaded);
    on<BestSellersLoadMore>(_onBestSellersLoadMore);
    on<BroadCastInitialLoaded>(_onbroadCastLoaded);
    on<HomeTrendingLoadMore>(_onTrendingLoadMore);
    on<HomeCategoriesLoadMore>(_onHomeCategoriesLoadMore);

    on<HomeCategoryWiseProductsLoaded>(_onCategoryWiseProductsLoaded);
    on<HomeCategoryWiseProductsLoadMore>(_onCategoryWiseProductsLoadMore);

    on<HomeProductItemCountUpdated>(_onProductItemCountUpdated);
    on<BestSellerItemCountUpdated>(_onBestSellerItemCountUpdated);
  }

  Future<void> _onInitialLoaded(
    HomeInitialLoaded event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final result = await homeRepository.getHomeData();

      if (result.success) {
        final data = result.data;

        emit(
          state.copyWith(
            isLoading: false,
            homeResponse: result,
            trendingItems: data.trending,
            trendingPage: data.trendingPagination.page,
            hasMoreTrending: data.trendingPagination.hasNextPage,
            categoryItems: data.categories,
            homeCategoriesPage: data.categoriesPagination.page,
            hasMoreHomeCategories: data.categoriesPagination.hasNextPage,
          ),
        );

        if (data.categoriesPagination.hasNextPage) {
          add(const HomeCategoriesLoadMore());
        }
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: result.message));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    add(const BroadCastInitialLoaded());
    add(const HomeInitialLoaded());
    add(const BestSellersInitialLoaded());
    add(const HomeCategoryWiseProductsLoaded());
  }

  void _onMessagesCleared(HomeMessagesCleared event, Emitter<HomeState> emit) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  Future<void> _onTrendingLoadMore(
    HomeTrendingLoadMore event,
    Emitter<HomeState> emit,
  ) async {
    if (state.isTrendingPaginationLoading || !state.hasMoreTrending) {
      return;
    }

    emit(state.copyWith(isTrendingPaginationLoading: true));

    try {
      final result = await homeRepository.getHomeSection(
        section: 'trendingNow',
        page: state.trendingPage + 1,
        limit: _trendingLimit,
      );

      final pagination = result.data.trendingPagination;

      emit(
        state.copyWith(
          trendingItems: [...state.trending, ...result.data.trending],
          trendingPage: pagination.page,
          hasMoreTrending: pagination.hasNextPage,
          isTrendingPaginationLoading: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isTrendingPaginationLoading: false,
          hasMoreTrending: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onHomeCategoriesLoadMore(
    HomeCategoriesLoadMore event,
    Emitter<HomeState> emit,
  ) async {
    if (!state.hasMoreHomeCategories) {
      return;
    }

    try {
      final result = await homeRepository.getHomeSection(
        section: 'categories',
        page: state.homeCategoriesPage + 1,
        limit: _categoriesLimit,
      );

      final pagination = result.data.categoriesPagination;

      emit(
        state.copyWith(
          categoryItems: [...state.categories, ...result.data.categories],
          homeCategoriesPage: pagination.page,
          hasMoreHomeCategories: pagination.hasNextPage,
        ),
      );

      if (pagination.hasNextPage) {
        add(const HomeCategoriesLoadMore());
      }
    } catch (e) {
      emit(state.copyWith(hasMoreHomeCategories: false));
    }
  }

  Future<void> _onBestSellersInitialLoaded(
    BestSellersInitialLoaded event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        isBestSellersLoading: true,
        page: 1,
        clearError: true,
        clearSuccess: true,
        hasMore: true,
      ),
    );

    try {
      final response = await homeRepository.getBestSellers(page: 1);

      final pagination = response.meta;

      emit(
        state.copyWith(
          bestSellers: response.data,
          page: pagination.page,
          hasMore: pagination.page < pagination.totalPages,
          isBestSellersLoading: false,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(isBestSellersLoading: false, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onBestSellersLoadMore(
    BestSellersLoadMore event,
    Emitter<HomeState> emit,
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
      final response = await homeRepository.getBestSellers(page: nextPage);

      final newData = response.data;

      final pagination = response.meta;

      emit(
        state.copyWith(
          bestSellers: [...state.bestSellers ?? [], ...newData],
          page: pagination.page,
          hasMore: pagination.page < pagination.totalPages,
          isPaginationLoading: false,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(isPaginationLoading: false, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onbroadCastLoaded(
    BroadCastInitialLoaded event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        isBroadCastLoading: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final result = await homeRepository.getBroadCastData();

      if (result.success) {
        emit(
          state.copyWith(isBroadCastLoading: false, broadCastData: result.data),
        );
      } else {
        emit(
          state.copyWith(
            isBroadCastLoading: false,
            errorMessage: result.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(isBroadCastLoading: false, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onCategoryWiseProductsLoaded(
    HomeCategoryWiseProductsLoaded event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        isCategoryWiseLoading: true,
        categoriesPage: 1,
        hasMoreCategories: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final response = await homeRepository.getCategoryWiseProducts(page: 1);

      final pagination = response.meta;

      emit(
        state.copyWith(
          categoryWiseData: response.data,
          categoriesPage: pagination.page,
          hasMoreCategories: pagination.page < pagination.totalPages,
          isCategoryWiseLoading: false,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isCategoryWiseLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCategoryWiseProductsLoadMore(
    HomeCategoryWiseProductsLoadMore event,
    Emitter<HomeState> emit,
  ) async {
    if (state.isCategoriesPaginationLoading) {
      return;
    }

    if (!state.hasMoreCategories) {
      return;
    }

    final nextPage = state.categoriesPage + 1;

    emit(state.copyWith(isCategoriesPaginationLoading: true));

    try {
      final response = await homeRepository.getCategoryWiseProducts(
        page: nextPage,
      );

      final newData = response.data;
      final pagination = response.meta;

      emit(
        state.copyWith(
          categoryWiseData: [...state.categoryWiseData ?? [], ...newData],
          categoriesPage: pagination.page,
          hasMoreCategories: pagination.page < pagination.totalPages,
          isCategoriesPaginationLoading: false,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isCategoriesPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onProductItemCountUpdated(
    HomeProductItemCountUpdated event,
    Emitter<HomeState> emit,
  ) {
    final categories = state.categoryWiseData;

    if (categories == null || categories.isEmpty) {
      return;
    }

    final updatedCategories = categories.map((category) {
      final updatedProducts = category.products.map((product) {
        if (product.productId != event.productId) {
          return product;
        }

        return product.copyWith(itemCount: event.itemCount);
      }).toList();

      return category.copyWith(products: updatedProducts);
    }).toList();

    emit(state.copyWith(categoryWiseData: updatedCategories));
  }

  void _onBestSellerItemCountUpdated(
    BestSellerItemCountUpdated event,
    Emitter<HomeState> emit,
  ) {
    final bestSellers = state.bestSellers;

    if (bestSellers == null || bestSellers.isEmpty) {
      return;
    }

    final updatedBestSellers = bestSellers.map((product) {
      if (product.productId != event.productId) {
        return product;
      }

      return product.copyWith(itemCount: event.itemCount);
    }).toList();

    emit(state.copyWith(bestSellers: updatedBestSellers));
  }
}