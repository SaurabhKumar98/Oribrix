import 'package:housizy/features/cart/domain/datasource/cart_remote_datasource.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/domain/models/cart_summary_model.dart';
import 'package:housizy/features/cart/domain/models/express_quote_model.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDatasource remoteDatasource;

  CartRepositoryImpl(this.remoteDatasource);

  @override
  Future<CartResponseModel> getCart({String? rfqId}) {
    return remoteDatasource.getCart(rfqId: rfqId);
  }

  @override
  Future<CartResponseModel> updateCart({
    required UpdateCartRequestModel request,
  }) {
    return remoteDatasource.updateCart(request: request);
  }

  @override
  Future<void> removeCartItem(String cartItemId) {
    return remoteDatasource.removeCartItem(cartItemId);
  }

  @override
  Future<CartResponseModel> updateCartInstructions(Map<String, dynamic> body) {
    return remoteDatasource.updateCartInstructions(body: body);
  }

  @override
  Future<String> placeOrder({required Map<String, dynamic> body}) {
    return remoteDatasource.placeOrder(body: body);
  }

  @override
  Future<CartSummaryModel> getCartSummary({String? rfqId}) async {
    return remoteDatasource.getCartSummary(rfqId: rfqId);
  }

  @override
  Future<QuotationDeliveryUpdate> calculateDeliveryCharges({
    required double lat,
    required double lng,
    required bool isExpressOpted,
    required String rfqId,
  }) {
    return remoteDatasource.calculateDeliveryCharges(
      lat: lat,
      lng: lng,
      isExpressOpted: isExpressOpted,
      rfqId: rfqId,
    );
  }

  @override
  Future<ExpressQuoteModel> fetchExpressQuote({String? couponId}) {
    return remoteDatasource.fetchExpressQuote(couponId: couponId);
  }
}
