import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_vendor_model.dart';

class DiscoverProductModel extends Equatable {
  final String name;
  final String image;
  final String subtitle;
  final double rating;
  final int vendors;
  final List<DiscoverVendorModel> suppliers;

  const DiscoverProductModel({
    required this.name,
    required this.image,
    required this.subtitle,
    required this.rating,
    required this.vendors,
    required this.suppliers,
  });

  @override
  List<Object?> get props => [
    name,
    image,
    subtitle,
    rating,
    vendors,
    suppliers,
  ];
}
