import 'package:equatable/equatable.dart';

class GSTResponseModel extends Equatable {
  final bool success;
  final String message;
  final GSTData data;

  const GSTResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory GSTResponseModel.fromJson(Map<String, dynamic> json) {
    return GSTResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: GSTData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data.toJson()};
  }

  @override
  List<Object?> get props => [success, message, data];
}

class GSTData extends Equatable {
  final String legalName;
  final String gstin;
  final String pan;
  final String billingState;
  final String billingAddress;
  final String gstCertificateUrl;
  final String panCardUrl;
  final String tradeLicenseUrl;
  final bool isVerified;

  const GSTData({
    required this.legalName,
    required this.gstin,
    required this.pan,
    required this.billingState,
    required this.billingAddress,
    required this.gstCertificateUrl,
    required this.panCardUrl,
    required this.tradeLicenseUrl,
    required this.isVerified,
  });

  factory GSTData.fromJson(Map<String, dynamic> json) {
    return GSTData(
      legalName: json['legalName'] ?? '',
      gstin: json['gstin'] ?? '',
      pan: json['pan'] ?? '',
      billingState: json['billingState'] ?? '',
      billingAddress: json['billingAddress'] ?? '',
      gstCertificateUrl: json['gstCertificateUrl'] ?? '',
      panCardUrl: json['panCardUrl'] ?? '',
      tradeLicenseUrl: json['tradeLicenseUrl'] ?? '',
      isVerified: json['isVerified'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'legalName': legalName,
      'gstin': gstin,
      'pan': pan,
      'billingState': billingState,
      'billingAddress': billingAddress,
      'gstCertificateUrl': gstCertificateUrl,
      'panCardUrl': panCardUrl,
      'tradeLicenseUrl': tradeLicenseUrl,
      'isVerified': isVerified,
    };
  }

  @override
  List<Object?> get props => [
    legalName,
    gstin,
    pan,
    billingState,
    billingAddress,
    gstCertificateUrl,
    panCardUrl,
    tradeLicenseUrl,
    isVerified,
  ];
}
