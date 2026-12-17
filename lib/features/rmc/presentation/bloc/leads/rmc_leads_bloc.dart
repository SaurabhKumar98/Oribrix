import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';
import 'package:housizy/features/rmc/presentation/bloc/leads/rmc_leads_event.dart';
import 'package:housizy/features/rmc/presentation/bloc/leads/rmc_leads_state.dart';

class RmcLeadsBloc extends Bloc<RmcLeadsEvent, RmcLeadsState> {
  final RmcRepository repository;
  int _requestId = 0;

  RmcLeadsBloc(this.repository) : super(const RmcLeadsState()) {
    on<RmcLeadsStarted>(_onStarted);
    on<RmcLeadsRefreshed>(_onRefreshed);
    on<RmcLeadsLoadMore>(_onLoadMore);
  }

  Future<void> _onStarted(
    RmcLeadsStarted event,
    Emitter<RmcLeadsState> emit,
  ) async {
    await _load(emit, page: 1, append: false, refreshing: false);
  }

  Future<void> _onRefreshed(
    RmcLeadsRefreshed event,
    Emitter<RmcLeadsState> emit,
  ) async {
    await _load(emit, page: 1, append: false, refreshing: true);
  }

  Future<void> _onLoadMore(
    RmcLeadsLoadMore event,
    Emitter<RmcLeadsState> emit,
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
    Emitter<RmcLeadsState> emit, {
    required int page,
    required bool append,
    required bool refreshing,
  }) async {
    final requestId = append ? _requestId : ++_requestId;

    if (append) {
      emit(state.copyWith(isPaginationLoading: true, clearError: true));
    } else if (refreshing) {
      emit(state.copyWith(isRefreshing: true, clearError: true));
    } else {
      emit(state.copyWith(isLoading: true, clearError: true));
    }

    try {
      final result = await repository.getMyLeads(page: page);
      if (emit.isDone || requestId != _requestId) return;
      final pagination = result.pagination.page >= page
          ? result.pagination
          : result.pagination.copyWith(page: page);
      emit(
        state.copyWith(
          isLoading: false,
          isRefreshing: false,
          isPaginationLoading: false,
          leads: append ? [...state.leads, ...result.leads] : result.leads,
          page: pagination.page,
          hasMore: rmcHasMore(
            pagination: pagination,
            itemCount: result.leads.length,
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
