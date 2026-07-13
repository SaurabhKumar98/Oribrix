class DeliveredOrderModel {
  final String orderId;
  final String deliveredTime;
  final String deliveredDate;
  final String invoiceTitle;
  final String invoiceSubtitle;
  final String referralCode;

  const DeliveredOrderModel({
    required this.orderId,
    required this.deliveredTime,
    required this.deliveredDate,
    required this.invoiceTitle,
    required this.invoiceSubtitle,
    required this.referralCode,
  });
}
