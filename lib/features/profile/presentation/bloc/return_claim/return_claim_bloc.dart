import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_request_model.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_event.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_state.dart';

class ReturnClaimBloc extends Bloc<ReturnClaimEvent, ReturnClaimState> {
  final ReturnClaimRepository repository;

  ReturnClaimBloc(this.repository) : super(const ReturnClaimState()) {
    on<ReturnClaimInitialLoaded>(_onLoaded);
    on<ClaimTypeChanged>(_onClaimChanged);
    on<DescriptionChanged>(_onDescriptionChanged);
    on<SubmitClaimPressed>(_onSubmit);
  }

  Future<void> _onLoaded(
    ReturnClaimInitialLoaded event,
    Emitter<ReturnClaimState> emit,
  ) async {
    final orders = await repository.getOrders();

    emit(state.copyWith(orders: orders));
  }

  void _onClaimChanged(ClaimTypeChanged event, Emitter<ReturnClaimState> emit) {
    emit(state.copyWith(selectedClaimType: event.claimType));
  }

  void _onDescriptionChanged(
    DescriptionChanged event,
    Emitter<ReturnClaimState> emit,
  ) {
    emit(state.copyWith(description: event.description));
  }

  Future<void> _onSubmit(
    SubmitClaimPressed event,
    Emitter<ReturnClaimState> emit,
  ) async {
    await repository.submitClaim(
      ReturnClaimRequestModel(
        claimType: state.selectedClaimType,
        description: state.description,
      ),
    );
  }
}
