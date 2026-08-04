import 'package:go_router/go_router.dart';
import 'package:housizy/core/router/app_routes.dart';

class NotificationNavigation {
  static GoRouter? _router;

  static void init(GoRouter router) {
    _router = router;
  }

  static void openHome() {
    _router?.go(AppRoutes.dashboard);
  }

  static void openProduct(String? id) {
    _router?.push(AppRoutes.productDetails, extra: {"productId": id});
  }

  static void openCategory(String? id) {
    _router?.push(AppRoutes.discoverProducts, extra: {"categoryId": id});
  }

  static void openOffers() {
    openHome();
  }
}
