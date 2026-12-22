import 'package:equatable/equatable.dart';

class ExpressQuoteModel extends Equatable {
  final bool available;
  final String quoteId;
  final double deliveryCharge;
  final double payableAmount;
  final bool isCodAvailable;
  final String? codUnavailableReason;
  final DateTime? expiresAt;
  final String contextKey;
  final String? message;
  final int? estimatedDeliveryMinutes;

  const ExpressQuoteModel({
    required this.available,
    required this.quoteId,
    required this.deliveryCharge,
    required this.payableAmount,
    required this.isCodAvailable,
    this.codUnavailableReason,
    this.expiresAt,
    this.contextKey = '',
    this.message,
    this.estimatedDeliveryMinutes,
  });

  bool get isExpired {
    final expiry = expiresAt;
    if (expiry == null) return false;
    return !expiry.isAfter(DateTime.now());
  }

  ExpressQuoteModel withContext(String contextKey) {
    return ExpressQuoteModel(
      available: available,
      quoteId: quoteId,
      deliveryCharge: deliveryCharge,
      payableAmount: payableAmount,
      isCodAvailable: isCodAvailable,
      codUnavailableReason: codUnavailableReason,
      expiresAt: expiresAt,
      contextKey: contextKey,
      message: message,
      estimatedDeliveryMinutes: estimatedDeliveryMinutes,
    );
  }

  factory ExpressQuoteModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map ? Map<String, dynamic>.from(data) : json;
    final quoteId = map['quoteId']?.toString().trim() ?? '';
    final reason = map['codUnavailableReason']?.toString().trim() ?? '';
    final expiresRaw = map['expiresAt']?.toString().trim() ?? '';
    final message = json['message']?.toString().trim() ?? '';
    final minutes = _minutes(
      map['estimatedDeliveryMinutes'] ?? json['estimatedDeliveryMinutes'],
    );

    return ExpressQuoteModel(
      available: json['success'] != false && quoteId.isNotEmpty,
      quoteId: quoteId,
      deliveryCharge: _money(map['deliveryCharge']),
      payableAmount: _money(map['payableAmount']),
      isCodAvailable: map['isCodAvailable'] == true,
      codUnavailableReason: reason.isEmpty ? null : reason,
      expiresAt: expiresRaw.isEmpty ? null : DateTime.tryParse(expiresRaw),
      message: message.isEmpty ? null : message,
      estimatedDeliveryMinutes: minutes != null && minutes > 0 ? minutes : null,
    );
  }

  @override
  List<Object?> get props => [
    available,
    quoteId,
    deliveryCharge,
    payableAmount,
    isCodAvailable,
    codUnavailableReason,
    expiresAt,
    contextKey,
    message,
    estimatedDeliveryMinutes,
  ];
}

class ExpressCheckoutConfirmation extends Equatable {
  final String paymentMethod;
  final String? deliveryDate;
  final String? notes;
  final String quoteId;
  final double payableAmount;
  final double deliveryCharge;

  const ExpressCheckoutConfirmation({
    required this.paymentMethod,
    this.deliveryDate,
    this.notes,
    required this.quoteId,
    required this.payableAmount,
    required this.deliveryCharge,
  });

  @override
  List<Object?> get props => [
    paymentMethod,
    deliveryDate,
    notes,
    quoteId,
    payableAmount,
    deliveryCharge,
  ];
}

double _money(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

int? _minutes(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '');
}
