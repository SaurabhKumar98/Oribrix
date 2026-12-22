import 'package:equatable/equatable.dart';

abstract class RazorpayEvent extends Equatable {
  const RazorpayEvent();

  @override
  List<Object?> get props => [];
}

class CreateRazorpayOrder extends RazorpayEvent {
  final String notes;
  final String? addressId;
  final String? siteId;
  final String? couponId;
  final String? deliveryDate;
  final String? rfqId;
  final String? deliveryMethod;
  final String? expressQuoteId;

  const CreateRazorpayOrder({
    this.notes = 'Online payment',
    this.addressId,
    this.siteId,
    this.couponId,
    this.deliveryDate,
    this.rfqId,
    this.deliveryMethod,
    this.expressQuoteId,
  });

  @override
  List<Object?> get props => [
    notes,
    addressId,
    siteId,
    couponId,
    deliveryDate,
    rfqId,
    deliveryMethod,
    expressQuoteId,
  ];
}

class VerifyRazorpayPayment extends RazorpayEvent {
  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;
  final bool isRfqPayment;

  const VerifyRazorpayPayment({
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
    this.isRfqPayment = false,
  });

  @override
  List<Object?> get props => [
    razorpayOrderId,
    razorpayPaymentId,
    razorpaySignature,
    isRfqPayment,
  ];
}

class RazorpayPaymentFailed extends RazorpayEvent {
  final String message;
  final String? razorpayOrderId;
  final bool reportRfqFailure;

  const RazorpayPaymentFailed(
    this.message, {
    this.razorpayOrderId,
    this.reportRfqFailure = false,
  });

  @override
  List<Object?> get props => [message, razorpayOrderId, reportRfqFailure];
}

class CreateRFQOrder extends RazorpayEvent {
  final String rfqId;

  const CreateRFQOrder({required this.rfqId});

  @override
  List<Object?> get props => [rfqId];
}
