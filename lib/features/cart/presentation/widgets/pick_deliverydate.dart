import 'package:flutter/material.dart';

Future<DateTime?> pickDeliveryDate(BuildContext context) async {
  final now = DateTime.now();

  return await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: now,
    lastDate: now.add(const Duration(days: 7)),
    helpText: "Select Delivery Date",
    confirmText: "SELECT",
    cancelText: "CANCEL",
  );
}
