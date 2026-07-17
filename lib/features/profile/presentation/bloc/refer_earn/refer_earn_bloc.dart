import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/refer_earn/refer_earn_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_event.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_state.dart';

class ReferEarnBloc extends Bloc<ReferEarnEvent, ReferEarnState> {
  final ReferEarnRepository repository;

  ReferEarnBloc(this.repository) : super(const ReferEarnState()) {
    on<ReferEarnInitialLoaded>(_onLoaded);
    on<CopyReferralCodePressed>(_onCopyReferralCode);
    on<ReferEarnMessagesCleared>(_onMessagesCleared);
  }

  Future<void> _onLoaded(
    ReferEarnInitialLoaded event,
    Emitter<ReferEarnState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    final result = await repository.getReferEarnData();

    if (result.success) {
      emit(state.copyWith(isLoading: false, data: result));
    } else {
      emit(state.copyWith(isLoading: false, errorMessage: result.message));
    }
  }

  Future<void> _onCopyReferralCode(
    CopyReferralCodePressed event,
    Emitter<ReferEarnState> emit,
  ) async {
    final code = state.referral?.myReferralCode;

    if (code == null || code.isEmpty) {
      emit(state.copyWith(errorMessage: "Referral code not available."));
      return;
    }

    await Clipboard.setData(ClipboardData(text: code));

    emit(
      state.copyWith(
        copied: true,
        successMessage: "Referral code copied successfully.",
      ),
    );
  }

  void _onMessagesCleared(
    ReferEarnMessagesCleared event,
    Emitter<ReferEarnState> emit,
  ) {
    emit(state.copyWith(copied: false, clearError: true, clearSuccess: true));
  }
}
