import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';

import 'discover_event.dart';
import 'discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  final DiscoverRepository discoverRepository;

  DiscoverBloc(this.discoverRepository) : super(const DiscoverState()) {
    on<DiscoverInitialLoaded>(_onInitialLoaded);

    on<DiscoverCategorySelected>(_onCategorySelected);

    on<DiscoverSearchChanged>(_onSearchChanged);
  }

  Future<void> _onInitialLoaded(
    DiscoverInitialLoaded event,
    Emitter<DiscoverState> emit,
  ) async {
    emit(state.copyWith(status: DiscoverStatus.loading));

    try {
      final response = await discoverRepository.getDiscoverData();
      emit(
        state.copyWith(
          status: DiscoverStatus.success,
          categories: response.data.categories,
          selectedIndex: 0,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.failure,
          errorMessage: e.toString(),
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
      ),
    );

    try {
      final response = await discoverRepository.getDiscoverData(
        name: event.query,
      );

      emit(
        state.copyWith(
          categories: response.data.categories,
          selectedIndex: response.data.categories.isEmpty ? -1 : 0,
          searchStatus: DiscoverSearchStatus.idle,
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
}
