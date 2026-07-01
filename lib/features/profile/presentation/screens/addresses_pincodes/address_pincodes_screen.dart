import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/address_card.dart';

class AddressPincodesScreen extends StatelessWidget {
  const AddressPincodesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AddressBloc(sl<AddressRepository>())
            ..add(const AddressInitialLoaded()),
      child: const _AddressPincodesView(),
    );
  }
}

class _AddressPincodesView extends StatelessWidget {
  const _AddressPincodesView();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddressBloc, AddressState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),
          appBar: AppAppBar(title: "Addresses and Pincodes"),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.all(context.wp(4)),
                    children: [
                      ...List.generate(state.addresses.length, (index) {
                        final address = state.addresses[index];
                        return addressCard(
                          context,
                          address,
                          onDefaultTap: () {
                            context.read<AddressBloc>().add(
                              SetDefaultAddress(index),
                            );
                          },
                        );
                      }),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(context.wp(4)),
                  child: SizedBox(
                    width: double.infinity,
                    height: context.hp(7),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF11A8F3),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            context.radius(40),
                          ),
                        ),
                      ),
                      onPressed: () {
                        context.push(AppRoutes.addAddressName);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add,
                            color: Colors.white,
                            size: context.sp(22),
                          ),
                          SizedBox(width: context.wp(2)),
                          Text(
                            'Add new address',
                            style: TextStyle(
                              fontSize: context.sp(18),
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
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
}
