import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Future<void> showEditAddressBottomSheet(
  BuildContext context, {
  required String address,
  required String landmark,
  required String city,
  required String state,
  required String pinCode,
  required String addressType,
  required Function({
    required String address,
    required String landmark,
    required String city,
    required String state,
    required String pinCode,
    required String addressType,
  })
  onUpdate,
}) async {
  final addressController = TextEditingController(text: address);
  final landmarkController = TextEditingController(text: landmark);
  final cityController = TextEditingController(text: city);
  final stateController = TextEditingController(text: state);
  final pinController = TextEditingController(text: pinCode);

  String selectedType = addressType;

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
                color: Colors.white,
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
                        label: "Address",
                        maxLines: 2,
                      ),

                      SizedBox(height: context.hp(2)),

                      _field(
                        context,
                        controller: landmarkController,
                        label: "Landmark",
                      ),

                      SizedBox(height: context.hp(2)),

                      _field(
                        context,
                        controller: cityController,
                        label: "City",
                      ),

                      SizedBox(height: context.hp(2)),

                      _field(
                        context,
                        controller: stateController,
                        label: "State",
                      ),

                      SizedBox(height: context.hp(2)),

                      _field(
                        context,
                        controller: pinController,
                        label: "Pincode",
                        keyboardType: TextInputType.number,
                      ),

                      SizedBox(height: context.hp(2.5)),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Address Type",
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
                            "Office",
                            selectedType,
                            () => setState(() => selectedType = "Office"),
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
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.radius(18),
                              ),
                            ),
                          ),
                          onPressed: () {
                            onUpdate(
                              address: addressController.text.trim(),
                              landmark: landmarkController.text.trim(),
                              city: cityController.text.trim(),
                              state: stateController.text.trim(),
                              pinCode: pinController.text.trim(),
                              addressType: selectedType,
                            );

                            Navigator.pop(context);
                          },
                          child: Text(
                            "Update Address",
                            style: TextStyle(
                              fontSize: context.sp(16),
                              color: Colors.white,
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
  required String label,
  int maxLines = 1,
  TextInputType keyboardType = TextInputType.text,
}) {
  return TextField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(14)),
        borderSide: BorderSide.none,
      ),
    ),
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
          color: isSelected ? AppColors.primary : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(context.radius(14)),
        ),
        child: Center(
          child: Text(
            value,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ),
  );
}
