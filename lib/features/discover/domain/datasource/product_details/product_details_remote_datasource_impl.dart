import 'package:housizy/features/discover/domain/datasource/product_details/product_details_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_price_tier_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_spec_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/seller_model.dart';

class ProductDetailsRemoteDatasourceImpl
    implements ProductDetailsRemoteDatasource {
  @override
  Future<ProductDetailsModel> getProductDetails(String productName) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ProductDetailsModel(
      brand: 'Somany',
      name: productName,
      subtitle: 'Grade: 800×800',
      image: 'assets/images/tiles.png',
      gallery: const [
        'assets/images/tiles.png',
        'assets/images/tiles.png',
        'assets/images/tiles.png',
      ],
      rating: 4.7,
      reviews: 1284,
      soldCount: 412,
      certification: 'BIS',
      price: '₹62',
      oldPrice: '₹72',
      tiers: const [
        ProductPriceTierModel(quantity: '1+', price: '₹62'),
        ProductPriceTierModel(quantity: '50+', price: '₹60'),
        ProductPriceTierModel(quantity: '200+', price: '₹57'),
      ],
      specs: const [
        ProductSpecModel(title: 'Brand', value: 'Somany'),
        ProductSpecModel(title: 'Grade', value: '800×800'),
        ProductSpecModel(title: 'Packaging', value: 'Carton'),
        ProductSpecModel(title: 'Certification', value: 'BIS IS 1489'),
        ProductSpecModel(title: 'Country', value: 'India'),
      ],
      seller: const SellerModel(
        name: 'Ceramic House',
        rating: 4.7,
        verified: 'KYC Verified',
        onTime: '96% on-time',
      ),
    );
  }
}
