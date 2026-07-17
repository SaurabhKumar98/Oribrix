import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/claim_voucher/claim_voucher_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_event.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_state.dart';

class ClaimVoucherBloc extends Bloc<ClaimVoucherEvent, ClaimVoucherState> {
  final ClaimVoucherRepository repository;

  ClaimVoucherBloc(this.repository) : super(const ClaimVoucherState()) {
    on<LoadApprovedVouchers>(_onLoadApprovedVouchers);
    on<VoucherImagePicked>(_onImagePicked);
    on<VoucherImageRemoved>(_onImageRemoved);
    on<RequestClaimSubmitted>(_onRequestClaimSubmitted);
    on<ClearClaimVoucherMessages>(_onMessagesCleared);
  }

  Future<void> _onLoadApprovedVouchers(
    LoadApprovedVouchers event,
    Emitter<ClaimVoucherState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final response = await repository.getApprovedVouchers();

      emit(
        state.copyWith(
          isLoading: false,
          approvedVouchers: response.data?.data.vouchers,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onImagePicked(
    VoucherImagePicked event,
    Emitter<ClaimVoucherState> emit,
  ) {
    emit(
      state.copyWith(
        selectedImage: event.image,
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  void _onImageRemoved(
    VoucherImageRemoved event,
    Emitter<ClaimVoucherState> emit,
  ) {
    emit(state.copyWith(removeImage: true));
  }

  Future<void> _onRequestClaimSubmitted(
    RequestClaimSubmitted event,
    Emitter<ClaimVoucherState> emit,
  ) async {
    if (state.selectedImage == null) {
      emit(state.copyWith(errorMessage: "Please upload voucher image."));
      return;
    }

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true),
    );

    try {
      if (state.selectedImage == null) {
        emit(state.copyWith(errorMessage: "Please select an image"));
        return;
      }

      final response = await repository.requestClaim(
        image: state.selectedImage!,
      );

      emit(
        state.copyWith(
          isSubmitting: false,
          removeImage: true,
          successMessage: response.data?.message ?? "Requested Successfully",
        ),
      );

      add(const LoadApprovedVouchers());
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }

  void _onMessagesCleared(
    ClearClaimVoucherMessages event,
    Emitter<ClaimVoucherState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
