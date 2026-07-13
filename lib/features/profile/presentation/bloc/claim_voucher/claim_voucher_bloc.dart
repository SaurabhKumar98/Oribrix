import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_coupon_response_model.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_event.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_state.dart';

class ClaimVoucherBloc extends Bloc<ClaimVoucherEvent, ClaimVoucherState> {
  ClaimVoucherBloc() : super(const ClaimVoucherState()) {
    on<LoadApprovedCoupons>(_onLoadApprovedCoupons);

    on<CouponImagePicked>(_onImagePicked);

    on<CouponImageRemoved>(_onImageRemoved);

    on<ClaimVoucherSubmitted>(_onClaimSubmitted);

    on<ClaimVoucherMessagesCleared>(_onMessagesCleared);
  }

  Future<void> _onLoadApprovedCoupons(
    LoadApprovedCoupons event,
    Emitter<ClaimVoucherState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    await Future.delayed(const Duration(milliseconds: 500));

    emit(
      state.copyWith(
        isLoading: false,
        approvedCoupons: const [
          ApprovedCouponModel(
            id: "1",
            voucherCode: "HXR2458",
            voucherImage: "",
            amount: 500,
            status: "Approved",
            approvedDate: "08 Jul 2026",
          ),
          ApprovedCouponModel(
            id: "2",
            voucherCode: "HXR7812",
            voucherImage: "",
            amount: 1000,
            status: "Approved",
            approvedDate: "04 Jul 2026",
          ),
          ApprovedCouponModel(
            id: "3",
            voucherCode: "HXR9901",
            voucherImage: "",
            amount: 250,
            status: "Approved",
            approvedDate: "28 Jun 2026",
          ),
        ],
      ),
    );
  }

  void _onImagePicked(
    CouponImagePicked event,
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
    CouponImageRemoved event,
    Emitter<ClaimVoucherState> emit,
  ) {
    emit(state.copyWith(removeImage: true));
  }

  Future<void> _onClaimSubmitted(
    ClaimVoucherSubmitted event,
    Emitter<ClaimVoucherState> emit,
  ) async {
    if (state.selectedImage == null) {
      emit(state.copyWith(errorMessage: "Please upload voucher image."));
      return;
    }

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true),
    );

    await Future.delayed(const Duration(seconds: 2));

    emit(
      state.copyWith(
        isSubmitting: false,
        successMessage: "Voucher claim request submitted successfully.",
        removeImage: true,
      ),
    );
  }

  void _onMessagesCleared(
    ClaimVoucherMessagesCleared event,
    Emitter<ClaimVoucherState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
