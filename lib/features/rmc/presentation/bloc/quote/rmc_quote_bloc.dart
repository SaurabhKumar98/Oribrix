import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/utils/app_validator.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';
import 'package:housizy/features/rmc/domain/models/rmc_lead.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';
import 'package:housizy/features/rmc/presentation/bloc/quote/rmc_quote_event.dart';
import 'package:housizy/features/rmc/presentation/bloc/quote/rmc_quote_state.dart';

class RmcQuoteBloc extends Bloc<RmcQuoteEvent, RmcQuoteState> {
  final RmcRepository repository;
  final ProfileRepository profileRepository;

  RmcQuoteBloc(this.repository, this.profileRepository)
    : super(const RmcQuoteState()) {
    on<RmcQuoteStarted>(_onStarted);
    on<RmcGradeSelected>(_onGradeSelected);
    on<RmcPumpSelected>(_onPumpSelected);
    on<RmcPourDateSelected>(_onPourDateSelected);
    on<RmcQuoteSubmitted>(_onSubmitted);
  }

  Future<void> _onStarted(
    RmcQuoteStarted event,
    Emitter<RmcQuoteState> emit,
  ) async {
    final listingId = event.listingId.trim();
    if (listingId.isEmpty) {
      emit(
        state.copyWith(
          loadError: 'This provider is unavailable.',
          unavailable: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        listingId: listingId,
        isLoading: true,
        loadError: '',
        unavailable: false,
        clearError: true,
      ),
    );

    try {
      final listing = await repository.getListing(listingId);
      final contact = await _accountContact();
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isLoading: false,
          listing: listing,
          contactName: contact.name,
          contactMobile: contact.mobile,
          loadError: '',
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isLoading: false,
          unavailable: error.statusCode == 404,
          loadError: error.statusCode == 404
              ? 'This provider is no longer available.'
              : error.message,
        ),
      );
    } catch (_) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isLoading: false,
          loadError: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  void _onGradeSelected(RmcGradeSelected event, Emitter<RmcQuoteState> emit) {
    emit(state.copyWith(gradeKey: event.gradeKey));
  }

  void _onPumpSelected(RmcPumpSelected event, Emitter<RmcQuoteState> emit) {
    emit(state.copyWith(pumpKey: event.pumpKey));
  }

  void _onPourDateSelected(
    RmcPourDateSelected event,
    Emitter<RmcQuoteState> emit,
  ) {
    final date = DateTime(
      event.pourDate.year,
      event.pourDate.month,
      event.pourDate.day,
    );
    emit(state.copyWith(pourDate: date));
  }

  Future<void> _onSubmitted(
    RmcQuoteSubmitted event,
    Emitter<RmcQuoteState> emit,
  ) async {
    final listing = state.listing;
    if (state.isSubmitting ||
        state.submitted ||
        state.unavailable ||
        listing == null) {
      return;
    }

    final draft = RmcQuoteDraft(
      gradeKey: state.gradeKey,
      quantityText: event.quantityText,
      pumpKey: state.pumpKey,
      pourDate: state.pourDate,
      name: event.name,
      mobile: event.mobile,
      siteAddress: event.siteAddress,
    );
    final validation = validateRmcQuote(listing: listing, draft: draft);
    if (validation != null) {
      emit(
        state.copyWith(
          errorMessage: validation,
          errorTick: state.errorTick + 1,
        ),
      );
      return;
    }

    final submissionId = state.submissionId ?? generateUuidV4();
    emit(
      state.copyWith(
        submissionId: submissionId,
        isSubmitting: true,
        clearError: true,
        optionsMessage: '',
      ),
    );

    final request = buildRmcLeadRequest(
      listing: listing,
      draft: draft,
      submissionId: submissionId,
    );

    try {
      final lead = await repository.submitLead(request);
      if (emit.isDone) return;
      emit(state.copyWith(isSubmitting: false, submitted: true, lead: lead));
    } on AppException catch (error) {
      if (emit.isDone) return;
      if (error.statusCode == 404) {
        emit(
          state.copyWith(
            isSubmitting: false,
            unavailable: true,
            loadError: 'This provider is no longer available.',
          ),
        );
        return;
      }
      if (error.statusCode == 409) {
        emit(
          state.copyWith(
            isSubmitting: false,
            submitted: true,
            lead: RmcLead.submitted(
              message: error.message.isEmpty
                  ? 'This quote request was already submitted.'
                  : error.message,
            ),
          ),
        );
        return;
      }
      if (shouldRefreshRmcListing(error.statusCode, error.message)) {
        await _refreshListing(emit, error.message);
        return;
      }
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.message,
          errorTick: state.errorTick + 1,
        ),
      );
    } catch (_) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Something went wrong. Please try again.',
          errorTick: state.errorTick + 1,
        ),
      );
    }
  }

  Future<void> _refreshListing(
    Emitter<RmcQuoteState> emit,
    String message,
  ) async {
    try {
      final listing = await repository.getListing(state.listingId);
      if (emit.isDone) return;
      final next = reconcileRmcSelection(
        listing: listing,
        gradeKey: state.gradeKey,
        pumpKey: state.pumpKey,
        pourDate: state.pourDate,
      );
      final cleared = rmcSelectionCleared(
        previousGrade: state.gradeKey,
        previousPump: state.pumpKey,
        previousPourDate: state.pourDate,
        next: next,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          listing: listing,
          gradeKey: next.gradeKey,
          pumpKey: next.pumpKey,
          pourDate: next.pourDate,
          optionsMessage: cleared
              ? 'This provider updated the available options. Review your grade, quantity, pump, and pour date, then request a quote again.'
              : '',
          errorMessage: message,
          errorTick: state.errorTick + 1,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      if (error.statusCode == 404) {
        emit(
          state.copyWith(
            isSubmitting: false,
            unavailable: true,
            loadError: 'This provider is no longer available.',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: message,
          errorTick: state.errorTick + 1,
        ),
      );
    } catch (_) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: message,
          errorTick: state.errorTick + 1,
        ),
      );
    }
  }

  Future<({String name, String mobile})> _accountContact() async {
    String name = '';
    String mobile = '';
    try {
      final profile = await profileRepository.getProfile();
      name = profile.name.trim();
      mobile = _validMobile(profile.mobile);
    } catch (_) {}

    if (mobile.isEmpty) {
      try {
        mobile = _validMobile(AppPreferences.getUserMobile() ?? '');
      } catch (_) {}
    }
    return (name: name, mobile: mobile);
  }

  String _validMobile(String raw) {
    final normalized = normalizeIndianMobile(raw);
    if (AppValidator.mobile(normalized) == null) return normalized;
    return '';
  }
}
