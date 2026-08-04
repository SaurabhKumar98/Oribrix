import 'package:equatable/equatable.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

class HomeState extends Equatable {
  final bool isLoading;

  final HomeResponseModel? homeResponse;

  final String? errorMessage;

  final String? successMessage;

  const HomeState({
    this.isLoading = false,
    this.homeResponse,
    this.errorMessage,
    this.successMessage,
  });

  HomeData? get data => homeResponse?.data;

  List<HomeCategory> get categories => data?.categories ?? [];

  HomeState copyWith({
    bool? isLoading,
    HomeResponseModel? homeResponse,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      homeResponse: homeResponse ?? this.homeResponse,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    homeResponse,
    errorMessage,
    successMessage,
  ];
}
