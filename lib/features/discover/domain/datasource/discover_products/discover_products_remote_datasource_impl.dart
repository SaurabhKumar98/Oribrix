import 'package:housizy/features/discover/domain/datasource/discover_products/discover_products_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_vendor_model.dart';

class DiscoverProductsRemoteDatasourceImpl
    implements DiscoverProductsRemoteDatasource {
  @override
  Future<List<DiscoverProductModel>> getProducts(String category) async {
    await Future.delayed(const Duration(milliseconds: 300));

    switch (category.toLowerCase()) {
      case 'cement':
        return _cementProducts();

      case 'steel & tmt':
        return _steelProducts();

      case 'aggregates':
        return _aggregateProducts();

      case 'bricks':
        return _brickProducts();

      case 'paint':
        return _paintProducts();

      case 'tiles':
        return _tileProducts();

      default:
        return _cementProducts();
    }
  }

  List<DiscoverProductModel> _cementProducts() {
    return [
      DiscoverProductModel(
        name: 'UltraTech PPC',
        image: 'assets/images/cement.png',
        subtitle: '43 Grade · ISI',
        rating: 4.8,
        vendors: 3,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Whitefield Hub',
            tag: 'Express',
            price: '₹385',
            oldPrice: '₹420',
            eta: '60 min',
            stock: 'In stock',
            rating: 4.9,
          ),

          DiscoverVendorModel(
            name: 'Sarjapur Depot',
            tag: '',
            price: '₹378',
            oldPrice: '₹420',
            eta: 'Today 4 PM',
            stock: '240 bags',
            rating: 4.7,
          ),
        ],
      ),

      DiscoverProductModel(
        name: 'ACC Gold',
        image: 'assets/images/cement.png',
        subtitle: '53 Grade · ISI',
        rating: 4.7,
        vendors: 2,

        suppliers: const [
          DiscoverVendorModel(
            name: 'KR Puram Hub',
            tag: '',
            price: '₹392',
            oldPrice: '₹425',
            eta: '75 min',
            stock: 'In stock',
            rating: 4.8,
          ),
        ],
      ),
    ];
  }

  List<DiscoverProductModel> _steelProducts() {
    return [
      DiscoverProductModel(
        name: 'TATA Tiscon 12mm',
        image: 'assets/images/steel.png',
        subtitle: 'Fe550D · ISI',
        rating: 4.9,
        vendors: 4,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Electronic City',
            tag: 'Bulk',
            price: '₹68,500',
            oldPrice: '₹71,000',
            eta: 'Today',
            stock: '12 tons',
            rating: 4.9,
          ),

          DiscoverVendorModel(
            name: 'Whitefield Steel',
            tag: '',
            price: '₹67,900',
            oldPrice: '₹70,500',
            eta: 'Tomorrow',
            stock: '8 tons',
            rating: 4.7,
          ),
        ],
      ),

      DiscoverProductModel(
        name: 'JSW NeoSteel',
        image: 'assets/images/steel.png',
        subtitle: 'Fe500D',
        rating: 4.8,
        vendors: 2,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Sarjapur Yard',
            tag: 'Express',
            price: '₹69,200',
            oldPrice: '₹72,000',
            eta: '90 min',
            stock: 'Available',
            rating: 4.8,
          ),
        ],
      ),
    ];
  }

  List<DiscoverProductModel> _aggregateProducts() {
    return [
      DiscoverProductModel(
        name: 'M-Sand',
        image: 'assets/images/aggregrates.png',
        subtitle: 'Premium Grade',
        rating: 4.6,
        vendors: 5,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Hosur Plant',
            tag: '',
            price: '₹5,200',
            oldPrice: '₹5,800',
            eta: 'Today',
            stock: '15 tons',
            rating: 4.7,
          ),
        ],
      ),

      DiscoverProductModel(
        name: '20mm Jelly',
        image: 'assets/images/aggregrates.png',
        subtitle: 'Crushed Stone',
        rating: 4.5,
        vendors: 3,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Bidadi Crusher',
            tag: 'Bulk',
            price: '₹4,850',
            oldPrice: '₹5,100',
            eta: 'Tomorrow',
            stock: '20 tons',
            rating: 4.5,
          ),
           DiscoverVendorModel(
            name: 'Bangalore Crusher',
            tag: 'Small',
            price: '₹2,000',
            oldPrice: '₹3,100',
            eta: 'Today 4 PM',
            stock: '10 tons',
            rating: 4.8,
          ),
        ],
      ),
    ];
  }

  List<DiscoverProductModel> _brickProducts() {
    return [
      DiscoverProductModel(
        name: 'Red Clay Bricks',
        image: 'assets/images/bricks.png',
        subtitle: 'Machine Made',
        rating: 4.7,
        vendors: 6,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Mysore Bricks',
            tag: '',
            price: '₹8.5',
            oldPrice: '₹10',
            eta: 'Today',
            stock: '50,000 pcs',
            rating: 4.8,
          ),
        ],
      ),

      DiscoverProductModel(
        name: 'AAC Blocks',
        image: 'assets/images/bricks.png',
        subtitle: 'Lightweight Blocks',
        rating: 4.8,
        vendors: 4,

        suppliers: const [
          DiscoverVendorModel(
            name: 'AAC Depot',
            tag: 'Express',
            price: '₹72',
            oldPrice: '₹85',
            eta: '2 hrs',
            stock: 'Available',
            rating: 4.8,
          ),
        ],
      ),
    ];
  }

  List<DiscoverProductModel> _paintProducts() {
    return [
      DiscoverProductModel(
        name: 'Asian Paints Royale',
        image: 'assets/images/paint.png',
        subtitle: 'Luxury Emulsion',
        rating: 4.9,
        vendors: 5,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Color World',
            tag: '',
            price: '₹4,200',
            oldPrice: '₹4,850',
            eta: 'Today',
            stock: 'In stock',
            rating: 4.9,
          ),
        ],
      ),

      DiscoverProductModel(
        name: 'Birla White Putty',
        image: 'assets/images/paint.png',
        subtitle: 'Wall Putty',
        rating: 4.6,
        vendors: 3,

        suppliers: const [
          DiscoverVendorModel(
            name: 'MG Road Paints',
            tag: '',
            price: '₹980',
            oldPrice: '₹1,150',
            eta: '90 min',
            stock: 'Available',
            rating: 4.6,
          ),
        ],
      ),
    ];
  }

  List<DiscoverProductModel> _tileProducts() {
    return [
      DiscoverProductModel(
        name: 'Kajaria Floor Tiles',
        image: 'assets/images/tiles.png',
        subtitle: '600x600mm',
        rating: 4.8,
        vendors: 4,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Tile Studio',
            tag: '',
            price: '₹58/sqft',
            oldPrice: '₹70/sqft',
            eta: 'Tomorrow',
            stock: '1200 sqft',
            rating: 4.8,
          ),
        ],
      ),

      DiscoverProductModel(
        name: 'Somany Wall Tiles',
        image: 'assets/images/tiles.png',
        subtitle: 'Gloss Finish',
        rating: 4.7,
        vendors: 3,

        suppliers: const [
          DiscoverVendorModel(
            name: 'Whitefield Tiles',
            tag: 'Express',
            price: '₹52/sqft',
            oldPrice: '₹64/sqft',
            eta: '3 hrs',
            stock: 'Available',
            rating: 4.7,
          ),
        ],
      ),
    ];
  }
}
