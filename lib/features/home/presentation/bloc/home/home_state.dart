import 'package:equatable/equatable.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_category_wise_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

class HomeState extends Equatable {
  final bool isLoading;
  final HomeResponseModel? homeResponse;
  final List<BestSellerProduct>? bestSellers;
  final List<CategoryWiseProductModel>? categoryWiseData;
  final String? errorMessage;
  final String? successMessage;

  // Compatibility fields: BestSellersSection may still read these.
  final int page;
  final bool hasMore;
  final bool isPaginationLoading;
  final bool isBestSellersLoading;
  final bool isRmcLoadingMore;

  const HomeState({
    this.isLoading = false,
    this.homeResponse,
    this.bestSellers,
    this.categoryWiseData,
    this.errorMessage,
    this.successMessage,
    this.page = 1,
    this.hasMore = false,
    this.isPaginationLoading = false,
    this.isBestSellersLoading = false,
    this.isRmcLoadingMore = false,
  });

  HomeData? get data => homeResponse?.data;

  List<BroadCast> get broadCastData => data?.banners ?? const [];
  List<HomeCategory> get categories => data?.categories ?? const [];
  List<TrendingProduct> get trending => data?.trending ?? const [];

  HomeState copyWith({
    bool? isLoading,
    HomeResponseModel? homeResponse,
    List<BestSellerProduct>? bestSellers,
    List<CategoryWiseProductModel>? categoryWiseData,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
    bool? isRmcLoadingMore,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      homeResponse: homeResponse ?? this.homeResponse,
      bestSellers: bestSellers ?? this.bestSellers,
      categoryWiseData: categoryWiseData ?? this.categoryWiseData,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
      isBestSellersLoading: isBestSellersLoading,
      isRmcLoadingMore: isRmcLoadingMore ?? this.isRmcLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        homeResponse,
        bestSellers,
        categoryWiseData,
        errorMessage,
        successMessage,
        page,
        hasMore,
        isPaginationLoading,
        isBestSellersLoading,
        isRmcLoadingMore,
      ];
}