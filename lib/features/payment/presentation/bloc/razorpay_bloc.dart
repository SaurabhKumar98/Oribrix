import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/payment/domain/repository/razorpay_repository.dart';
import 'package:housizy/features/payment/presentation/bloc/razorpay_event.dart';
import 'package:housizy/features/payment/presentation/bloc/razorpay_state.dart';

class RazorpayBloc extends Bloc<RazorpayEvent, RazorpayState> {
  final RazorpayRepository repository;

  RazorpayBloc(this.repository) : super(const RazorpayState()) {
    on<CreateRazorpayOrder>(_onCreateOrder);
    on<VerifyRazorpayPayment>(_onVerifyPayment);
    on<RazorpayPaymentFailed>(_onPaymentFailed);
    on<CreateRFQOrder>(_onCreateRFQOrder);
  }

  Future<void> _onCreateOrder(
    CreateRazorpayOrder event,
    Emitter<RazorpayState> emit,
  ) async {
    emit(
      state.copyWith(loading: true, paymentSuccess: false, clearError: true),
    );

    try {
      final response = await repository.createOrder(
        notes: event.notes,
        addressId: event.addressId,
        siteId: event.siteId,
        couponId: event.couponId,
      );

      if (!response.success || response.data == null) {
        emit(state.copyWith(loading: false, errorMessage: response.message));
        return;
      }

      emit(
        state.copyWith(
          loading: false,
          orderData: response.data,
          successMessage: response.message,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onCreateRFQOrder(
    CreateRFQOrder event,
    Emitter<RazorpayState> emit,
  ) async {
    emit(
      state.copyWith(loading: true, paymentSuccess: false, clearError: true),
    );

    try {
      final response = await repository.createRFQorder(rfqId: event.rfqId);

      if (!response.success || response.data == null) {
        emit(state.copyWith(loading: false, errorMessage: response.message));
        return;
      }

      emit(
        state.copyWith(
          loading: false,
          orderData: response.data,
          successMessage: response.message,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onVerifyPayment(
    VerifyRazorpayPayment event,
    Emitter<RazorpayState> emit,
  ) async {
    emit(state.copyWith(verifying: true, clearError: true));

    try {
      final response = await repository.verifyPayment(
        razorpayOrderId: event.razorpayOrderId,
        razorpayPaymentId: event.razorpayPaymentId,
        razorpaySignature: event.razorpaySignature,
      );

      if (!response.success) {
        emit(
          state.copyWith(
            verifying: false,
            paymentSuccess: false,
            errorMessage: response.message,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          verifying: false,
          paymentSuccess: true,
          successMessage: response.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          verifying: false,
          paymentSuccess: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onPaymentFailed(
    RazorpayPaymentFailed event,
    Emitter<RazorpayState> emit,
  ) {
    emit(
      state.copyWith(
        loading: false,
        verifying: false,
        paymentSuccess: false,
        errorMessage: event.message,
      ),
    );
  }
}
