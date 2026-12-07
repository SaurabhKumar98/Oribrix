import 'package:flutter/foundation.dart';

/// Lets an open cart reload when an RFQ is accepted in the background.
class CartRefreshSignal extends ChangeNotifier {
  CartRefreshSignal._();

  static final CartRefreshSignal instance = CartRefreshSignal._();

  void notifyRefresh() {
    notifyListeners();
  }
}
