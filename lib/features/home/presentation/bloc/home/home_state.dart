import 'package:equatable/equatable.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

class HomeState extends Equatable {
  final bool isLoading;
  final bool isBestSellersLoading;
  final bool isUpdatingAddress;
  final bool isBroadCastLoading;

  final HomeResponseModel? homeResponse;
  final List<BestSellerProduct>? bestSellers;
  final List<BroadCast>? broadCastData;

  final String? errorMessage;
  final String? successMessage;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const HomeState({
    this.isLoading = false,
    this.isBestSellersLoading = false,
    this.isUpdatingAddress = false,
    this.isBroadCastLoading = false,
    this.homeResponse,
    this.bestSellers,
    this.broadCastData,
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
    bool? isBroadCastLoading,
    HomeResponseModel? homeResponse,
    List<BestSellerProduct>? bestSellers,
    List<BroadCast>? broadCastData,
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
      isBroadCastLoading: isBroadCastLoading ?? this.isBroadCastLoading,
      homeResponse: homeResponse ?? this.homeResponse,
      bestSellers: bestSellers ?? this.bestSellers,
      broadCastData: broadCastData ?? this.broadCastData,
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
    isBroadCastLoading,
    bestSellers,
    homeResponse,
    broadCastData,
    errorMessage,
    successMessage,

    page,
    hasMore,
    isPaginationLoading,
  ];
}
