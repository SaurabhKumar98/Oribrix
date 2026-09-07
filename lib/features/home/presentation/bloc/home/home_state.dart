import 'package:equatable/equatable.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

class HomeState extends Equatable {
  final bool isLoading;
  final bool isBestSellersLoading;
  final bool isUpdatingAddress;

  final HomeResponseModel? homeResponse;
  final List<BestSellerProduct>? bestSellers;

  final String? errorMessage;
  final String? successMessage;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const HomeState({
    this.isLoading = false,
    this.isBestSellersLoading = false,
    this.isUpdatingAddress = false,
    this.homeResponse,
    this.bestSellers,
    this.errorMessage,
    this.successMessage,

    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
  });

  HomeData? get data => homeResponse?.data;

  List<HomeCategory> get categories => data?.categories ?? [];

  HomeState copyWith({
    bool? isLoading,
    bool? isBestSellersLoading,
    bool? isUpdatingAddress,
    HomeResponseModel? homeResponse,
    List<BestSellerProduct>? bestSellers,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,

    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      isBestSellersLoading: isBestSellersLoading ?? this.isBestSellersLoading,
      isUpdatingAddress: isUpdatingAddress ?? this.isUpdatingAddress,
      homeResponse: homeResponse ?? this.homeResponse,
      bestSellers: bestSellers ?? this.bestSellers,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isBestSellersLoading,
    isUpdatingAddress,
    bestSellers,
    homeResponse,
    errorMessage,
    successMessage,

    page,
    hasMore,
    isPaginationLoading,
  ];
}
