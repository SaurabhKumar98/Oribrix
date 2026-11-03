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

  const CreateRazorpayOrder({
    this.notes = 'Online payment',
    this.addressId,
    this.siteId,
    this.couponId,
  });

  @override
  List<Object?> get props => [notes, addressId, siteId, couponId];
}

class VerifyRazorpayPayment extends RazorpayEvent {
  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;

  const VerifyRazorpayPayment({
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
  });

  @override
  List<Object?> get props => [
    razorpayOrderId,
    razorpayPaymentId,
    razorpaySignature,
  ];
}

class RazorpayPaymentFailed extends RazorpayEvent {
  final String message;

  const RazorpayPaymentFailed(this.message);

  @override
  List<Object?> get props => [message];
}

class CreateRFQOrder extends RazorpayEvent {
  final String rfqId;

  const CreateRFQOrder({required this.rfqId});

  @override
  List<Object?> get props => [rfqId];
}
