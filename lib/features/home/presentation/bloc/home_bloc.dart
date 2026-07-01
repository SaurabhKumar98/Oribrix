import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/home/domain/repository/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository homeRepository;
  HomeBloc(this.homeRepository) : super(const HomeState()) {
    on<HomeInitialLoaded>(_onInitialLoaded);
  }

  void _onInitialLoaded(HomeInitialLoaded event, Emitter<HomeState> emit) {
    emit(
      state.copyWith(
        categories: [
          const HomeCategoryModel(
            title: 'Cement',
            brands: 5,
            image: 'assets/images/home.jpg',
          ),

          const HomeCategoryModel(
            title: 'Steel & TMT',
            brands: 4,
            image: 'assets/images/home.jpg',
          ),

          const HomeCategoryModel(
            title: 'Aggregates',
            brands: 4,
            image: 'assets/images/home.jpg',
          ),
        ],
      ),
    );
  }
}
