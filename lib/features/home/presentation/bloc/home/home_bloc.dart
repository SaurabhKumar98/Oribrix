import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';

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
            image: 'assets/images/cement.png',
            selectedImage: 'assets/images/cement_selected.png',
          ),

          const HomeCategoryModel(
            title: 'Steel & TMT',
            brands: 4,
            image: 'assets/images/steel.png',
            selectedImage: 'assets/images/steel_selected.png',
          ),

          const HomeCategoryModel(
            title: 'Aggregates',
            brands: 4,
            image: 'assets/images/aggregrates.png',
            selectedImage: 'assets/images/aggregrates_selected.png',
          ),

          const HomeCategoryModel(
            title: 'Paint',
            brands: 4,
            image: 'assets/images/paint.png',
            selectedImage: 'assets/images/paint_selected.png',
          ),

          const HomeCategoryModel(
            title: 'Tiles',
            brands: 4,
            image: 'assets/images/tiles.png',
            selectedImage: 'assets/images/tiles_selected.png',
          ),
        ],
      ),
    );
  }
}
