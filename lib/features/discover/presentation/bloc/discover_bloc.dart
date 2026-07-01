import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/models/discover_category_model.dart';
import 'package:housizy/features/discover/domain/repository/discover_repository.dart';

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
    final categories = [
      const DiscoverCategoryModel(
        title: 'Cement',
        image: 'assets/images/home.jpg',
      ),
      const DiscoverCategoryModel(
        title: 'Steel & TMT',
        image: 'assets/images/home.jpg',
      ),
      const DiscoverCategoryModel(
        title: 'Aggregates',
        image: 'assets/images/home.jpg',
      ),
      const DiscoverCategoryModel(
        title: 'Bricks',
        image: 'assets/images/home.jpg',
      ),
      const DiscoverCategoryModel(
        title: 'Paint',
        image: 'assets/images/home.jpg',
      ),
      const DiscoverCategoryModel(
        title: 'Tiles',
        image: 'assets/images/home.jpg',
      ),
    ];

    emit(state.copyWith(categories: categories, selectedIndex: 5));
  }

  void _onCategorySelected(
    DiscoverCategorySelected event,
    Emitter<DiscoverState> emit,
  ) {
    emit(state.copyWith(selectedIndex: event.index));
  }

  void _onSearchChanged(
    DiscoverSearchChanged event,
    Emitter<DiscoverState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }
}
