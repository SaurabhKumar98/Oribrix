import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_price_tier_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_spec_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/seller_model.dart';

class ProductDetailsModel extends Equatable {
  final String brand;
  final String name;
  final String subtitle;
  final String image;
  final List<String> gallery;
  final double rating;
  final int reviews;
  final int soldCount;
  final String certification;
  final String price;
  final String oldPrice;
  final List<ProductPriceTierModel> tiers;
  final List<ProductSpecModel> specs;
  final SellerModel seller;

  const ProductDetailsModel({
    required this.brand,
    required this.name,
    required this.subtitle,
    required this.image,
    required this.gallery,
    required this.rating,
    required this.reviews,
    required this.soldCount,
    required this.certification,
    required this.price,
    required this.oldPrice,
    required this.tiers,
    required this.specs,
    required this.seller,
  });

  @override
  List<Object?> get props => [
    brand,
    name,
    subtitle,
    image,
    gallery,
    rating,
    reviews,
    soldCount,
    certification,
    price,
    oldPrice,
    tiers,
    specs,
    seller,
  ];
}
