import 'package:equatable/equatable.dart';
import 'package:housizy/features/rmc/domain/models/rmc_lead.dart';

class RmcLeadsState extends Equatable {
  final bool isLoading;
  final bool isRefreshing;
  final bool isPaginationLoading;
  final List<RmcLead> leads;
  final int page;
  final bool hasMore;
  final String errorMessage;

  const RmcLeadsState({
    this.isLoading = false,
    this.isRefreshing = false,
    this.isPaginationLoading = false,
    this.leads = const [],
    this.page = 1,
    this.hasMore = false,
    this.errorMessage = '',
  });

  RmcLeadsState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    bool? isPaginationLoading,
    List<RmcLead>? leads,
    int? page,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RmcLeadsState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
      leads: leads ?? this.leads,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isRefreshing,
    isPaginationLoading,
    leads,
    page,
    hasMore,
    errorMessage,
  ];
}
