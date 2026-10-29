import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository homeRepository;

  HomeBloc(this.homeRepository) : super(const HomeState()) {
    on<HomeInitialLoaded>(_load);
    on<HomeRefreshed>(_load);
    on<HomeMessagesCleared>(
      (e, emit) => emit(state.copyWith(clearError: true, clearSuccess: true)),
    );
    on<BestSellersLoadMore>((e, emit) {});
    on<HomeProductItemCountUpdated>(
      (e, emit) => _updateCount(e.productId, e.itemCount, emit),
    );
    on<BestSellerItemCountUpdated>(
      (e, emit) => _updateCount(e.productId, e.itemCount, emit),
    );
  }

  /// The ONE and only API call of the home screen.
  Future<void> _load(HomeEvent event, Emitter<HomeState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final result = await homeRepository.getHomeData();

      if (result.success) {
        emit(
          state.copyWith(
            isLoading: false,
            homeResponse: result,
            bestSellers: result.data.bestSellers,
            categoryWiseData: result.data.categoryWise,
          ),
        );
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: result.message));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  /// A product can appear in both best sellers and a category section,
  /// so one handler keeps both lists in sync.
  void _updateCount(String productId, int itemCount, Emitter<HomeState> emit) {
    final best = state.bestSellers;
    final cats = state.categoryWiseData;

    final updatedBest = best?.map((p) {
      return p.productId == productId ? p.copyWith(itemCount: itemCount) : p;
    }).toList();

    final updatedCats = cats?.map((c) {
      final products = c.products.map((p) {
        return p.productId == productId ? p.copyWith(itemCount: itemCount) : p;
      }).toList();
      return c.copyWith(products: products);
    }).toList();

    emit(state.copyWith(bestSellers: updatedBest, categoryWiseData: updatedCats));
  }
}