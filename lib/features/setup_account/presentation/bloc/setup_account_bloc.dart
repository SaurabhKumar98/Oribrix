import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/setup_account/domain/models/setup_account_request_model.dart';
import 'package:housizy/features/setup_account/domain/models/site_model.dart';
import 'package:housizy/features/setup_account/domain/repository/setup_account_repository.dart';
import 'package:housizy/features/setup_account/presentation/bloc/setup_account_event.dart';
import 'package:housizy/features/setup_account/presentation/bloc/setup_account_state.dart';

class SetupAccountBloc extends Bloc<SetupAccountEvent, SetupAccountState> {
  final SetupAccountRepository repository;

  SetupAccountBloc(this.repository) : super(const SetupAccountState()) {
    on<RoleChanged>((event, emit) {
      emit(state.copyWith(role: event.role));
    });

    on<CompanyChanged>((event, emit) {
      emit(state.copyWith(companyName: event.value));
    });

    on<GstChanged>((event, emit) {
      emit(state.copyWith(gstin: event.value));
    });

    on<AddSitePressed>((event, emit) {
      final updated = List<SiteModel>.from(state.sites)..add(const SiteModel());

      emit(state.copyWith(sites: updated));
    });

    on<RemoveSitePressed>((event, emit) {
      final updated = List<SiteModel>.from(state.sites);

      updated.removeAt(event.index);

      emit(state.copyWith(sites: updated));
    });

    on<SiteNameChanged>((event, emit) {
      final updated = List<SiteModel>.from(state.sites);

      updated[event.index] = updated[event.index].copyWith(
        siteName: event.value,
      );

      emit(state.copyWith(sites: updated));
    });

    on<SiteLocationChanged>((event, emit) {
      final updated = List<SiteModel>.from(state.sites);

      updated[event.index] = updated[event.index].copyWith(
        location: event.value,
      );

      emit(state.copyWith(sites: updated));
    });

    on<SitePincodeChanged>((event, emit) {
      final updated = List<SiteModel>.from(state.sites);

      updated[event.index] = updated[event.index].copyWith(
        pincode: event.value,
      );

      emit(state.copyWith(sites: updated));
    });

    on<TeamChanged>((event, emit) {
      emit(state.copyWith(team: event.value));
    });

    on<SetupAccountSubmitted>(_submit);
  }

  Future<void> _submit(
    SetupAccountSubmitted event,
    Emitter<SetupAccountState> emit,
  ) async {
    try {
      emit(state.copyWith(isLoading: true));

      final request = SetupAccountRequestModel(
        role: state.role,
        companyName: state.companyName,
        gstin: state.gstin,
        team: state.team,
        sites: state.sites,
      );

      await repository.submitSetupAccount(request);

      emit(
        state.copyWith(
          isLoading: false,
          successMessage: 'Account setup completed',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
