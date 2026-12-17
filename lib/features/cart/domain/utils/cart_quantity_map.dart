import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';

/// productId → quantity currently in the cart.
/// Returns `null` if the cart request failed (caller should keep existing counts).
Future<Map<String, int>?> fetchCartQuantityMap(CartRepository repository) async {
  if (!GuestAccess.isSignedIn) return const {};
  try {
    final cart = await repository.getCart();
    final map = <String, int>{};
    for (final item in cart.data?.items ?? const []) {
      if (item.productId.isEmpty) continue;
      map[item.productId] = item.quantity;
    }
    return map;
  } catch (_) {
    return null;
  }
}
