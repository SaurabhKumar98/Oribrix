import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';

Future<void> showEditAddressBottomSheet(
  BuildContext context, {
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
    required String address,
    required String landmark,
    required String city,
    required String stateName,
    required String pinCode,
    required String addressType,
    String? siteId,
  })
  onUpdate,
}) async {
  final addressController = TextEditingController(text: address);
  final landmarkController = TextEditingController(text: landmark);
  final cityController = TextEditingController(text: city);
  final stateController = TextEditingController(text: state);
  final pinController = TextEditingController(text: pinCode);

  String selectedType = addressType;

  String? selectedSiteId = siteId;

  final siteItems = sites ?? [];

  final bool isValidSelection =
      selectedSiteId != null && siteItems.any((e) => e.id == selectedSiteId);

  final String? dropdownValue = isValidSelection ? selectedSiteId : null;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AnimatedPadding(
            duration: const Duration(milliseconds: 250),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              padding: EdgeInsets.all(context.wp(5)),
              decoration: BoxDecoration(
                color: context.appTheme.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(context.radius(30)),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: context.wp(15),
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      SizedBox(height: context.hp(2)),

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Edit Address",
                              style: TextStyle(
                                fontSize: context.sp(20),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),

                      SizedBox(height: context.hp(2)),

                      _field(
                        context,
                        controller: addressController,
                        title: "Address",
                        maxLines: 2,
                      ),
                      SizedBox(height: context.hp(1)),

                      _field(
                        context,
                        controller: landmarkController,
                        title: "Landmark",
                      ),

                      SizedBox(height: context.hp(2)),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "SITE",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: context.sp(14),
                          ),
                        ),
                      ),

                      SizedBox(height: context.hp(.8)),

                      siteId != null && siteId.isNotEmpty
                          ? Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(4),
                                vertical: context.hp(1.8),
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(
                                  context.radius(16),
                                ),
                              ),
                              child: Text(
                                siteName ?? "",
                                style: TextStyle(
                                  fontSize: context.sp(15),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : DropdownButtonFormField<String>(
                              initialValue: dropdownValue,
                              hint: const Text("Select Site"),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.grey.shade100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    context.radius(16),
                                  ),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: siteItems
                                  .map(
                                    (site) => DropdownMenuItem<String>(
                                      value: site.id,
                                      child: Text(site.siteName),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedSiteId = value;
                                });
                              },
                            ),

                      SizedBox(height: context.hp(1)),

                      _field(
                        context,
                        controller: cityController,
                        title: "City",
                      ),
                      SizedBox(height: context.hp(1)),

                      _field(
                        context,
                        controller: stateController,
                        title: "State",
                      ),
                      SizedBox(height: context.hp(1)),

                      _field(
                        context,
                        controller: pinController,
                        title: "Pincode",
                        keyboardType: TextInputType.number,
                      ),

                      SizedBox(height: context.hp(2.5)),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "ADDRESS TYPE",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: context.sp(14),
                          ),
                        ),
                      ),

                      SizedBox(height: context.hp(1.2)),

                      Row(
                        children: [
                          _typeChip(
                            context,
                            "Home",
                            selectedType,
                            () => setState(() => selectedType = "Home"),
                          ),
                          SizedBox(width: context.wp(3)),
                          _typeChip(
                            context,
                            "Work",
                            selectedType,
                            () => setState(() => selectedType = "Work"),
                          ),
                          SizedBox(width: context.wp(3)),
                          _typeChip(
                            context,
                            "Other",
                            selectedType,
                            () => setState(() => selectedType = "Other"),
                          ),
                        ],
                      ),

                      SizedBox(height: context.hp(4)),

                      SizedBox(
                        width: double.infinity,
                        height: context.hp(6),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.appTheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.radius(18),
                              ),
                            ),
                          ),
                          onPressed: () async {
                            await onUpdate(
                              address: addressController.text.trim(),
                              landmark: landmarkController.text.trim(),
                              city: cityController.text.trim(),
                              stateName: stateController.text.trim(),
                              pinCode: pinController.text.trim(),
                              addressType: selectedType,
                              siteId: selectedSiteId,
                            );

                            context.pop();
                          },
                          child: Text(
                            "Update Address",
                            style: TextStyle(
                              fontSize: context.sp(16),
                              color: context.appTheme.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _field(
  BuildContext context, {
  required TextEditingController controller,
  required String title,
  int maxLines = 1,
  TextInputType keyboardType = TextInputType.text,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w700,
          color: context.appTheme.textPrimary,
        ),
      ),

      SizedBox(height: context.hp(.8)),

      TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        cursorColor: context.appTheme.primary,
        decoration: InputDecoration(
          hintText: "Enter $title",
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
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(16)),
            borderSide: BorderSide(color: context.appTheme.primary),
          ),
        ),
      ),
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
