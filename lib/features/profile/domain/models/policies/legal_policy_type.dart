import 'package:housizy/core/constants/api_constants.dart';

enum LegalPolicyType {
  privacy,
  termsAndConditions,
  returnAndRefund,
  shipping,
  cancellation,
}

extension LegalPolicyTypeExtension on LegalPolicyType {
  String get endpoint {
    switch (this) {
      case LegalPolicyType.privacy:
        return ApiConstants.privacyPolicy;

      case LegalPolicyType.termsAndConditions:
        return ApiConstants.termsAndConditions;

      case LegalPolicyType.returnAndRefund:
        return ApiConstants.returnRefundPolicy;

      case LegalPolicyType.shipping:
        return ApiConstants.shippingPolicy;

      case LegalPolicyType.cancellation:
        return ApiConstants.cancellationPolicy;
    }
  }
}
