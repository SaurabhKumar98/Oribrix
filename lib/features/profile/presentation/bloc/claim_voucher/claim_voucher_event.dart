import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class ClaimVoucherEvent extends Equatable {
  const ClaimVoucherEvent();

  @override
  List<Object?> get props => [];
}

class VoucherImagePicked extends ClaimVoucherEvent {
  final File image;

  const VoucherImagePicked(this.image);

  @override
  List<Object?> get props => [image];
}

class VoucherImageRemoved extends ClaimVoucherEvent {
  const VoucherImageRemoved();
}

class RequestClaimSubmitted extends ClaimVoucherEvent {
  const RequestClaimSubmitted();
}

class LoadApprovedVouchers extends ClaimVoucherEvent {
  const LoadApprovedVouchers();
}

class ClearClaimVoucherMessages extends ClaimVoucherEvent {
  const ClearClaimVoucherMessages();
}

class onLoadMoreApprovedVouchers extends ClaimVoucherEvent {
  const onLoadMoreApprovedVouchers();
}
