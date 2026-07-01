import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';

class RfqBloc extends Bloc<RfqEvent, RfqState> {
  final RfqRepository repository;

  RfqBloc(this.repository) : super(const RfqState()) {
    on<ItemChanged>((event, emit) {
      emit(state.copyWith(item: event.value));
    });

    on<QuantityChanged>((event, emit) {
      emit(state.copyWith(quantity: event.value));
    });

    on<NeedByChanged>((event, emit) {
      emit(state.copyWith(needBy: event.value));
    });

    on<DeliverToChanged>((event, emit) {
      emit(state.copyWith(deliverTo: event.value));
    });

    on<SubmitRfqPressed>(_onSubmit);
  }

  Future<void> _onSubmit(SubmitRfqPressed event, Emitter<RfqState> emit) async {
    emit(state.copyWith(loading: true));

    await repository.sendRfq();

    emit(state.copyWith(loading: false));
  }
}
