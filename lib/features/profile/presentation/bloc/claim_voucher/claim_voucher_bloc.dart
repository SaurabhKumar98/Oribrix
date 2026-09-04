import 'package:flutter/widgets.dart';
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
    on<onLoadMoreApprovedVouchers>(_onLoadMore);
  }

  Future<void> _onLoadApprovedVouchers(
    LoadApprovedVouchers event,
    Emitter<ClaimVoucherState> emit,
  ) async {
    await _loadApprovedVouchers(emit, page: 1, isInitialLoad: true);
  }

  Future<void> _loadApprovedVouchers(
    Emitter<ClaimVoucherState> emit, {
    required int page,
    required bool isInitialLoad,
  }) async {
    try {
      if (isInitialLoad) {
        emit(
          state.copyWith(isLoading: true, clearError: true, clearSuccess: true),
        );
      } else {
        emit(state.copyWith(isPaginationLoading: true, clearError: true));
      }

      final response = await repository.getApprovedVouchers(page: page);

      final newData = response.data.vouchers;
      final pagination = response.data.pagination;

      final hasMore = pagination.page < pagination.totalPages;

      debugPrint(
        'Approved Vouchers - Page: ${pagination.page}/${pagination.totalPages}',
      );

      if (isInitialLoad) {
        emit(
          state.copyWith(
            isLoading: false,
            isPaginationLoading: false,
            approvedVouchers: newData,
            page: pagination.page,
            hasMore: hasMore,
            clearError: true,
            clearSuccess: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            isPaginationLoading: false,
            approvedVouchers: [...state.approvedVouchers, ...newData],
            page: pagination.page,
            hasMore: hasMore,
            clearError: true,
            clearSuccess: true,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          isPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    onLoadMoreApprovedVouchers event,
    Emitter<ClaimVoucherState> emit,
  ) async {
    if (state.isPaginationLoading || !state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    debugPrint('Loading approved vouchers page: $nextPage');

    await _loadApprovedVouchers(emit, page: nextPage, isInitialLoad: false);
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
          successMessage: response.message,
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
