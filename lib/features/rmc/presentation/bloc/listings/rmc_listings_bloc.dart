import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';
import 'package:housizy/features/rmc/presentation/bloc/listings/rmc_listings_event.dart';
import 'package:housizy/features/rmc/presentation/bloc/listings/rmc_listings_state.dart';

class RmcListingsBloc extends Bloc<RmcListingsEvent, RmcListingsState> {
  final RmcRepository repository;
  int _requestId = 0;

  RmcListingsBloc(this.repository) : super(const RmcListingsState()) {
    on<RmcListingsStarted>(_onStarted);
    on<RmcListingsRefreshed>(_onRefreshed);
    on<RmcListingsLoadMore>(_onLoadMore);
    on<RmcCategorySelected>(_onCategorySelected);
  }

  Future<void> _onStarted(
    RmcListingsStarted event,
    Emitter<RmcListingsState> emit,
  ) async {
    await _load(emit, page: 1, append: false, refreshing: false);
  }

  Future<void> _onRefreshed(
    RmcListingsRefreshed event,
    Emitter<RmcListingsState> emit,
  ) async {
    await _load(emit, page: 1, append: false, refreshing: true);
  }

  Future<void> _onCategorySelected(
    RmcCategorySelected event,
    Emitter<RmcListingsState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedCategory: event.category,
        clearCategory: event.category == null || event.category!.isEmpty,
        listings: const [],
        page: 1,
        hasMore: false,
        isLoading: true,
        clearError: true,
      ),
    );
    await _load(emit, page: 1, append: false, refreshing: false);
  }

  Future<void> _onLoadMore(
    RmcListingsLoadMore event,
    Emitter<RmcListingsState> emit,
  ) async {
    if (state.isLoading ||
        state.isRefreshing ||
        state.isPaginationLoading ||
        !state.hasMore) {
      return;
    }
    await _load(emit, page: state.page + 1, append: true, refreshing: false);
  }

  Future<void> _load(
    Emitter<RmcListingsState> emit, {
    required int page,
    required bool append,
    required bool refreshing,
  }) async {
    final requestId = append ? _requestId : ++_requestId;
    final category = state.selectedCategory;

    if (append) {
      emit(state.copyWith(isPaginationLoading: true, clearError: true));
    } else if (refreshing) {
      emit(state.copyWith(isRefreshing: true, clearError: true));
    } else {
      emit(state.copyWith(isLoading: true, clearError: true));
    }

    try {
      final result = await repository.getListings(
        page: page,
        category: category,
      );
      if (emit.isDone || requestId != _requestId) return;

      final listings = append
          ? [...state.listings, ...result.listings]
          : result.listings;
      final categories = result.categories.isNotEmpty
          ? result.categories
          : state.categories;
      final pagination = result.pagination.page >= page
          ? result.pagination
          : result.pagination.copyWith(page: page);

      emit(
        state.copyWith(
          isLoading: false,
          isRefreshing: false,
          isPaginationLoading: false,
          listings: listings,
          categories: categories,
          page: pagination.page,
          hasMore: rmcHasMore(
            pagination: pagination,
            itemCount: result.listings.length,
          ),
          clearError: true,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || requestId != _requestId) return;
      emit(
        state.copyWith(
          isLoading: false,
          isRefreshing: false,
          isPaginationLoading: false,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (emit.isDone || requestId != _requestId) return;
      emit(
        state.copyWith(
          isLoading: false,
          isRefreshing: false,
          isPaginationLoading: false,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }
}
