import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository homeRepository;

  HomeBloc(this.homeRepository) : super(const HomeState()) {
    on<HomeInitialLoaded>(_onInitialLoaded);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeMessagesCleared>(_onMessagesCleared);
  }

  Future<void> _onInitialLoaded(
    HomeInitialLoaded event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final result = await homeRepository.getHomeData();

      if (result.success) {
        emit(state.copyWith(isLoading: false, homeResponse: result));
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: result.message));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    add(const HomeInitialLoaded());
  }

  void _onMessagesCleared(HomeMessagesCleared event, Emitter<HomeState> emit) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
