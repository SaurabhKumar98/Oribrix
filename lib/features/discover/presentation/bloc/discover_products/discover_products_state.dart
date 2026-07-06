import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

class DiscoverProductsState extends Equatable {
  final bool loading;
  final List<DiscoverProductModel> products;

  const DiscoverProductsState({this.loading = false, this.products = const []});

  DiscoverProductsState copyWith({
    bool? loading,
    List<DiscoverProductModel>? products,
  }) {
    return DiscoverProductsState(
      loading: loading ?? this.loading,
      products: products ?? this.products,
    );
  }

  @override
  List<Object?> get props => [loading, products];
}
