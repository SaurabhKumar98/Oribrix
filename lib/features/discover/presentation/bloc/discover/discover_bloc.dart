import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  final DiscoverRepository discoverRepository;

  DiscoverBloc(this.discoverRepository) : super(const DiscoverState()) {
    on<DiscoverInitialLoaded>(_onInitialLoaded);

    on<DiscoverCategorySelected>(_onCategorySelected);

    on<DiscoverSearchChanged>(_onSearchChanged);

    on<DiscoverLoadMore>(_onLoadMore);
  }

  Future<void> _onInitialLoaded(
    DiscoverInitialLoaded event,
    Emitter<DiscoverState> emit,
  ) async {
    emit(
      state.copyWith(status: DiscoverStatus.loading, page: 1, hasMore: true),
    );

    try {
      final response = await discoverRepository.getDiscoverData(page: 1);

      final pagination = response.data.pagination;

      emit(
        state.copyWith(
          status: DiscoverStatus.success,
          categories: response.data.categories,
          selectedIndex: response.data.categories.isEmpty ? -1 : 0,
          page: pagination.page,
          hasMore: pagination.page < pagination.totalPages,
          isPaginationLoading: false,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.failure,
          errorMessage: e.toString(),
          isPaginationLoading: false,
        ),
      );
    }
  }

  void _onCategorySelected(
    DiscoverCategorySelected event,
    Emitter<DiscoverState> emit,
  ) {
    emit(state.copyWith(selectedIndex: event.index));
  }

  Future<void> _onSearchChanged(
    DiscoverSearchChanged event,
    Emitter<DiscoverState> emit,
  ) async {
    emit(
      state.copyWith(
        searchQuery: event.query,
        searchStatus: DiscoverSearchStatus.searching,
        page: 1,
        hasMore: true,
      ),
    );

    try {
      final response = await discoverRepository.getDiscoverData(
        name: event.query,
        page: 1,
      );

      final pagination = response.data.pagination;

      emit(
        state.copyWith(
          categories: response.data.categories,
          selectedIndex: response.data.categories.isEmpty ? -1 : 0,
          searchStatus: DiscoverSearchStatus.idle,
          page: pagination.page,
          hasMore: pagination.page < pagination.totalPages,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          searchStatus: DiscoverSearchStatus.idle,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    DiscoverLoadMore event,
    Emitter<DiscoverState> emit,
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
      final response = await discoverRepository.getDiscoverData(
        page: nextPage,
        name: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );

      final newCategories = response.data.categories;

      final pagination = response.data.pagination;

      emit(
        state.copyWith(
          categories: [...state.categories, ...newCategories],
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
}
