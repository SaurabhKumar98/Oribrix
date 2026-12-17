import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';

class GuestAccess {
  GuestAccess._();

  static bool get isSignedIn {
    final token = AppPreferences.getAccessToken();
    return token != null && token.trim().isNotEmpty;
  }
}

/// One add-to-cart action remembered while the guest signs in.
class PendingCart {
  PendingCart._();

  static String? productId;
  static int? quantity;

  static void remember({required String productId, required int quantity}) {
    PendingCart.productId = productId;
    PendingCart.quantity = quantity < 0 ? 0 : quantity;
  }

  static void clear() {
    productId = null;
    quantity = null;
  }

  /// Sends the remembered item once. A second call does nothing.
  static Future<void> flush() async {
    final id = productId;
    final qty = quantity;
    if (id == null || id.isEmpty || qty == null) return;
    try {
      await sl<CartRepository>().updateCart(
        request: UpdateCartRequestModel(productId: id, quantity: qty),
      );
      await sl<CartSummaryCubit>().refresh();
    } finally {
      if (productId == id && quantity == qty) clear();
    }
  }
}

Future<bool> requireAccount(BuildContext context) async {
  if (GuestAccess.isSignedIn) return true;
  final wantsLogin = await showPleaseLoginSheet(context);
  if (wantsLogin != true || !context.mounted) return false;
  final ok = await context.push<bool>(AppRoutes.login);
  return ok == true && GuestAccess.isSignedIn;
}

Future<bool?> showPleaseLoginSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = sheetContext.appTheme;
      return Container(
        padding: EdgeInsets.fromLTRB(
          sheetContext.wp(5),
          sheetContext.hp(1.2),
          sheetContext.wp(5),
          sheetContext.hp(2),
        ),
        decoration: BoxDecoration(
          color: theme.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.border,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              SizedBox(height: sheetContext.hp(2.4)),
              Container(
                width: sheetContext.wp(16),
                height: sheetContext.wp(16),
                decoration: BoxDecoration(
                  color: theme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.login_rounded,
                  color: theme.primary,
                  size: sheetContext.sp(28),
                ),
              ),
              SizedBox(height: sheetContext.hp(1.8)),
              Text(
                'Please login',
                style: TextStyle(
                  fontSize: sheetContext.sp(20),
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
              SizedBox(height: sheetContext.hp(0.8)),
              Text(
                'Sign in to continue.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: sheetContext.sp(14),
                  height: 1.45,
                  color: theme.textSecondary,
                ),
              ),
              SizedBox(height: sheetContext.hp(2.6)),
              SizedBox(
                width: double.infinity,
                height: sheetContext.hp(6.2),
                child: ElevatedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primary,
                    foregroundColor: theme.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                  ),
                  child: Text(
                    'Login',
                    style: TextStyle(
                      fontSize: sheetContext.sp(16),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(height: sheetContext.hp(1)),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(false),
                child: Text(
                  'Not now',
                  style: TextStyle(
                    fontSize: sheetContext.sp(15),
                    fontWeight: FontWeight.w700,
                    color: theme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> finishSignIn(BuildContext context) async {
  await PendingCart.flush();
  if (!context.mounted) return;
  if (context.canPop()) {
    context.pop(true);
    return;
  }
  context.go(AppRoutes.dashboard, extra: 0);
}
