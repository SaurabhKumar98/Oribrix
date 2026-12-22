import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/payment/domain/repository/razorpay_repository.dart';
import 'package:housizy/features/payment/presentation/bloc/razorpay_bloc.dart';
import 'package:housizy/features/payment/presentation/bloc/razorpay_event.dart';
import 'package:housizy/features/payment/presentation/bloc/razorpay_state.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayPaymentButton extends StatefulWidget {
  final double amount;
  final String notes;
  final bool isRFQorder;
  final String rfqId;

  final String? addressId;
  final String? siteId;
  final String? couponId;
  final String? deliveryDate;
  final String? quotationRfqId;
  final String? deliveryMethod;
  final String? expressQuoteId;
  final VoidCallback? onFinished;
  const RazorpayPaymentButton({
    super.key,
    required this.amount,
    required this.isRFQorder,
    this.notes = 'Online payment',
    this.rfqId = '',
    this.addressId,
    this.siteId,
    this.couponId,
    this.deliveryDate,
    this.quotationRfqId,
    this.deliveryMethod,
    this.expressQuoteId,
    this.onFinished,
  });

  @override
  State<RazorpayPaymentButton> createState() => _RazorpayPaymentButtonState();
}

class _RazorpayPaymentButtonState extends State<RazorpayPaymentButton> {
  late final Razorpay _razorpay;

  bool _orderRequested = false;
  bool _razorpayOpened = false;
  bool _paymentCancelled = false;
  bool _outcomeHandled = false;
  String? _razorpayOrderId;

  @override
  void initState() {
    super.initState();

    _razorpay = Razorpay();

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _createOrder();
    });
  }

  void _createOrder() {
    if (!mounted) return;

    if (_orderRequested) {
      debugPrint("Razorpay order already requested");
      return;
    }

    _orderRequested = true;

    debugPrint("Creating Razorpay order...");

    if (widget.isRFQorder) {
      context.read<RazorpayBloc>().add(CreateRFQOrder(rfqId: widget.rfqId));
    } else {
      context.read<RazorpayBloc>().add(
        CreateRazorpayOrder(
          notes: widget.notes,
          addressId: widget.addressId,
          siteId: widget.siteId,
          couponId: widget.couponId,
          deliveryDate: widget.deliveryDate,
          rfqId: widget.quotationRfqId,
          deliveryMethod: widget.deliveryMethod,
          expressQuoteId: widget.expressQuoteId,
        ),
      );
    }
  }

  void _openRazorpay(RazorpayState state) {
    if (!mounted) return;

    if (_paymentCancelled) {
      debugPrint("Payment was cancelled. Razorpay will not reopen.");
      return;
    }

    if (_razorpayOpened) {
      debugPrint("Razorpay already opened");
      return;
    }

    final orderData = state.orderData;

    if (orderData == null) {
      debugPrint("Razorpay order data is null");
      return;
    }

    _razorpayOpened = true;
    final createdOrderId = orderData.razorpayOrderId.trim();
    if (createdOrderId.isNotEmpty) {
      _razorpayOrderId = createdOrderId;
    }

    final amountInPaise = (widget.amount * 100).round();
    final userMobile = AppPreferences.getUserMobile();

    print("User mobile number:$userMobile");

    final options = {
      'key': orderData.razorpayKeyId,
      'amount': amountInPaise,
      'name': 'Oribrix',
      'description': 'Order Payment',
      'order_id': orderData.razorpayOrderId,
      'currency': 'INR',
      'prefill': {'contact': userMobile ?? '9876543210'},
      'theme': {'color': '#469CD7'},
    };

    debugPrint("Opening Razorpay...");
    debugPrint("Order ID: ${orderData.razorpayOrderId}");
    debugPrint("Key ID: ${orderData.razorpayKeyId}");
    debugPrint("Amount: $amountInPaise");

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Razorpay Open Error: $e");

      _razorpayOpened = false;
      _paymentCancelled = true;
      _reportRfqFailure(e.toString());
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (!mounted) return;
    debugPrint("========== RAZORPAY SUCCESS ==========");
    debugPrint("Payment ID: ${response.paymentId}");
    debugPrint("Order ID: ${response.orderId}");
    debugPrint("Signature: ${response.signature}");

    if (response.orderId == null ||
        response.paymentId == null ||
        response.signature == null) {
      _paymentCancelled = true;
      _reportRfqFailure('Payment cancelled by user');
      return;
    }

    _outcomeHandled = true;
    final orderId = response.orderId!.trim().isNotEmpty
        ? response.orderId!.trim()
        : (_razorpayOrderId ?? '');
    if (orderId.isNotEmpty) {
      _razorpayOrderId = orderId;
    }

    context.read<RazorpayBloc>().add(
      VerifyRazorpayPayment(
        razorpayOrderId: orderId,
        razorpayPaymentId: response.paymentId!,
        razorpaySignature: response.signature!,
        isRfqPayment: widget.isRFQorder,
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    debugPrint("========== RAZORPAY FAILED ==========");
    debugPrint("Code: ${response.code}");
    debugPrint("Message: ${response.message}");

    _razorpayOpened = false;
    _paymentCancelled = true;

    final message = response.message?.trim();
    _reportRfqFailure(
      message == null || message.isEmpty
          ? 'Payment cancelled by user'
          : message,
    );
  }

  void _reportRfqFailure(String reason) {
    if (_outcomeHandled) return;
    if (!mounted) return;

    final orderId = _razorpayOrderId?.trim() ?? '';
    _outcomeHandled = true;
    context.read<RazorpayBloc>().add(
      RazorpayPaymentFailed(
        reason,
        razorpayOrderId: orderId.isEmpty ? null : orderId,
        reportRfqFailure: orderId.isNotEmpty,
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint("External Wallet: ${response.walletName}");
  }

  @override
  void dispose() {
    _razorpay.clear();
    if (!_outcomeHandled) {
      final orderId = _razorpayOrderId?.trim() ?? '';
      if (orderId.isNotEmpty) {
        _outcomeHandled = true;
        sl<RazorpayRepository>().reportRfqPaymentFailed(
          razorpayOrderId: orderId,
          reason: 'Payment cancelled by user',
        );
        widget.onFinished?.call();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RazorpayBloc, RazorpayState>(
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          AppToast.error(context, state.errorMessage!);
          widget.onFinished?.call();
          context.pop();
          return;
        }

        if (state.orderData != null &&
            !state.loading &&
            !_razorpayOpened &&
            !_paymentCancelled) {
          _openRazorpay(state);
        }

        if (state.paymentSuccess) {
          widget.onFinished?.call();
          context.go(AppRoutes.orderPlaced);
        }
      },
      builder: (context, state) {
        if (state.loading || state.verifying) {
          return const Center(child: CircularProgressIndicator());
        }

        return const SizedBox.shrink();
      },
    );
  }
}
