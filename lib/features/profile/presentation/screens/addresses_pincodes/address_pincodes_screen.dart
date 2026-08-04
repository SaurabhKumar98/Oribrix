import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/address_card.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/edit_address_bottomsheet.dart';

class AddressPincodesScreen extends StatelessWidget {
  const AddressPincodesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressBloc(sl<AddressRepository>())
        ..add(const AddressInitialLoaded())
        ..add(LoadSiteNames()),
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
          backgroundColor: context.appTheme.background,
          appBar: const AppAppBar(title: "My Addresses"),

          body: SafeArea(
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
                    padding: EdgeInsets.all(context.radius(16)),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () async {
                            final result = await context.push(
                              AppRoutes.addAddressName,
                            );

                            if (result == true && context.mounted) {
                              context.read<AddressBloc>().add(
                                const AddressInitialLoaded(),
                              );
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(context.hp(2)),
                            decoration: BoxDecoration(
                              color: context.appTheme.white,
                              borderRadius: BorderRadius.circular(
                                context.radius(20),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: context.appTheme.shadow,
                                  blurRadius: 1,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.add,
                                  color: context.appTheme.primary,
                                ),
                                SizedBox(width: context.wp(3)),
                                Text(
                                  "Add Address",
                                  style: TextStyle(
                                    fontSize: context.sp(18),
                                    fontWeight: FontWeight.w600,
                                    color: context.appTheme.primary,
                                  ),
                                ),
                                Spacer(),
                                Icon(
                                  Icons.chevron_right,
                                  color: context.appTheme.icon,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: context.hp(2)),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "SAVED ADDRESSES",
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2,
                              color: context.appTheme.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(height: context.hp(1)),
                        Expanded(
                          child: state.addresses.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // AppLottie(
                                      //   asset: AppLottieAssets.notFound,
                                      //   width: context.wp(55),
                                      //   height: context.wp(55),
                                      // ),
                                      SizedBox(height: context.hp(2)),

                                      Text(
                                        "No Saved Addresses",
                                        style: TextStyle(
                                          fontSize: context.sp(18),
                                          fontWeight: FontWeight.w700,
                                          color: context.appTheme.black,
                                        ),
                                      ),

                                      SizedBox(height: context.hp(0.8)),

                                      Text(
                                        "Add your first address to continue.",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: context.sp(14),
                                          color: context.appTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: state.addresses.length,
                                  itemBuilder: (context, index) {
                                    final address = state.addresses[index];

                                    return addressCard(
                                      context,
                                      address,
                                      onDefaultTap: () {
                                        debugPrint("On DeFault Tapped");
                                        context.read<AddressBloc>().add(
                                          SetDefaultAddress(
                                            id: address.addressId,
                                          ),
                                        );
                                      },
                                      onEdit: () {
                                        showEditAddressBottomSheet(
                                          context,
                                          address: address.address,
                                          landmark: address.landmark,
                                          city: address.city,
                                          state: address.state,
                                          pinCode: address.pinCode.toString(),
                                          addressType: address.addressType,
                                          siteId: address.siteId,
                                          siteName: address.siteName,
                                          sites: state.sites,
                                          onUpdate:
                                              ({
                                                required address,
                                                required landmark,
                                                required city,
                                                required stateName,
                                                required pinCode,
                                                required addressType,
                                                String? siteId,
                                              }) async {
                                                context.read<AddressBloc>().add(
                                                  UpdateAddressEvent(
                                                    addressId: state
                                                        .addresses[index]
                                                        .addressId,
                                                    siteId: siteId,
                                                    mobileNo: state
                                                        .addresses[index]
                                                        .mobileNo,
                                                    address: address,
                                                    landmark: landmark,
                                                    city: city,
                                                    state: stateName,
                                                    pinCode: pinCode,
                                                    addressType: addressType,
                                                  ),
                                                );
                                              },
                                        );
                                      },
                                      onDelete: () {
                                        debugPrint("On Delete Tapped");
                                        context.read<AddressBloc>().add(
                                          DeleteAddress(address.addressId),
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),

                        // Padding(
                        //   padding: EdgeInsets.all(context.wp(4)),
                        //   child: SizedBox(
                        //     width: double.infinity,
                        //     height: context.hp(7),
                        //     child: ElevatedButton(
                        //       style: ElevatedButton.styleFrom(
                        //         backgroundColor: context.appTheme.primary,
                        //         elevation: 0,
                        //         shape: RoundedRectangleBorder(
                        //           borderRadius: BorderRadius.circular(
                        //             context.radius(40),
                        //           ),
                        //         ),
                        //       ),

                        //       child: Row(
                        //         mainAxisAlignment: MainAxisAlignment.center,
                        //         children: [
                        //           Icon(
                        //             Icons.add,
                        //             color: context.appTheme.white,
                        //             size: context.sp(22),
                        //           ),
                        //           SizedBox(width: context.wp(2)),
                        //           Text(
                        //             'Add new address',
                        //             style: TextStyle(
                        //               fontSize: context.sp(18),
                        //               fontWeight: FontWeight.w700,
                        //               color: context.appTheme.white,
                        //             ),
                        //           ),
                        //         ],
                        //       ),
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
