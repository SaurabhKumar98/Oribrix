import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/address_input_field.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/address_type_chip.dart';

class AddAddressScreen extends StatelessWidget {
  const AddAddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressBloc(sl<AddressRepository>()),

      child: const _AddAddressView(),
    );
  }
}

class _AddAddressView extends StatelessWidget {
  const _AddAddressView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddressBloc, AddressState>(
      listener: (context, state) {
        if (state.success) {
          Navigator.pop(context);
        }
      },

      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          appBar: const AppAppBar(title: 'Add Address'),

          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.wp(2),
              ),

              child: SizedBox(
                height: context.hp(6.8),

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,

                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(40)),
                    ),
                  ),

                  onPressed: () {
                    context.read<AddressBloc>().add(const SaveAddressPressed());
                  },

                  child: state.loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Save Address',

                          style: TextStyle(
                            fontSize: context.sp(16),
                            fontWeight: FontWeight.w700,

                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),

          body: SingleChildScrollView(
            padding: EdgeInsets.all(context.wp(4)),

            child: Container(
              padding: EdgeInsets.all(context.wp(5)),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(context.radius(28)),
              ),

              child: Column(
                children: [
                  addressInputField(
                    context,

                    title: 'FULL NAME',

                    hint: 'Enter full name',

                    onChanged: (value) {
                      context.read<AddressBloc>().add(FullNameChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(2)),

                  addressInputField(
                    context,

                    title: 'MOBILE NUMBER',

                    hint: 'Enter mobile number',

                    keyboardType: TextInputType.phone,

                    onChanged: (value) {
                      context.read<AddressBloc>().add(MobileChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(2)),

                  addressInputField(
                    context,

                    title: 'ADDRESS',

                    hint: 'House no, street, area',

                    maxLines: 3,

                    onChanged: (value) {
                      context.read<AddressBloc>().add(AddressChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(2)),

                  addressInputField(
                    context,

                    title: 'LANDMARK',

                    hint: 'Nearby landmark',

                    onChanged: (value) {
                      context.read<AddressBloc>().add(LandmarkChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(2)),

                  Row(
                    children: [
                      Expanded(
                        child: addressInputField(
                          context,

                          title: 'CITY',

                          hint: 'City',

                          onChanged: (value) {
                            context.read<AddressBloc>().add(CityChanged(value));
                          },
                        ),
                      ),

                      SizedBox(width: context.wp(3)),

                      Expanded(
                        child: addressInputField(
                          context,

                          title: 'STATE',

                          hint: 'State',

                          onChanged: (value) {
                            context.read<AddressBloc>().add(
                              StateChanged(value),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(2)),

                  addressInputField(
                    context,

                    title: 'PINCODE',

                    hint: 'Enter pincode',

                    keyboardType: TextInputType.number,

                    onChanged: (value) {
                      context.read<AddressBloc>().add(PincodeChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(3)),

                  Align(
                    alignment: Alignment.centerLeft,

                    child: Text(
                      'ADDRESS TYPE',

                      style: TextStyle(
                        fontSize: context.sp(12),

                        fontWeight: FontWeight.w700,

                        color: const Color(0xFF7A7A7A),
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(1.5)),

                  Row(
                    children: [
                      addressTypeChip(
                        context,

                        title: 'Home',

                        selected: state.type == 'Home',

                        onTap: () {
                          context.read<AddressBloc>().add(
                            const AddressTypeChanged('Home'),
                          );
                        },
                      ),

                      SizedBox(width: context.wp(3)),

                      addressTypeChip(
                        context,

                        title: 'Work',

                        selected: state.type == 'Work',

                        onTap: () {
                          context.read<AddressBloc>().add(
                            const AddressTypeChanged('Work'),
                          );
                        },
                      ),

                      SizedBox(width: context.wp(3)),

                      addressTypeChip(
                        context,

                        title: 'Other',

                        selected: state.type == 'Other',

                        onTap: () {
                          context.read<AddressBloc>().add(
                            const AddressTypeChanged('Other'),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
