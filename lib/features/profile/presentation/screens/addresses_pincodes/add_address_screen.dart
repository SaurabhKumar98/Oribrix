import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/address_input_field.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/address_type_chip.dart';
import 'package:housizy/features/profile/presentation/widgets/projects_sites/show_add_site_bottomsheet.dart';

class AddAddressScreen extends StatelessWidget {
  const AddAddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AddressBloc>()..add(LoadSiteNames())),
        BlocProvider(create: (_) => sl<ProjectsBloc>()),
      ],
      child: const _AddAddressView(),
    );
  }
}

class _AddAddressView extends StatefulWidget {
  const _AddAddressView();

  @override
  State<_AddAddressView> createState() => _AddAddressViewState();
}

class _AddAddressViewState extends State<_AddAddressView> {
  Future<void> _addSite() async {
    final result = await showAddSiteBottomsheet(
      context,
      bloc: context.read<ProjectsBloc>(),
    );
    if (result == true && mounted) {
      context.read<AddressBloc>().add(LoadSiteNames());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddressBloc, AddressState>(
      listener: (context, state) {
        if (state.success) {
          AppToast.success(context, "Address added successfully");
          context.pop(true);
        }

        if (state.errorMessage != null) {
          AppToast.error(context, state.errorMessage!);
        }
      },

      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: const AppAppBar(title: 'Add Address'),

          floatingActionButton: Material(
            color: Colors.transparent,
            elevation: 8,
            shadowColor: context.appTheme.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(context.radius(18)),
            child: InkWell(
              onTap: _addSite,
              borderRadius: BorderRadius.circular(context.radius(15)),
              child: Container(
                height: context.hp(5),
                padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
                decoration: BoxDecoration(
                  color: context.appTheme.black,
                  borderRadius: BorderRadius.circular(context.radius(15)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: context.wp(7),
                      height: context.wp(7),
                      decoration: BoxDecoration(
                        color: context.appTheme.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: context.sp(18),
                        color: context.appTheme.white,
                      ),
                    ),

                    SizedBox(width: context.wp(2.5)),

                    Text(
                      'Add Site',
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.white,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          bottomNavigationBar: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.wp(2),
            ),
            child: SizedBox(
              height: context.hp(6),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appTheme.primary,
                  disabledBackgroundColor: context.appTheme.border,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(15)),
                  ),
                ),
                onPressed:
                    state.loading ||
                        state.houseNumber.trim().isEmpty ||
                        state.address.trim().isEmpty ||
                        state.landmark.trim().isEmpty ||
                        state.city.trim().isEmpty ||
                        state.stateName.trim().isEmpty ||
                        state.pincode.trim().isEmpty ||
                        state.type.trim().isEmpty ||
                        state.houseNumberError.isNotEmpty ||
                        state.addressError.isNotEmpty ||
                        state.landmarkError.isNotEmpty ||
                        state.cityError.isNotEmpty ||
                        state.stateError.isNotEmpty ||
                        state.pincodeError.isNotEmpty ||
                        state.typeError.isNotEmpty
                    ? null
                    : () {
                        context.read<AddressBloc>().add(
                          const SaveAddressPressed(),
                        );
                      },
                child: state.loading
                    ? CircularProgressIndicator(color: context.appTheme.white)
                    : Text(
                        'Save Address',
                        style: TextStyle(
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w700,
                          color: context.appTheme.white,
                        ),
                      ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(context.wp(4)),

            child: Container(
              margin: EdgeInsets.only(bottom: context.hp(7)),
              padding: EdgeInsets.all(context.wp(5)),

              decoration: BoxDecoration(
                color: context.appTheme.white,

                borderRadius: BorderRadius.circular(context.radius(28)),
                boxShadow: [
                  BoxShadow(
                    color: context.appTheme.shadow,
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),

              child: Column(
                children: [
                  addressInputField(
                    context,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    title: 'Alternate Mobile Number',
                    hint: 'Enter mobile number',
                    keyboardType: TextInputType.phone,
                    requiredField: false,
                    errorText: state.mobileError,
                    onChanged: (value) {
                      context.read<AddressBloc>().add(MobileChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(1)),

                  addressInputField(
                    context,
                    title: 'House / Building Number',
                    hint: 'Flat, house or building number',
                    requiredField: true,
                    errorText: state.houseNumberError,
                    onChanged: (value) {
                      context.read<AddressBloc>().add(
                        HouseNumberChanged(value),
                      );
                    },
                  ),
                  SizedBox(height: context.hp(1)),

                  addressInputField(
                    context,
                    title: 'Address',
                    hint: 'Street, area, locality',
                    maxLines: 3,
                    requiredField: true,
                    errorText: state.addressError,
                    onChanged: (value) {
                      context.read<AddressBloc>().add(AddressChanged(value));
                    },
                  ),
                  SizedBox(height: context.hp(2)),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Site Name",
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.bold,
                        color: context.appTheme.black,
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(1)),

                  state.siteLoading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : DropdownButtonFormField<SiteNameModel>(
                          initialValue: state.selectedSite,
                          isExpanded: true,
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Select Site (Optional)',
                            hintStyle: TextStyle(
                              fontSize: context.sp(12),
                              fontWeight: FontWeight.w500,
                              color: context.appTheme.textSecondary,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F7F7),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: context.wp(4),
                              vertical: context.hp(2),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                context.radius(18),
                              ),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: state.sites
                              .map(
                                (site) => DropdownMenuItem<SiteNameModel>(
                                  value: site,
                                  child: Text(site.siteName),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              context.read<AddressBloc>().add(
                                SiteChanged(value),
                              );
                            }
                          },
                        ),
                  SizedBox(height: context.hp(2)),
                  addressInputField(
                    context,
                    title: 'Landmark',
                    hint: 'Nearby landmark',
                    requiredField: true,
                    errorText: state.landmarkError,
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
                          title: 'City',
                          hint: 'Enter City Name',
                          requiredField: true,
                          errorText: state.cityError,
                          onChanged: (value) {
                            context.read<AddressBloc>().add(CityChanged(value));
                          },
                        ),
                      ),

                      SizedBox(width: context.wp(3)),

                      Expanded(
                        child: addressInputField(
                          context,
                          title: 'State',
                          hint: 'Enter State Name',
                          requiredField: true,
                          errorText: state.stateError,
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
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    context,
                    title: 'Pincode',
                    hint: 'Enter pincode',
                    keyboardType: TextInputType.number,
                    requiredField: true,
                    errorText: state.pincodeError,
                    onChanged: (value) {
                      context.read<AddressBloc>().add(PincodeChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(3)),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Address Type',
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.bold,

                        color: context.appTheme.black,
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
