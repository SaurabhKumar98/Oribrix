import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/search/domain/repository/search_repository.dart';
import 'package:housizy/features/search/presentation/bloc/search_event.dart';
import 'package:housizy/features/search/presentation/bloc/search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchRepository repository;

  SearchBloc(this.repository) : super(const SearchState()) {
    on<SearchInitialLoaded>(_onInitialLoaded);
    on<SearchProductsRequested>(_onSearchProductsRequested);
    on<ClearSearchHistoryRequested>(_onClearSearchHistoryRequested);
  }

  Future<void> _onInitialLoaded(
    SearchInitialLoaded event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final response = await repository.getSearchProducts(query: '');

      final data = response.data;

      emit(
        state.copyWith(
          loading: false,
          recentSearches: data?.recentSearches ?? const [],
          products: data?.products ?? const [],
          lastSearch: data?.lastSearch,
          lastSearchProducts: data?.lastSearchProducts ?? const [],
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onSearchProductsRequested(
    SearchProductsRequested event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(
        state.copyWith(searching: false, products: const [], clearError: true),
      );

      return;
    }

    emit(state.copyWith(searching: true, clearError: true));

    try {
      final response = await repository.getSearchProducts(query: query);

      final data = response.data;

      emit(
        state.copyWith(
          searching: false,
          recentSearches: data?.recentSearches ?? const [],
          products: data?.products ?? const [],
          lastSearch: data?.lastSearch,
          lastSearchProducts: data?.lastSearchProducts ?? const [],
        ),
      );
    } catch (e) {
      emit(state.copyWith(searching: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onClearSearchHistoryRequested(
    ClearSearchHistoryRequested event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(clearingHistory: true, clearError: true));

    try {
      await repository.clearSearchHistory();

      emit(
        state.copyWith(
          clearingHistory: false,
          recentSearches: const [],
          lastSearchProducts: const [],
          clearLastSearch: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(clearingHistory: false, errorMessage: e.toString()));
    }
  }
}
