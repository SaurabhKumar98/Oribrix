import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class ClaimVoucherEvent extends Equatable {
  const ClaimVoucherEvent();

  @override
  List<Object?> get props => [];
}

class CouponImagePicked extends ClaimVoucherEvent {
  final File image;

  const CouponImagePicked(this.image);

  @override
  List<Object?> get props => [image];
}

class CouponImageRemoved extends ClaimVoucherEvent {
  const CouponImageRemoved();
}

class ClaimVoucherSubmitted extends ClaimVoucherEvent {
  const ClaimVoucherSubmitted();
}

class LoadApprovedCoupons extends ClaimVoucherEvent {
  const LoadApprovedCoupons();
}

class ClaimVoucherMessagesCleared extends ClaimVoucherEvent {
  const ClaimVoucherMessagesCleared();
}
