import 'package:equatable/equatable.dart';

class OneTapOrderModel extends Equatable {
  final String title;
  final String items;
  final String price;
  final List<String> products;

  const OneTapOrderModel({
    required this.title,
    required this.items,
    required this.price,
    required this.products,
  });

  factory OneTapOrderModel.fromJson(Map<String, dynamic> json) {
    return OneTapOrderModel(
      title: json['title'] ?? '',
      items: json['items'] ?? '',
      price: json['price'] ?? '',
      products: List<String>.from(json['products'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'items': items,
      'price': price,
      'products': products,
    };
  }

  @override
  List<Object?> get props => [title, items, price, products];
}
