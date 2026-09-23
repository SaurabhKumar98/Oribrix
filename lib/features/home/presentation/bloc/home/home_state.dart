import 'package:equatable/equatable.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_category_wise_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

class HomeState extends Equatable {
  final bool isLoading;
  final bool isBestSellersLoading;
  final bool isBroadCastLoading;
  final bool isCategoryWiseLoading;

  final HomeResponseModel? homeResponse;
  final List<BestSellerProduct>? bestSellers;
  final List<BroadCast>? broadCastData;
  final List<CategoryWiseProductModel>? categoryWiseData;

  final String? errorMessage;
  final String? successMessage;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  final int categoriesPage;
  final bool hasMoreCategories;
  final bool isCategoriesPaginationLoading;

  const HomeState({
    this.isLoading = false,
    this.isBestSellersLoading = false,
    this.isBroadCastLoading = false,
    this.isCategoryWiseLoading = false,
    this.homeResponse,
    this.bestSellers,
    this.broadCastData,
    this.categoryWiseData,
    this.errorMessage,
    this.successMessage,

    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,

    this.categoriesPage = 1,
    this.hasMoreCategories = true,
    this.isCategoriesPaginationLoading = false,
  });

  HomeData? get data => homeResponse?.data;

  List<HomeCategory> get categories => data?.categories ?? [];

  HomeState copyWith({
    bool? isLoading,
    bool? isBestSellersLoading,
    bool? isBroadCastLoading,
    bool? isCategoryWiseLoading,
    HomeResponseModel? homeResponse,
    List<BestSellerProduct>? bestSellers,
    List<BroadCast>? broadCastData,
    List<CategoryWiseProductModel>? categoryWiseData,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,

    int? page,
    bool? hasMore,
    bool? isPaginationLoading,

    int? categoriesPage,
    bool? hasMoreCategories,
    bool? isCategoriesPaginationLoading,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      isBestSellersLoading: isBestSellersLoading ?? this.isBestSellersLoading,
      isBroadCastLoading: isBroadCastLoading ?? this.isBroadCastLoading,
      isCategoryWiseLoading:
          isCategoryWiseLoading ?? this.isCategoryWiseLoading,

      homeResponse: homeResponse ?? this.homeResponse,
      bestSellers: bestSellers ?? this.bestSellers,
      broadCastData: broadCastData ?? this.broadCastData,
      categoryWiseData: categoryWiseData ?? this.categoryWiseData,

      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,

      categoriesPage: categoriesPage ?? this.categoriesPage,
      hasMoreCategories: hasMoreCategories ?? this.hasMoreCategories,
      isCategoriesPaginationLoading:
          isCategoriesPaginationLoading ?? this.isCategoriesPaginationLoading,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isBestSellersLoading,
    isBroadCastLoading,
    isCategoryWiseLoading,
    bestSellers,
    homeResponse,
    broadCastData,
    categoryWiseData,
    errorMessage,
    successMessage,

    page,
    hasMore,
    isPaginationLoading,

    categoriesPage,
    hasMoreCategories,
    isCategoriesPaginationLoading,
  ];
}
