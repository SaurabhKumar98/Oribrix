import 'package:equatable/equatable.dart';

class ReferralResponseModel extends Equatable {
  final bool success;
  final String message;
  final ReferralData data;

  const ReferralResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ReferralResponseModel.fromJson(Map<String, dynamic> json) {
    return ReferralResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: ReferralData.fromJson(json['data'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class ReferralData extends Equatable {
  final String title;
  final String description;
  final int rewardAmount;
  final int refereeRewardAmount;
  final int minOrderValue;
  final int voucherValidityDays;
  final String myReferralCode;
  final int totalInvited;
  final int successfulInvites;
  final int moneyEarned;
  final List<ReferralVoucher> vouchers;
  final List<RelatedInvitedPerson> relatedInvitedPeople;

  const ReferralData({
    required this.title,
    required this.description,
    required this.rewardAmount,
    required this.refereeRewardAmount,
    required this.minOrderValue,
    required this.voucherValidityDays,
    required this.myReferralCode,
    required this.totalInvited,
    required this.successfulInvites,
    required this.moneyEarned,
    required this.vouchers,
    required this.relatedInvitedPeople,
  });

  factory ReferralData.fromJson(Map<String, dynamic> json) {
    return ReferralData(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      rewardAmount: _toInt(json['rewardAmount']),
      refereeRewardAmount: _toInt(json['refereeRewardAmount']),
      minOrderValue: _toInt(json['minOrderValue']),
      voucherValidityDays: _toInt(json['voucherValidityDays']),
      myReferralCode: json['myReferralCode'] ?? '',
      totalInvited: _toInt(json['totalInvited']),
      successfulInvites: _toInt(json['successfulInvites']),
      moneyEarned: _toInt(json['moneyEarned']),
      vouchers: (json['vouchers'] as List<dynamic>?)
              ?.map((e) => ReferralVoucher.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      relatedInvitedPeople: (json['relatedInvitedPeople'] as List<dynamic>?)
              ?.map((e) =>
                  RelatedInvitedPerson.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [
        title,
        description,
        rewardAmount,
        refereeRewardAmount,
        minOrderValue,
        voucherValidityDays,
        myReferralCode,
        totalInvited,
        successfulInvites,
        moneyEarned,
        vouchers,
        relatedInvitedPeople,
      ];
}

enum VoucherStatus {
  active,
  used,
  expired,
  unknown;

  static VoucherStatus from(String? v) {
    switch (v?.toUpperCase()) {
      case 'ACTIVE':
        return VoucherStatus.active;
      case 'USED':
        return VoucherStatus.used;
      case 'EXPIRED':
        return VoucherStatus.expired;
      default:
        return VoucherStatus.unknown;
    }
  }
}

class ReferralVoucher extends Equatable {
  final String voucherId;
  final String uniqueId;
  final String name;
  final int amount;
  final String discountType;
  final int minOrderValue;
  final VoucherStatus status;
  final bool isUsed;
  final DateTime? expiryDate;
  final DateTime? usedAt;
  final String source;
  final DateTime? createdAt;

  const ReferralVoucher({
    required this.voucherId,
    required this.uniqueId,
    required this.name,
    required this.amount,
    required this.discountType,
    required this.minOrderValue,
    required this.status,
    required this.isUsed,
    required this.expiryDate,
    required this.usedAt,
    required this.source,
    required this.createdAt,
  });

  factory ReferralVoucher.fromJson(Map<String, dynamic> json) {
    return ReferralVoucher(
      voucherId: json['voucherId'] ?? '',
      uniqueId: json['uniqueId'] ?? '',
      name: json['name'] ?? '',
      amount: _toInt(json['amount']),
      discountType: json['discountType'] ?? 'flat',
      minOrderValue: _toInt(json['minOrderValue']),
      status: VoucherStatus.from(json['status']),
      isUsed: json['isUsed'] ?? false,
      expiryDate: _toDate(json['expiryDate']),
      usedAt: _toDate(json['usedAt']),
      source: json['source'] ?? '',
      createdAt: _toDate(json['createdAt']),
    );
  }

  @override
  List<Object?> get props => [
        voucherId, uniqueId, name, amount, discountType, minOrderValue,
        status, isUsed, expiryDate, usedAt, source, createdAt,
      ];
}

class RelatedInvitedPerson extends Equatable {
  final String fullName;
  final String photo;
  final int amount;
  final bool hasPlacedFirstOrder;
  final DateTime? joinedAt;

  const RelatedInvitedPerson({
    required this.fullName,
    required this.photo,
    required this.amount,
    required this.hasPlacedFirstOrder,
    required this.joinedAt,
  });

  factory RelatedInvitedPerson.fromJson(Map<String, dynamic> json) {
    return RelatedInvitedPerson(
      fullName: json['fullName'] ?? '',
      photo: json['photo'] ?? '',
      amount: _toInt(json['amount']),
      hasPlacedFirstOrder: json['hasPlacedFirstOrder'] ?? false,
      joinedAt: _toDate(json['joinedAt']),
    );
  }

  @override
  List<Object?> get props =>
      [fullName, photo, amount, hasPlacedFirstOrder, joinedAt];
}

int _toInt(dynamic v) => (v as num?)?.toInt() ?? 0;

DateTime? _toDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();