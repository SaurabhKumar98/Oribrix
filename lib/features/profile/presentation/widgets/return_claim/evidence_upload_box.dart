import 'package:flutter/material.dart';

Widget evidenceUploadBox() {
  return Container(
    width: 100,
    height: 100,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFD8D8D8)),
    ),
    child: const Icon(Icons.camera_alt_outlined, color: Colors.grey),
  );
}
