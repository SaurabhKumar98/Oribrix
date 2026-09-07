import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/policies/legal_and_policies_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_event.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_state.dart';

class LegalAndPoliciesBloc
    extends Bloc<LegalAndPoliciesEvent, LegalAndPoliciesState> {
  final LegalAndPoliciesRepository repository;

  LegalAndPoliciesBloc(this.repository) : super(const LegalAndPoliciesState()) {
    on<FetchLegalAndPolicies>(_onFetchLegalAndPolicies);
  }

  Future<void> _onFetchLegalAndPolicies(
    FetchLegalAndPolicies event,
    Emitter<LegalAndPoliciesState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final response = await repository.getLegalAndPolicies(type: event.type);

      if (response.success) {
        emit(
          state.copyWith(
            isLoading: false,
            policyData: response.data,
            clearError: true,
          ),
        );
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: response.message));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
