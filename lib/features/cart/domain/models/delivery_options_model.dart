class DeliveryOptionsModel {
  final String title;
  final DateTime date;
  bool selected;

  DeliveryOptionsModel({
    required this.title,
    required this.date,
    this.selected = false,
  });
}
