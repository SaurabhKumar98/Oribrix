import 'package:housizy/features/discover/domain/models/cart/cart_change_response_model.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';
import 'package:housizy/features/quantity_selector/domain/datasource/quantity_selector_datasource.dart';
import 'package:housizy/features/quantity_selector/domain/repository/quantity_selector_repository.dart';

class QuantitySelectorRepositoryImpl implements QuantitySelectorRepository {
  final QuantitySelectorDatasource datasource;
  QuantitySelectorRepositoryImpl(this.datasource);

  @override
  Future<CartResponseModel> updateCart({
    required UpdateCartRequestModel request,
  }) {
    return datasource.updateCart(request: request);
  }
}
