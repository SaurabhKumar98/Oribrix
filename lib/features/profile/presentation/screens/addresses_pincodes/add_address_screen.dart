import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_prefill.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/address_input_field.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/contact_details_fields.dart';
import 'package:housizy/features/profile/presentation/widgets/projects_sites/show_add_site_bottomsheet.dart';

class AddAddressScreen extends StatelessWidget {
  final AddAddressPrefill? prefill;

  const AddAddressScreen({super.key, this.prefill});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final bloc = sl<AddressBloc>()..add(LoadSiteNames());
            final data = prefill;
            if (data != null) {
              bloc.add(
                PrefillAddressFromLiveLocation(
                  address: data.address,
                  landmark: data.landmark,
                  city: data.city,
                  state: data.state,
                  pincode: data.pincode,
                  latitude: data.latitude,
                  longitude: data.longitude,
                ),
              );
            }
            return bloc;
          },
        ),
        BlocProvider(create: (_) => sl<ProjectsBloc>()),
      ],
      child: _AddAddressView(prefill: prefill),
    );
  }
}

class _AddAddressView extends StatefulWidget {
  final AddAddressPrefill? prefill;

  const _AddAddressView({this.prefill});

  @override
  State<_AddAddressView> createState() => _AddAddressViewState();
}

class _AddAddressViewState extends State<_AddAddressView> {
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _alternateController;
  late final TextEditingController _houseController;
  late final TextEditingController _addressController;
  late final TextEditingController _landmarkController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pincodeController;

  @override
  void initState() {
    super.initState();
    final p = widget.prefill;
    // House / building intentionally empty — user fills manually.
    _nameController = TextEditingController();
    _mobileController = TextEditingController();
    _alternateController = TextEditingController();
    _houseController = TextEditingController();
    _addressController = TextEditingController(text: p?.address ?? '');
    _landmarkController = TextEditingController(text: p?.landmark ?? '');
    _cityController = TextEditingController(text: p?.city ?? '');
    _stateController = TextEditingController(text: p?.state ?? '');
    _pincodeController = TextEditingController(text: p?.pincode ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _alternateController.dispose();
    _houseController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _addSite() async {
    final result = await showAddSiteBottomsheet(
      context,
      bloc: context.read<ProjectsBloc>(),
    );
    if (result == true && mounted) {
      context.read<AddressBloc>().add(LoadSiteNames());
    }
  }

  bool _canSave(AddressState state) {
    final hasEmptyRequired =
        state.fullName.trim().isEmpty ||
        state.mobile.trim().isEmpty ||
        state.houseNumber.trim().isEmpty ||
        state.address.trim().isEmpty ||
        state.landmark.trim().isEmpty ||
        state.city.trim().isEmpty ||
        state.stateName.trim().isEmpty ||
        state.pincode.trim().isEmpty ||
        state.type.trim().isEmpty;

    final hasError =
        state.fullNameError.isNotEmpty ||
        state.mobileError.isNotEmpty ||
        state.alternateMobileError.isNotEmpty ||
        state.houseNumberError.isNotEmpty ||
        state.addressError.isNotEmpty ||
        state.landmarkError.isNotEmpty ||
        state.cityError.isNotEmpty ||
        state.stateError.isNotEmpty ||
        state.pincodeError.isNotEmpty ||
        state.typeError.isNotEmpty;

    return !state.loading && !hasEmptyRequired && !hasError;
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
        final theme = context.appTheme;
        final canSave = _canSave(state);

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: theme.background,
            appBar: const AppAppBar(title: 'Add Address'),
            bottomNavigationBar: _SaveBar(
              loading: state.loading,
              enabled: canSave,
              onPressed: () {
                FocusScope.of(context).unfocus();
                context.read<AddressBloc>().add(const SaveAddressPressed());
              },
            ),
            body: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                context.wp(4),
                context.hp(1.6),
                context.wp(4),
                context.hp(3),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------------- SITE ----------------
                  _SectionCard(
                    icon: Icons.apartment_rounded,
                    title: 'Project site',
                    subtitle: 'Optional. Nothing is selected until you pick a site',
                    action: TextButton.icon(
                      onPressed: _addSite,
                      style: TextButton.styleFrom(
                        foregroundColor: theme.navy,
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2.5),
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: Icon(Icons.add_rounded, size: context.sp(18)),
                      label: Text(
                        'Add site',
                        style: TextStyle(
                          fontSize: context.sp(12.5),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    child: state.siteLoading
                        ? SizedBox(
                            height: context.hp(6),
                            child: const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              ),
                            ),
                          )
                        : DropdownButtonFormField<SiteNameModel?>(
                            initialValue: state.selectedSite,
                            isExpanded: true,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: theme.textSecondary,
                            ),
                            style: TextStyle(
                              fontSize: context.sp(13.5),
                              fontWeight: FontWeight.w600,
                              color: theme.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Select site (optional)',
                              hintStyle: TextStyle(
                                fontSize: context.sp(13),
                                fontWeight: FontWeight.w500,
                                color: theme.textSecondary,
                              ),
                              filled: true,
                              fillColor: theme.background,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: context.wp(4),
                                vertical: context.hp(1.8),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  context.radius(14),
                                ),
                                borderSide: BorderSide(color: theme.border),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  context.radius(14),
                                ),
                                borderSide: BorderSide(color: theme.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  context.radius(14),
                                ),
                                borderSide: BorderSide(
                                  color: theme.navy,
                                  width: 1.4,
                                ),
                              ),
                            ),
                            items: [
                              DropdownMenuItem<SiteNameModel?>(
                                value: null,
                                child: Text(
                                  'No site',
                                  style: TextStyle(
                                    fontSize: context.sp(13.5),
                                    fontWeight: FontWeight.w500,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ),
                              ...state.sites.map(
                                (site) => DropdownMenuItem<SiteNameModel?>(
                                  value: site,
                                  child: Text(
                                    site.siteName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              context.read<AddressBloc>().add(
                                SiteChanged(value),
                              );
                            },
                          ),
                  ),
                  SizedBox(height: context.hp(1.6)),

                  // ---------------- ADDRESS ----------------
                  _SectionCard(
                    icon: Icons.location_on_outlined,
                    title: 'Address details',
                    subtitle: 'Where should we deliver?',
                    child: Column(
                      children: [
                        addressInputField(
                          context,
                          controller: _houseController,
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
                        SizedBox(height: context.hp(1.6)),
                        addressInputField(
                          context,
                          controller: _addressController,
                          title: 'Address',
                          hint: 'Street, area, locality',
                          maxLines: 3,
                          requiredField: true,
                          errorText: state.addressError,
                          onChanged: (value) {
                            context.read<AddressBloc>().add(
                              AddressChanged(value),
                            );
                          },
                        ),
                        SizedBox(height: context.hp(1.6)),
                        addressInputField(
                          context,
                          controller: _landmarkController,
                          title: 'Landmark',
                          hint: 'Nearby landmark',
                          requiredField: true,
                          errorText: state.landmarkError,
                          onChanged: (value) {
                            context.read<AddressBloc>().add(
                              LandmarkChanged(value),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.hp(1.6)),

                  // ---------------- AREA ----------------
                  _SectionCard(
                    icon: Icons.map_outlined,
                    title: 'City, state & pincode',
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: addressInputField(
                                context,
                                controller: _cityController,
                                title: 'City',
                                hint: 'Enter city',
                                requiredField: true,
                                errorText: state.cityError,
                                onChanged: (value) {
                                  context.read<AddressBloc>().add(
                                    CityChanged(value),
                                  );
                                },
                              ),
                            ),
                            SizedBox(width: context.wp(3)),
                            Expanded(
                              child: addressInputField(
                                context,
                                controller: _stateController,
                                title: 'State',
                                hint: 'Enter state',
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
                        SizedBox(height: context.hp(1.6)),
                        addressInputField(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          context,
                          controller: _pincodeController,
                          title: 'Pincode',
                          hint: 'Enter 6 digit pincode',
                          keyboardType: TextInputType.number,
                          requiredField: true,
                          errorText: state.pincodeError,
                          onChanged: (value) {
                            context.read<AddressBloc>().add(
                              PincodeChanged(value),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.hp(1.6)),

                  // ---------------- CONTACT ----------------
                  _SectionCard(
                    icon: Icons.person_outline_rounded,
                    title: 'Contact details',
                    subtitle: 'For delivery updates',
                    child: ContactDetailsFields(
                      nameController: _nameController,
                      mobileController: _mobileController,
                      alternateController: _alternateController,
                      nameError: state.fullNameError,
                      mobileError: state.mobileError,
                      alternateError: state.alternateMobileError,
                      onNameChanged: (value) {
                        context.read<AddressBloc>().add(FullNameChanged(value));
                      },
                      onMobileChanged: (value) {
                        context.read<AddressBloc>().add(MobileChanged(value));
                      },
                      onAlternateChanged: (value) {
                        context.read<AddressBloc>().add(
                          AlternateMobileChanged(value),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: context.hp(1.6)),

                  // ---------------- TYPE ----------------
                  _SectionCard(
                    icon: Icons.bookmark_border_rounded,
                    title: 'Save address as',
                    child: Row(
                      children: [
                        Expanded(
                          child: _TypeTile(
                            label: 'Home',
                            icon: Icons.home_outlined,
                            selected: state.type == 'Home',
                            onTap: () => context.read<AddressBloc>().add(
                              const AddressTypeChanged('Home'),
                            ),
                          ),
                        ),
                        SizedBox(width: context.wp(2.5)),
                        Expanded(
                          child: _TypeTile(
                            label: 'Work',
                            icon: Icons.work_outline_rounded,
                            selected: state.type == 'Work',
                            onTap: () => context.read<AddressBloc>().add(
                              const AddressTypeChanged('Work'),
                            ),
                          ),
                        ),
                        SizedBox(width: context.wp(2.5)),
                        Expanded(
                          child: _TypeTile(
                            label: 'Other',
                            icon: Icons.place_outlined,
                            selected: state.type == 'Other',
                            onTap: () => context.read<AddressBloc>().add(
                              const AddressTypeChanged('Other'),
                            ),
                          ),
                        ),
                      ],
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
}

/// White rounded card with an icon header, used for every form section.
class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(color: theme.border, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: context.wp(9),
                height: context.wp(9),
                decoration: BoxDecoration(
                  color: theme.navy.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(context.radius(10)),
                ),
                child: Icon(icon, size: context.sp(18), color: theme.navy),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          color: theme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (action != null) action!,
            ],
          ),
          SizedBox(height: context.hp(1.8)),
          child,
        ],
      ),
    );
  }
}

class _TypeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TypeTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(14)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(vertical: context.hp(1.4)),
        decoration: BoxDecoration(
          color: selected ? theme.navy.withValues(alpha: 0.08) : theme.white,
          borderRadius: BorderRadius.circular(context.radius(14)),
          border: Border.all(
            color: selected ? theme.navy : theme.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: context.sp(22),
              color: selected ? theme.navy : theme.textSecondary,
            ),
            SizedBox(height: context.hp(0.6)),
            Text(
              label,
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w700,
                color: selected ? theme.navy : theme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  final bool loading;
  final bool enabled;
  final VoidCallback onPressed;

  const _SaveBar({
    required this.loading,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.white,
        border: Border(top: BorderSide(color: theme.border, width: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.2),
          ),
          child: SizedBox(
            width: double.infinity,
            height: context.hp(6.2),
            child: ElevatedButton(
              onPressed: enabled ? onPressed : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.navy,
                foregroundColor: theme.white,
                disabledBackgroundColor: theme.border,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.radius(14)),
                ),
              ),
              child: loading
                  ? SizedBox(
                      width: context.wp(5.5),
                      height: context.wp(5.5),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: theme.white,
                      ),
                    )
                  : Text(
                      'Save Address',
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w700,
                        color: enabled ? theme.white : theme.textSecondary,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
