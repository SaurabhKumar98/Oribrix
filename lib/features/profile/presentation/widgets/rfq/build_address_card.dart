import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_section_card.dart';

Widget buildAddressCard(BuildContext context) {
  return buildSectionCard(
    context,
    isRequired: true,
    icon: Icons.location_on_outlined,
    title: 'Delivery Address',
    child: BlocBuilder<AddressBloc, AddressState>(
      builder: (context, addressState) {
        if (addressState.loading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (addressState.addresses.isEmpty) {
          return _emptyAddress(context);
        }

        return BlocBuilder<RfqBloc, RfqState>(
          buildWhen: (previous, current) =>
              previous.addressId != current.addressId,
          builder: (context, rfqState) {
            return DropdownButtonFormField<String>(
              initialValue: rfqState.addressId.isEmpty
                  ? null
                  : addressState.addresses.any(
                      (address) =>
                          address.addressId.toString() == rfqState.addressId,
                    )
                  ? rfqState.addressId
                  : null,

              isExpanded: true,

              decoration: InputDecoration(
                hintText: 'Select delivery address',

                filled: true,
                fillColor: context.appTheme.background,

                contentPadding: EdgeInsets.symmetric(
                  horizontal: context.wp(4),
                  vertical: context.hp(1.8),
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.radius(14)),
                  borderSide: BorderSide(color: context.appTheme.border),
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.radius(14)),
                  borderSide: BorderSide(color: context.appTheme.border),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.radius(14)),
                  borderSide: BorderSide(
                    color: context.appTheme.primary,
                    width: 1.5,
                  ),
                ),
              ),

              items: addressState.addresses.map((address) {
                return DropdownMenuItem<String>(
                  value: address.addressId.toString(),

                  child: Text(
                    '${address.addressType} • ${address.address}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textPrimary,
                    ),
                  ),
                );
              }).toList(),

              onChanged: (value) {
                if (value == null) return;

                context.read<RfqBloc>().add(AddressSelected(value));
              },
            );
          },
        );
      },
    ),
  );
}

Widget _emptyAddress(BuildContext context) {
  return Container(
    width: double.infinity,

    padding: EdgeInsets.all(context.wp(4)),

    decoration: BoxDecoration(
      color: context.appTheme.background,
      borderRadius: BorderRadius.circular(context.radius(14)),
      border: Border.all(color: context.appTheme.border),
    ),

    child: Row(
      children: [
        Icon(
          Icons.location_off_outlined,
          color: context.appTheme.textSecondary,
        ),

        SizedBox(width: context.wp(3)),

        Text(
          'No delivery address available',
          style: TextStyle(
            fontSize: context.sp(13),
            color: context.appTheme.textSecondary,
          ),
        ),
      ],
    ),
  );
}
