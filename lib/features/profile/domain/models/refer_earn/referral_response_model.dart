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
  final String myReferralCode;
  final int totalInvited;
  final int successfulInvites;
  final int moneyEarned;
  final List<RelatedInvitedPerson> relatedInvitedPeople;

  const ReferralData({
    required this.title,
    required this.description,
    required this.myReferralCode,
    required this.totalInvited,
    required this.successfulInvites,
    required this.moneyEarned,
    required this.relatedInvitedPeople,
  });

  factory ReferralData.fromJson(Map<String, dynamic> json) {
    return ReferralData(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      myReferralCode: json['myReferralCode'] ?? '',
      totalInvited: json['totalInvited'] ?? 0,
      successfulInvites: json['successfulInvites'] ?? 0,
      moneyEarned: json['moneyEarned'] ?? 0,
      relatedInvitedPeople:
          (json['relatedInvitedPeople'] as List<dynamic>?)
              ?.map((e) => RelatedInvitedPerson.fromJson(e))
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [
    title,
    description,
    myReferralCode,
    totalInvited,
    successfulInvites,
    moneyEarned,
    relatedInvitedPeople,
  ];
}

class RelatedInvitedPerson extends Equatable {
  final String fullName;
  final String photo;
  final int amount;

  const RelatedInvitedPerson({
    required this.fullName,
    required this.photo,
    required this.amount,
  });

  factory RelatedInvitedPerson.fromJson(Map<String, dynamic> json) {
    return RelatedInvitedPerson(
      fullName: json['fullName'] ?? '',
      photo: json['photo'] ?? '',
      amount: json['amount'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [fullName, photo, amount];
}
