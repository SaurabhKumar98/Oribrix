import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';

Future<void> showAddressBottomSheet(
  BuildContext context, {
  required List<CartAddressModel> addresses,
  required Function(CartAddressModel) onSelect,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.radius(10)),
      ),
    ),
    builder: (_) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          child: Padding(
            padding: EdgeInsets.all(context.radius(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Select Delivery Address",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(height: context.hp(3)),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final address = addresses[index];

                      return Container(
                        margin: EdgeInsets.only(bottom: context.radius(10)),
                        decoration: BoxDecoration(
                          color: context.appTheme.white,
                          borderRadius: BorderRadius.circular(
                            context.radius(15),
                          ),
                          border: Border.all(color: context.appTheme.border),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: context.radius(12),
                            vertical: context.radius(4),
                          ),

                          leading: Container(
                            padding: EdgeInsets.all(context.radius(5)),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.appTheme.error.withValues(
                                alpha: 0.15,
                              ),
                            ),
                            child: Icon(
                              Icons.location_pin,
                              color: context.appTheme.error,
                            ),
                          ),

                          title: Text(
                            address.siteName ?? address.address,
                            style: TextStyle(
                              color: context.appTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          subtitle: Text(
                            "${address.address}, ${address.city}",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: context.appTheme.primary,
                            ),
                            onPressed: () {
                              onSelect(address);
                              context.pop();
                            },
                            child: Text(
                              "Select",
                              style: TextStyle(color: context.appTheme.white),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
