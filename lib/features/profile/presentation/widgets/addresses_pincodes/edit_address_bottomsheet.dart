import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/contact_details_fields.dart';

Future<void> showEditAddressBottomSheet(
  BuildContext context, {
  required String fullName,
  required String mobileNo,
  String alternateMobileNo = '',
  required String address,
  required String landmark,
  required String city,
  required String state,
  required String pinCode,
  required String addressType,
  String? siteId,
  String? siteName,
  List<SiteNameModel>? sites,
  required Future<void> Function({
    required String fullName,
    required String mobileNo,
    required String alternateMobileNo,
    required String address,
    required String landmark,
    required String city,
    required String stateName,
    required String pinCode,
    required String addressType,
    String? siteId,
  })
  onUpdate,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useSafeArea: false,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    builder: (_) {
      return _EditAddressBottomSheet(
        fullName: fullName,
        mobileNo: mobileNo,
        alternateMobileNo: alternateMobileNo,
        address: address,
        landmark: landmark,
        city: city,
        state: state,
        pinCode: pinCode,
        addressType: addressType,
        siteId: siteId,
        siteName: siteName,
        sites: sites,
        onUpdate: onUpdate,
      );
    },
  );
}

class _EditAddressBottomSheet extends StatefulWidget {
  const _EditAddressBottomSheet({
    required this.fullName,
    required this.mobileNo,
    this.alternateMobileNo = '',
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.addressType,
    required this.onUpdate,
    this.siteId,
    this.siteName,
    this.sites,
  });

  final String fullName;
  final String mobileNo;
  final String alternateMobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final String pinCode;
  final String addressType;
  final String? siteId;
  final String? siteName;
  final List<SiteNameModel>? sites;

  final Future<void> Function({
    required String fullName,
    required String mobileNo,
    required String alternateMobileNo,
    required String address,
    required String landmark,
    required String city,
    required String stateName,
    required String pinCode,
    required String addressType,
    String? siteId,
  })
  onUpdate;

  @override
  State<_EditAddressBottomSheet> createState() =>
      _EditAddressBottomSheetState();
}

class _EditAddressBottomSheetState extends State<_EditAddressBottomSheet> {
  late final TextEditingController nameController;
  late final TextEditingController mobileController;
  late final TextEditingController alternateController;
  late final TextEditingController addressController;
  late final TextEditingController landmarkController;
  late final TextEditingController cityController;
  late final TextEditingController stateController;
  late final TextEditingController pinController;

  late String selectedType;
  String? selectedSiteId;

  late final List<SiteNameModel> siteItems;

  String nameError = '';
  String mobileError = '';
  String alternateError = '';
  String houseNumberError = '';
  String addressError = '';
  String landmarkError = '';
  String cityError = '';
  String stateError = '';
  String pincodeError = '';
  String typeError = '';

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.fullName);
    mobileController = TextEditingController(text: widget.mobileNo);
    alternateController = TextEditingController(text: widget.alternateMobileNo);
    addressController = TextEditingController(text: widget.address);
    landmarkController = TextEditingController(text: widget.landmark);
    cityController = TextEditingController(text: widget.city);
    stateController = TextEditingController(text: widget.state);
    pinController = TextEditingController(text: widget.pinCode);

    selectedType = widget.addressType;
    final initialSite = widget.siteId?.trim();
    selectedSiteId = (initialSite != null && initialSite.isNotEmpty)
        ? initialSite
        : null;

    siteItems = widget.sites ?? [];
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    alternateController.dispose();
    addressController.dispose();
    landmarkController.dispose();
    cityController.dispose();
    stateController.dispose();
    pinController.dispose();

    super.dispose();
  }

  String validateField({required String field, required String value}) {
    final input = value.trim();

    switch (field) {
      case 'fullName':
        return AddressState().validateField(field: 'fullName', value: input);

      case 'mobile':
        return AddressState().validateField(field: 'mobile', value: input);

      case 'alternateMobile':
        final error = AddressState().validateField(
          field: 'alternateMobile',
          value: input,
        );
        if (error.isNotEmpty) return error;
        if (input.isNotEmpty && input == mobileController.text.trim()) {
          return 'Use a different mobile number';
        }
        return '';

      case 'houseNumber':
        return AddressState().validateField(field: 'houseNumber', value: input);

      case 'address':
        return AddressState().validateField(field: 'address', value: input);

      case 'landmark':
        return AddressState().validateField(field: 'landmark', value: input);

      case 'city':
        return AddressState().validateField(field: 'city', value: input);

      case 'state':
        return AddressState().validateField(field: 'state', value: input);

      case 'pincode':
        return AddressState().validateField(field: 'pincode', value: input);

      case 'type':
        return AddressState().validateField(field: 'type', value: input);

      default:
        return '';
    }
  }

  bool isFormValid() {
    return nameController.text.trim().isNotEmpty &&
        mobileController.text.trim().isNotEmpty &&
        nameError.isEmpty &&
        mobileError.isEmpty &&
        alternateError.isEmpty &&
        addressController.text.trim().isNotEmpty &&
        landmarkController.text.trim().isNotEmpty &&
        cityController.text.trim().isNotEmpty &&
        stateController.text.trim().isNotEmpty &&
        pinController.text.trim().isNotEmpty &&
        selectedType.trim().isNotEmpty &&
        houseNumberError.isEmpty &&
        addressError.isEmpty &&
        landmarkError.isEmpty &&
        cityError.isEmpty &&
        stateError.isEmpty &&
        pincodeError.isEmpty &&
        typeError.isEmpty;
  }

  void validateAll() {
    setState(() {
      nameError = validateField(field: 'fullName', value: nameController.text);
      mobileError = validateField(
        field: 'mobile',
        value: mobileController.text,
      );
      alternateError = validateField(
        field: 'alternateMobile',
        value: alternateController.text,
      );
      addressError = validateField(
        field: 'address',
        value: addressController.text,
      );

      landmarkError = validateField(
        field: 'landmark',
        value: landmarkController.text,
      );

      cityError = validateField(field: 'city', value: cityController.text);

      stateError = validateField(field: 'state', value: stateController.text);

      pincodeError = validateField(field: 'pincode', value: pinController.text);

      typeError = validateField(field: 'type', value: selectedType);
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    final currentSiteId = selectedSiteId?.trim() ?? '';
    final siteOptions = <SiteNameModel>[];
    final seenSiteIds = <String>{};
    if (currentSiteId.isNotEmpty) {
      siteOptions.add(
        SiteNameModel(
          id: currentSiteId,
          siteName: (widget.siteName ?? '').trim().isEmpty
              ? (siteItems
                        .where((site) => site.id.trim() == currentSiteId)
                        .map((site) => site.siteName.trim())
                        .where((name) => name.isNotEmpty)
                        .firstOrNull ??
                    'Current site')
              : widget.siteName!.trim(),
        ),
      );
      seenSiteIds.add(currentSiteId);
    }
    for (final site in siteItems) {
      final id = site.id.trim();
      if (id.isEmpty || !seenSiteIds.add(id)) continue;
      siteOptions.add(SiteNameModel(id: id, siteName: site.siteName));
    }
    // Empty string is the single "No site" value. Site ids are unique.
    const noSite = '';
    final dropdownValue = seenSiteIds.contains(currentSiteId)
        ? currentSiteId
        : noSite;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radius(30)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: context.wp(5),
            right: context.wp(5),
            top: context.hp(2),
            bottom: keyboardHeight > 0
                ? keyboardHeight + context.hp(6)
                : context.hp(1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'Edit Address',
                    style: TextStyle(
                      fontSize: context.sp(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      context.pop();
                    },
                    child: Container(
                      width: context.wp(10),
                      height: context.wp(10),
                      decoration: BoxDecoration(
                        color: context.appTheme.black,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: context.sp(19),
                        color: context.appTheme.white,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.hp(1.6)),

              ContactDetailsFields(
                nameController: nameController,
                mobileController: mobileController,
                alternateController: alternateController,
                nameError: nameError,
                mobileError: mobileError,
                alternateError: alternateError,
                onNameChanged: (value) {
                  setState(() {
                    nameError = validateField(field: 'fullName', value: value);
                  });
                },
                onMobileChanged: (value) {
                  setState(() {
                    mobileError = validateField(field: 'mobile', value: value);
                    alternateError = validateField(
                      field: 'alternateMobile',
                      value: alternateController.text,
                    );
                  });
                },
                onAlternateChanged: (value) {
                  setState(() {
                    alternateError = validateField(
                      field: 'alternateMobile',
                      value: value,
                    );
                  });
                },
              ),

              SizedBox(height: context.hp(1.6)),

              _field(
                context,
                controller: addressController,
                title: 'Address',
                maxLines: 2,
                requiredField: true,
                errorText: addressError,
                onChanged: (value) {
                  setState(() {
                    addressError = validateField(
                      field: 'address',
                      value: value,
                    );
                  });
                },
              ),

              SizedBox(height: context.hp(1.2)),

              _field(
                context,
                controller: landmarkController,
                title: 'Landmark',
                requiredField: true,
                errorText: landmarkError,
                onChanged: (value) {
                  setState(() {
                    landmarkError = validateField(
                      field: 'landmark',
                      value: value,
                    );
                  });
                },
              ),

              SizedBox(height: context.hp(2)),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Site name (optional)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: context.sp(14),
                  ),
                ),
              ),

              SizedBox(height: context.hp(.8)),

              DropdownButtonFormField<String>(
                initialValue: dropdownValue,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(context.radius(16)),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: noSite,
                    child: Text('No site'),
                  ),
                  ...siteOptions.map(
                    (site) => DropdownMenuItem<String>(
                      value: site.id,
                      child: Text(
                        site.siteName.trim().isEmpty ? site.id : site.siteName,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  final next = value?.trim() ?? '';
                  setState(() {
                    selectedSiteId = next.isEmpty ? null : next;
                  });
                },
              ),

              SizedBox(height: context.hp(1.2)),

              _field(
                context,
                controller: cityController,
                title: 'City',
                requiredField: true,
                errorText: cityError,
                onChanged: (value) {
                  setState(() {
                    cityError = validateField(field: 'city', value: value);
                  });
                },
              ),

              SizedBox(height: context.hp(1.2)),

              _field(
                context,
                controller: stateController,
                title: 'State',
                requiredField: true,
                errorText: stateError,
                onChanged: (value) {
                  setState(() {
                    stateError = validateField(field: 'state', value: value);
                  });
                },
              ),

              SizedBox(height: context.hp(1.2)),

              _field(
                context,
                controller: pinController,
                title: 'Pincode',
                requiredField: true,
                errorText: pincodeError,
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    pincodeError = validateField(
                      field: 'pincode',
                      value: value,
                    );
                  });
                },
              ),

              SizedBox(height: context.hp(2.5)),

              Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      'Address Type',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: context.sp(14),
                      ),
                    ),
                    SizedBox(width: context.wp(.8)),
                    Text(
                      '*',
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.error,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: context.hp(1.2)),

              Row(
                children: [
                  _typeChip(context, 'Home', selectedType, () {
                    setState(() {
                      selectedType = 'Home';
                      typeError = validateField(
                        field: 'type',
                        value: selectedType,
                      );
                    });
                  }),
                  SizedBox(width: context.wp(3)),
                  _typeChip(context, 'Work', selectedType, () {
                    setState(() {
                      selectedType = 'Work';
                      typeError = validateField(
                        field: 'type',
                        value: selectedType,
                      );
                    });
                  }),
                  SizedBox(width: context.wp(3)),
                  _typeChip(context, 'Other', selectedType, () {
                    setState(() {
                      selectedType = 'Other';
                      typeError = validateField(
                        field: 'type',
                        value: selectedType,
                      );
                    });
                  }),
                ],
              ),

              if (typeError.isNotEmpty) ...[
                SizedBox(height: context.hp(.7)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
                    child: Text(
                      typeError,
                      style: TextStyle(
                        fontSize: context.sp(11),
                        fontWeight: FontWeight.w500,
                        color: context.appTheme.error,
                      ),
                    ),
                  ),
                ),
              ],

              SizedBox(height: context.hp(4)),

              SizedBox(
                width: double.infinity,
                height: context.hp(6),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appTheme.primary,
                    disabledBackgroundColor: context.appTheme.border,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(18)),
                    ),
                  ),
                  onPressed: isFormValid()
                      ? () async {
                          validateAll();

                          if (!isFormValid()) {
                            return;
                          }

                          await widget.onUpdate(
                            fullName: nameController.text.trim(),
                            mobileNo: mobileController.text.trim(),
                            alternateMobileNo: alternateController.text.trim(),
                            address: addressController.text.trim(),
                            landmark: landmarkController.text.trim(),
                            city: cityController.text.trim(),
                            stateName: stateController.text.trim(),
                            pinCode: pinController.text.trim(),
                            addressType: selectedType,
                            siteId: selectedSiteId,
                          );

                          if (mounted) {
                            context.pop();
                          }
                        }
                      : null,
                  child: Text(
                    'Update Address',
                    style: TextStyle(
                      fontSize: context.sp(16),
                      color: context.appTheme.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              SizedBox(height: context.hp(1)),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _field(
  BuildContext context, {
  required TextEditingController controller,
  required String title,
  required String errorText,
  required Function(String value) onChanged,
  bool requiredField = false,
  int maxLines = 1,
  TextInputType keyboardType = TextInputType.text,
}) {
  final hasError = errorText.trim().isNotEmpty;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w600,
              color: context.appTheme.textPrimary,
            ),
          ),
          if (requiredField)
            Padding(
              padding: EdgeInsets.only(left: context.wp(.8)),
              child: Text(
                '*',
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.error,
                ),
              ),
            ),
        ],
      ),

      SizedBox(height: context.hp(.8)),

      TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        cursorColor: context.appTheme.primary,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Enter $title',
          hintStyle: TextStyle(
            fontSize: context.sp(12),
            color: context.appTheme.textSecondary,
          ),
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.8),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(16)),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(16)),
            borderSide: BorderSide(
              color: hasError ? context.appTheme.error : Colors.transparent,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(16)),
            borderSide: BorderSide(
              color: hasError
                  ? context.appTheme.error
                  : context.appTheme.primary,
            ),
          ),
        ),
      ),

      if (hasError) ...[
        SizedBox(height: context.hp(.7)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
          child: Text(
            errorText,
            style: TextStyle(
              fontSize: context.sp(11),
              fontWeight: FontWeight.w500,
              color: context.appTheme.error,
            ),
          ),
        ),
      ],
    ],
  );
}

Widget _typeChip(
  BuildContext context,
  String value,
  String selected,
  VoidCallback onTap,
) {
  final isSelected = value == selected;

  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: context.hp(1.4)),
        decoration: BoxDecoration(
          color: isSelected ? context.appTheme.primary : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(context.radius(14)),
        ),
        child: Center(
          child: Text(
            value,
            style: TextStyle(
              color: isSelected
                  ? context.appTheme.white
                  : context.appTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ),
  );
}
