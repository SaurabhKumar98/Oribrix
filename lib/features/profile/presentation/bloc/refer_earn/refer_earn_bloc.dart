import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/refer_earn/refer_earn_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_event.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_state.dart';

class ReferEarnBloc extends Bloc<ReferEarnEvent, ReferEarnState> {
  final ReferEarnRepository repository;

  ReferEarnBloc(this.repository) : super(const ReferEarnState()) {
    on<ReferEarnInitialLoaded>(_onLoaded);
    on<CopyCodePressed>(_onCopy);
  }

  Future<void> _onLoaded(
    ReferEarnInitialLoaded event,
    Emitter<ReferEarnState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    final response = await repository.getReferEarnData();

    emit(state.copyWith(isLoading: false, data: response));
  }

  void _onCopy(CopyCodePressed event, Emitter<ReferEarnState> emit) {
    emit(state.copyWith(copied: true));
  }
}
